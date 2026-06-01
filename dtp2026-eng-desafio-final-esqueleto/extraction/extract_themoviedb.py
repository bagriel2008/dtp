#!/usr/bin/env python3
import argparse  # Ajuda a ler comandos passados no terminal (ex: --upload)
import os        # Serve para ler variáveis de ambiente do seu sistema
import time      # Usado para fazer o código "dormir" (pausa entre chamadas)
from datetime import datetime, timezone  # Para lidar com datas e horários
from concurrent.futures import ThreadPoolExecutor  # Permite fazer várias coisas ao mesmo tempo
from pathlib import Path  # Melhor forma de lidar com caminhos de pastas no Windows/Linux

# Bibliotecas externas (precisam ser instaladas via pip)
import pandas as pd     # Manipula dados em formato de tabela (DataFrame)
import requests          # Faz os pedidos de dados para a internet (API)

BASE_URL = "https://api.themoviedb.org/3"
DEFAULT_DISCOVER_PARAMS = {
    "language": "en-US",
    "sort_by": "popularity.desc",
    "include_adult": "false",
    "include_video": "false",
    "primary_release_date.gte": "2000-01-01",
    "vote_count.gte": "100",
}

# Descobre onde o projeto está no computador e cria o caminho da pasta 'bronze_data'
PROJECT_ROOT = Path(__file__).resolve().parents[1]
BRONZE_ROOT = PROJECT_ROOT / "bronze_data"

# Chave da API e nome do Bucket (usados para salvar e enviar os dados)
MINHA_CHAVE_API = "40f9f925e37e9b9090f0fa20739c826a"
GCS_BUCKET_ENV = "tmdb-bronze" # Nome do bucket no Google Cloud Storage para onde os arquivos serão enviados (se usar --upload)
SERVICE_ACCOUNT_FILE = PROJECT_ROOT / "service-account.json"

# Criamos uma Sessão Global para reutilizar a conexão e ser mais rápido
SESSION = requests.Session()

def ensure_output_path(path):
    # Cria as pastas necessárias caso elas ainda não existam no Windows
    path.parent.mkdir(parents=True, exist_ok=True)

def save_parquet(df, path):
    # Salva a tabela no formato Parquet e adiciona a data de extração
    df = df.copy()
    df["etl_extraction_datetime"] = datetime.now(timezone.utc)
    ensure_output_path(path)
    df.to_parquet(path, index=False)
    print(f"Salvo {path}")

def pandas_from_records(records):
    # Converte uma lista de dicionários (JSON) em uma tabela do Pandas
    return pd.json_normalize(list(records), sep='_') if records else pd.DataFrame()

#FUNÇÕES PRINCIPAIS DE EXTRAÇÃO

def extrair_lista_filmes(extraction_date, max_filmes=1000):
    # Coleta a lista inicial de filmes populares
    collected = []
    page = 1
    
    while len(collected) < max_filmes:
        print(f"Extraindo discover/movie page {page}")
        
        # Prepara os parâmetros para o site
        params = {**DEFAULT_DISCOVER_PARAMS, "page": page, "api_key": MINHA_CHAVE_API}
        
        # Faz o pedido para o TMDB
        resposta = SESSION.get(f"{BASE_URL}/discover/movie", params=params, timeout=30)
        resposta.raise_for_status() # Para o script se der erro na internet
        
        payload = resposta.json()
        results = payload.get("results", [])
        
        if not results:
            break

        # Salva o arquivo parquet desta página
        output_path = BRONZE_ROOT / "movies" / f"extraction_date={extraction_date}" / f"discover_movie_page_{page:03d}.parquet"
        save_parquet(pandas_from_records(results), output_path)

        collected.extend(results)
        page += 1
        time.sleep(0.4) # Pausa para não ser bloqueado pelo site

    return pandas_from_records(collected)

def extrair_detalhes_filmes(movie_ids, extraction_date):
    # Busca informações extras (como orçamento) de cada filme da lista
    def baixar_um_detalhe(movie_id):
        print(f"Extraindo detalhes do filme {movie_id}")
        params = {"api_key": MINHA_CHAVE_API, "language": "en-US"}
        
        while True: # Tenta até conseguir
            resposta = SESSION.get(f"{BASE_URL}/movie/{movie_id}", params=params, timeout=30)
            if resposta.status_code == 429: # Se o site pedir para esperar
                time.sleep(2)
                continue
            resposta.raise_for_status()
            break
            
        details = resposta.json()
        details["movie_id_tmdb"] = movie_id
        return details

    # Reduzi para 5 workers para ser mais gentil com o servidor
    with ThreadPoolExecutor(max_workers=5) as executor:
        records = list(executor.map(baixar_um_detalhe, movie_ids))

    df = pandas_from_records(records)
    output_path = BRONZE_ROOT / "movie_details" / f"extraction_date={extraction_date}" / "movie_details_batch_001.parquet"
    save_parquet(df, output_path)

