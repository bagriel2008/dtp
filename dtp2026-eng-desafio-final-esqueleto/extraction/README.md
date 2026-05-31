# Extração TMDB

Este diretório contém o script de extração do TMDB e orientações para gerar a camada bronze.

## Variáveis de ambiente
- `TMDB_API_KEY`: chave da API TMDB (obrigatório)
- `GCS_BUCKET`: nome do bucket GCS para upload opcional
- `GOOGLE_APPLICATION_CREDENTIALS`: caminho para a service account JSON, se usar upload GCS ou dbt BigQuery

## Execução
1. Instale as dependências:
   - `pip install -r requirements.txt`
2. Execute a extração:
   - `python extraction/extract_themoviedb.py`
3. Para enviar os dados para o bucket GCS configurado:
   - `python extraction/extract_themoviedb.py --upload`

## Estrutura de saída
A extração grava arquivos Parquet em:
- `bronze_data/movies/extraction_date=YYYY-MM-DD/discover_movie_page_001.parquet`
- `bronze_data/movie_details/extraction_date=YYYY-MM-DD/movie_details_batch_001.parquet`
- `bronze_data/movie_reviews/extraction_date=YYYY-MM-DD/movie_reviews_batch_001.parquet`
- `bronze_data/genres/extraction_date=YYYY-MM-DD/movie_genres.parquet`

Cada arquivo inclui a coluna técnica `etl_extraction_datetime`.