def extrair_reviews_filmes(movie_ids, extraction_date):
    # Busca os comentários feitos pelos usuários para cada filme
    def baixar_uma_review(movie_id):
        print(f"Extraindo reviews do filme {movie_id}")
        params = {"api_key": MINHA_CHAVE_API, "language": "en-US", "page": 1}
        
        while True:
            resposta = SESSION.get(f"{BASE_URL}/movie/{movie_id}/reviews", params=params, timeout=30)
            if resposta.status_code == 429:
                time.sleep(2)
                continue
            resposta.raise_for_status()
            break

        payload = resposta.json()
        lista_reviews = []
        for review in payload.get("results", []):
            review["movie_id_tmdb"] = movie_id
            lista_reviews.append(review)
        return lista_reviews

    with ThreadPoolExecutor(max_workers=5) as executor:
        results = executor.map(baixar_uma_review, movie_ids)
        # Como cada filme retorna uma lista de reviews, preciso "achatar" a lista final para ter um registro por review
        records = [item for sublist in results for item in sublist]

    df = pandas_from_records(records)
    output_path = BRONZE_ROOT / "movie_reviews" / f"extraction_date={extraction_date}" / "movie_reviews_batch_001.parquet"
    save_parquet(df, output_path)

def extrair_generos(extraction_date):
    # Busca a lista de nomes de gêneros (Ação, Drama, etc.)
    params = {"api_key": MINHA_CHAVE_API, "language": "en-US"}
    resposta = SESSION.get(f"{BASE_URL}/genre/movie/list", params=params, timeout=30)
    resposta.raise_for_status()
    
    payload = resposta.json()
    records = payload.get("genres", [])
    df = pandas_from_records(records)
    output_path = BRONZE_ROOT / "genres" / f"extraction_date={extraction_date}" / "movie_genres.parquet"
    save_parquet(df, output_path)

def upload_to_gcs(local_path, bucket_name, destination_path):
    # Envia os arquivos salvos para a nuvem do Google
    try:
        from google.cloud import storage
        if SERVICE_ACCOUNT_FILE.exists():
            client = storage.Client.from_service_account_json(str(SERVICE_ACCOUNT_FILE))
        else:
            client = storage.Client()
        bucket = client.bucket(bucket_name)
        blob = bucket.blob(destination_path.replace("\\", "/"))
        blob.upload_from_filename(str(local_path))
        print(f"Enviado para Nuvem: gs://{bucket_name}/{destination_path}")
    except Exception as e:
        print(f"Erro ao enviar {local_path} para o GCS: {e}")

# Função principal que orquestra toda a extração e upload se necessário 
def main(upload=False):
    # Orquestra toda a extração
    extraction_date = datetime.now(timezone.utc).date().isoformat()
    bucket_name = GCS_BUCKET_ENV

    print(f"Iniciando Extração TMDB para a data: {extraction_date}")
    
    # 1. Busca a lista de filmes
    df_filmes = extrair_lista_filmes(extraction_date)
    ids = sorted({int(i) for i in df_filmes.get("id", []) if i is not None})

    # 2. Busca detalhes, reviews e gêneros
    extrair_detalhes_filmes(ids, extraction_date)
    extrair_reviews_filmes(ids, extraction_date)
    extrair_generos(extraction_date)

    # 3. Faz o upload para o Google Cloud se o comando --upload for usado
    if upload and bucket_name:
        local_files = list(BRONZE_ROOT.rglob("*.parquet"))
        for local_path in local_files:
            rel_path = local_path.relative_to(BRONZE_ROOT)
            upload_to_gcs(local_path, bucket_name, str(rel_path))

    print("Extração finalizada. Os arquivos bronze estão em: " + str(BRONZE_ROOT))

# Esse bloco garante que o código só rode se você executar este arquivo diretamente
# Assim, se você importar funções deste arquivo em outro lugar, ele não vai rodar a extração automaticamente
if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Extrai dados TMDB e grava bronze local/GCS")
    parser.add_argument("--upload", action="store_true", help="Upload dos arquivos bronze para GCS, se GCS_BUCKET estiver definido")
    args = parser.parse_args()
    main(upload=args.upload)
