## Desafio final - trilha de engenharia de dados

### Sobre este documento

Este documento descreve o escopo atual do desafio final da trilha de engenharia de dados usando dados da TMDB.

Ele foi pensado para orientar vocês com mais detalhe técnico do que um briefing curto. A ideia é deixar claro:

- o que precisa ser construído;
- o que é esperado no projeto;
- como organizar bronze, silver e gold;
- quais ferramentas devem ser usadas;
- quais cuidados práticos costumam travar quem ainda teve pouco contato com dbt e GCP.

O material da trilha de visualização de dados será criado separadamente pelo time de BI.

---

## 1. Visão geral do desafio

Ao longo de duas semanas, os alunos deverão construir um pipeline de dados completo a partir da API da TMDB (The Movie Database), com foco no domínio de **filmes**.

O projeto deverá contemplar:

- extração via Python;
- armazenamento bruto no Google Cloud Storage;
- criação de camada bronze no datalake;
- leitura da bronze no BigQuery via tabelas externas;
- transformações com dbt-core rodando localmente;
- publicação de modelos silver como **tabelas** no BigQuery;
- publicação de modelos gold como **views** no BigQuery;
- produção de um conjunto final pronto para análise.

O objetivo não é apenas “fazer API call”. O desafio precisa mostrar entendimento de:

- organização em camadas;
- tipagem e padronização dos dados;
- modelagem analítica;
- uso básico de GCP;
- clareza técnica nas decisões tomadas.

---

## 2. Contexto pedagógico

Os dados produzidos por vocês neste desafio **não serão usados diretamente** pelos alunos da trilha de data viz.

Os alunos de data viz vão trabalhar com um conjunto de dados construído neste projeto atual, por mim, professor, onde já existe uma garantia maior de qualidade e consistência para uso em BI.

Mesmo assim, a lógica do desafio continua sendo a mesma: vocês devem pensar o pipeline e o gold final como se ele fosse entregue para outro time ou para outra pessoa consumir depois.

Isso significa que o projeto precisa entregar um gold que faça sentido para BI de verdade. Não basta ter tabelas soltas; é importante que o modelo final tenha:

- fato principal clara;
- dimensões coerentes;
- relações bem entendidas;
- nomes compreensíveis;
- dados visualmente interessantes e úteis para análise.

Vocês poderão consultar o **gold final deste projeto como referência de formato esperado**, mas não necessariamente terão acesso à forma como ele foi construído.

Ou seja:

- vocês podem ver o que se espera como resultado final;
- mas o trabalho de vocês será construir o pipeline do bronze ao gold.

---

## 3. Materiais de apoio

Se quiserem começar mais rápido, usem estes materiais como apoio:

- Projeto esqueleto/base do desafio final:  
  `https://github.com/briviaetl/dtp2026-eng-desafio-final-esqueleto`
- Última aula prática gravada sobre dbt:  
  `https://drive.google.com/file/d/113KB0fsVZnPaDSZIGWX6lykX1N0D7ED1/view?usp=sharing`
- Conteúdo de dbt exibido na última aula prática:  
  `https://github.com/briviaetl/dtp2026-engenharia-de-dados/tree/main/aula-pratica-dbt`
- Referência do gold final já publicado no BigQuery, para vocês verem como o dado final pode ficar:  
  `https://console.cloud.google.com/bigquery?ws=!1m5!1m4!4m3!1sbrv-dtp-movies-db!2sgold!3sdm_company`

Esses links não substituem o desenvolvimento do projeto. A ideia é só facilitar o start e dar uma noção melhor do tipo de resultado esperado.

---

## 4. Objetivo do desafio

Construir um pipeline de dados completo com estas características:

- extração em Python;
- bronze no Cloud Storage;
- external tables no BigQuery lendo a bronze;
- silver modelado com dbt como tabelas BigQuery;
- gold modelado com dbt como views BigQuery;
- modelo final orientado a análise.

---

## 5. Fonte de dados

Documentação oficial da API:

`https://developer.themoviedb.org/reference/intro/getting-started`

Domínio do desafio:

- **filmes**

Fica fora do escopo como entidade principal:

- séries;
- temporadas;
- episódios;
- pessoas.

Podem aparecer atributos ou relações auxiliares ligados a filmes, mas o foco do pipeline é o universo de filmes.

---

## 6. Endpoints obrigatórios

Os endpoints obrigatórios para este desafio são:

1. `GET /discover/movie`
2. `GET /movie/{movie_id}`
3. `GET /genre/movie/list`
4. `GET /movie/{movie_id}/reviews`

### Papel de cada um

#### `GET /discover/movie`

Será o ponto de partida da coleta.

Serve para:

- buscar filmes de forma paginada;
- obter o conjunto inicial de `movie_id`;
- alimentar a coleta de detalhes.

#### `GET /movie/{movie_id}`

Será a principal fonte de enriquecimento de cada filme.

Traz, entre outros, campos como:

- `budget`
- `revenue`
- `runtime`
- `status`
- `release_date`
- `homepage`
- `poster_path`
- `backdrop_path`
- `production_companies`
- `spoken_languages`

#### `GET /genre/movie/list`

Tabela de referência pequena, mas essencial para:

- montar `dm_genre`;
- apoiar a relação `movie_genres`.

#### `GET /movie/{movie_id}/reviews`

Será a base da tabela `ft_movie_reviews`.

Traz informações úteis para análise de recepção, como:

- autor da review;
- nota atribuída;
- conteúdo textual;
- datas de criação/atualização;
- URL pública da review.

---

## 7. Recorte e volume sugeridos

Para manter o projeto factível e ao mesmo tempo relevante, o recorte sugerido é:

- `primary_release_date.gte = 2000-01-01`
- `vote_count.gte = 100`
- `include_adult = false`
- `include_video = false`
- `sort_by = popularity.desc`

### Volume sugerido

Meta recomendada:

- **algo na faixa de 1.000 filmes com detalhes coletados**

Esse volume já é suficiente para:

- exigir paginação;
- exigir organização de dados;
- gerar um conjunto interessante para análise;
- obrigar o aluno a pensar em desempenho e em recorte.

Se você quiser ir além, ótimo. Se quiser trabalhar com menos, também pode acontecer, desde que o conjunto continue fazendo sentido para análise. O mais importante é manter coerência entre:

- filmes descobertos;
- filmes detalhados;
- dados realmente publicados no gold.

### Observação importante sobre cobertura

Não adianta descobrir muitos filmes e detalhar só uma parte muito pequena deles.

O ideal é que o conjunto final represente uma base consistente. Em outras palavras: vale mais ter um volume um pouco menor, mas com boa cobertura, do que um volume grande e muito incompleto.

---

## 8. Restrições e cuidados com a API

- A API da TMDB possui rate limit.
- A chave da API **não pode** ser commitada no repositório.
- A autenticação deve ser feita por variável de ambiente.
- O código deve ter pelo menos um tratamento simples para erro e retry.
- Respostas `429` devem ser tratadas com backoff ou espera.

Exemplos de boas práticas mínimas:

- `time.sleep(...)` entre chamadas;
- ler o header `Retry-After` quando existir;
- limitar páginas de review para evitar explosão do volume.

---

## 9. Arquitetura esperada

O projeto deve seguir a lógica de camadas:

- bronze
- silver
- gold

### Bronze

Camada bruta, no Cloud Storage.

Regra principal:

- manter o payload o mais próximo possível do original da API.

### Silver

Camada tratada no BigQuery.

Regra principal:

- tipar, limpar, deduplicar e organizar os dados.

### Gold

Camada analítica final no BigQuery.

Regra principal:

- entregar um modelo final coerente para consumo analítico.

---

## 10. Estrutura sugerida da bronze

Os arquivos devem ser organizados por entidade e por `extraction_date`.

Exemplo:

```text
gs://<bucket>/movies/extraction_date=YYYY-MM-DD/discover_movie_page_001.parquet
gs://<bucket>/movies/extraction_date=YYYY-MM-DD/discover_movie_page_002.parquet
gs://<bucket>/movie_details/extraction_date=YYYY-MM-DD/movie_details_batch_001.parquet
gs://<bucket>/movie_reviews/extraction_date=YYYY-MM-DD/movie_reviews_batch_001.parquet
gs://<bucket>/genres/extraction_date=YYYY-MM-DD/movie_genres.parquet
```

### Algumas boas práticas para a bronze

- separar por endpoint ou entidade;
- usar `extraction_date=yyyy-mm-dd` no caminho ou alguma convenção equivalente e clara;
- manter o dado bruto ou quase bruto;
- incluir uma coluna técnica de momento de extração, como `etl_extraction_datetime`, se isso ajudar no controle do pipeline;
- usar nomes de arquivos claros.

### Observação prática

Neste projeto, o bronze foi salvo em **Parquet**, não em JSON.

Isso é perfeitamente aceitável, desde que:

- a estrutura original seja preservada o suficiente;
- os arrays e objetos ainda possam ser tratados depois;
- a organização da camada fique clara.

---

## 11. Dica prática: upload de arquivos para GCS

Exemplo simples com Python usando `google-cloud-storage`:

```python
from google.cloud import storage


def upload_file_to_gcs(
    bucket_name: str,
    source_file_path: str,
    destination_blob_name: str,
) -> None:
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    blob = bucket.blob(destination_blob_name)
    blob.upload_from_filename(source_file_path)
```

Exemplo de uso:

```python
upload_file_to_gcs(
    bucket_name="meu-bucket-bronze",
    source_file_path="/tmp/discover_movie_page_001.parquet",
    destination_blob_name="movies/extraction_date=2026-05-17/discover_movie_page_001.parquet",
)
```

Se você preferir, também pode montar o Parquet em memória e fazer upload com bytes.

---

## 12. Dica prática: criação de tabela externa no BigQuery

Os dados da bronze devem ser lidos no BigQuery.

Uma forma simples é criar tabelas externas apontando para os Parquets do bucket.

Exemplo SQL:

```sql
create or replace external table `meu-projeto.bronze.movies`
options (
  format = 'PARQUET',
  uris = ['gs://meu-bucket-bronze/movies/extraction_date=*/discover_movie_page_*.parquet']
);
```

Outro exemplo:

```sql
create or replace external table `meu-projeto.bronze.movie_details`
options (
  format = 'PARQUET',
  uris = ['gs://meu-bucket-bronze/movie_details/extraction_date=*/movie_details_batch_*.parquet']
);
```

E para reviews:

```sql
create or replace external table `meu-projeto.bronze.movie_reviews`
options (
  format = 'PARQUET',
  uris = ['gs://meu-bucket-bronze/movie_reviews/extraction_date=*/movie_reviews_batch_*.parquet']
);
```

E para gêneros:

```sql
create or replace external table `meu-projeto.bronze.genres`
options (
  format = 'PARQUET',
  uris = ['gs://meu-bucket-bronze/genres/extraction_date=*/movie_genres.parquet']
);
```

### O que avaliar aqui

Queremos ver se o aluno sabe:

- conectar GCS ao BigQuery;
- definir caminhos corretos;
- organizar padrões de URI;
- separar a camada bronze da camada transformada.

---

## 13. Silver esperada

Os modelos da silver podem virar **tabelas no BigQuery**, que é uma escolha bem razoável para esse tipo de projeto.

Aqui entram:

- tipagem;
- limpeza;
- deduplicação;
- organização de entidades;
- padronização de nomes.

### Um conjunto bem razoável de modelos para a silver

- `movies`
- `movie_details`
- `genres`
- `movie_reviews`
- `production_companies`
- `movie_companies`
- `spoken_languages`
- `movie_languages`

### Papel de cada modelo

Os nomes abaixo não precisam ser seguidos literalmente. Se vocês quiserem usar outra convenção para tabelas, datasets, colunas ou chaves, podem. O importante é que a organização fique clara e que vocês consigam explicar bem as escolhas.

#### `movies`

Base tipada vinda de `discover/movie`.

Exemplos de campos úteis:

- `movie_id_tmdb`
- `title`
- `original_title`
- `original_language`
- `overview`
- `poster_path`
- `backdrop_path`
- `release_date`
- `popularity`
- `vote_average`
- `vote_count`
- `adult`
- `video`
- `genre_ids`
- colunas técnicas de extração, se fizer sentido para o pipeline

#### `movie_details`

Base detalhada por filme.

Exemplos de campos úteis:

- `movie_id_tmdb`
- `imdb_id`
- `title`
- `original_title`
- `original_language`
- `overview`
- `poster_path`
- `backdrop_path`
- `homepage`
- `tagline`
- `status`
- `release_date`
- `runtime`
- `budget`
- `revenue`
- `popularity`
- `vote_average`
- `vote_count`
- `adult`
- `video`
- `production_companies`
- `spoken_languages`
- colunas técnicas de extração, se fizer sentido

#### `genres`

Referência tipada de gêneros.

#### `movie_reviews`

Reviews tipadas no grão de uma review por linha.

#### `production_companies`

Dimensão candidata de empresas, derivada do array `production_companies`.

#### `movie_companies`

Relação entre filme e empresa.

#### `spoken_languages`

Dimensão candidata de idiomas.

#### `movie_languages`

Relação entre filme e idiomas falados.

### Dica importante sobre silver

É bem provável que vocês precisem usar `unnest` no BigQuery para explodir arrays como:

- `production_companies`
- `spoken_languages`
- `genre_ids` ou estrutura equivalente

Também faz sentido ter alguma regra de deduplicação, por exemplo usando:

- `row_number()` ordenado por `etl_extraction_datetime`
- ou outra estratégia coerente.

---

## 14. Gold final obrigatório

O gold final obrigatório deste desafio é composto por **10 tabelas**.

### Dimensões e fatos finais obrigatórios

- `ft_movies`
- `dm_movie`
- `dm_date`
- `dm_genre`
- `movie_genres`
- `ft_movie_reviews`
- `dm_company`
- `movie_companies`
- `dm_language`
- `movie_languages`

Esse é o conjunto final esperado para consumo analítico. Os nomes podem variar, desde que a lógica equivalente fique clara e o modelo final seja explicável.

---

## 15. Papel de cada modelo gold

### `ft_movies`

Grão: **uma linha por filme**.

É a fato principal do projeto.

Exemplos de campos úteis:

- `movie_key`
- `release_date_key`
- `budget`
- `revenue`
- `profit`
- `runtime`
- `popularity`
- `vote_average`
- `vote_count`
- `movie_count`

### `dm_movie`

Grão: **uma linha por filme**.

Exemplos de campos úteis:

- `movie_key`
- `movie_id_tmdb`
- `imdb_id`
- `title`
- `original_title`
- `original_language`
- `overview`
- `poster_path`
- `backdrop_path`
- `poster_url`
- `backdrop_url`
- `tmdb_movie_url`
- `homepage`
- `tagline`
- `status`
- `adult`
- `video`
- `release_date`

### `dm_date`

Dimensão calendário derivada da data de lançamento.

Exemplos de campos úteis:

- `date_key`
- `full_date`
- `year`
- `quarter`
- `month`
- `month_name`
- `day`
- `decade`

### `dm_genre`

Dimensão de gêneros.

Exemplos de campos úteis:

- `genre_key`
- `genre_id_tmdb`
- `genre_name`

### `movie_genres`

Tabela de relação entre filmes e gêneros.

Exemplos de campos úteis:

- `movie_key`
- `genre_key`
- `genre_name` (opcional, mas aceitável)

### `ft_movie_reviews`

Fato de reviews.

Grão: **uma linha por review**.

Exemplos de campos úteis:

- `review_key`
- `movie_key`
- `author`
- `author_name`
- `author_username`
- `author_avatar_path`
- `author_rating`
- `content`
- `created_at`
- `updated_at`
- `url`
- `page`
- `total_pages`
- `total_results`

### `dm_company`

Dimensão de empresas ou produtoras.

Exemplos de campos úteis:

- `company_key`
- `company_id_tmdb`
- `company_name`
- `origin_country`

### `movie_companies`

Relação entre filme e empresa.

Exemplos de campos úteis:

- `movie_key`
- `company_key`
- `company_name` (opcional, mas aceitável)

### `dm_language`

Dimensão de idiomas.

Exemplos de campos úteis:

- `language_key`
- `language_code`
- `english_name`
- `language_name`

### `movie_languages`

Relação entre filme e idioma.

Exemplos de campos úteis:

- `movie_key`
- `language_key`
- `english_name` (opcional, mas aceitável)
- `language_name` (opcional, mas aceitável)

---

## 16. O que não deve ir para o gold final obrigatório

Para este desafio, estes blocos ficam fora do escopo obrigatório:

- keywords;
- cast;
- crew;
- watch providers;
- release dates internacionais;
- collections.

Eles podem até ser usados como exploração extra em uma versão mais rica, mas **não fazem parte do escopo final esperado para este desafio**.

---

## 17. Observação importante sobre relações N:N

As tabelas abaixo representam relações muitos-para-muitos:

- `movie_genres`
- `movie_companies`
- `movie_languages`

Isso é importante porque pode gerar duplicação de linhas ao cruzar com a fato principal.

Queremos que os alunos entendam:

- grão da fato;
- cardinalidade;
- risco de double counting;
- diferença entre dimensão, fato e tabela de relacionamento.

---

## 18. Estrutura sugerida do projeto dbt

```text
dbt/
  dbt_project.yml
  models/
    bronze/
      sources.yml
    silver/
      schema.yml
      silver_movies.sql
      silver_movie_details.sql
      silver_genres.sql
      silver_movie_reviews.sql
      silver_production_companies.sql
      silver_movie_companies.sql
      silver_spoken_languages.sql
      silver_movie_languages.sql
    gold/
      schema.yml
      gold_ft_movies.sql
      gold_dm_movie.sql
      gold_dm_date.sql
      gold_dm_genre.sql
      gold_movie_genres.sql
      gold_ft_movie_reviews.sql
      gold_dm_company.sql
      gold_movie_companies.sql
      gold_dm_language.sql
      gold_movie_languages.sql
```

### Observações

- bronze pode aparecer no dbt como `source`;
- silver pode materializar em tabela;
- gold pode materializar em view, que é uma escolha bem razoável para esse caso;
- o projeto pode ser rodado localmente.

---

## 19. O que esperamos na implementação Python

Seria interessante ver pelo menos:

- leitura da chave da API por variável de ambiente;
- paginação em `discover/movie`;
- coleta de `movie_id`;
- enriquecimento com `movie/{id}`;
- coleta de reviews por filme;
- gravação no GCS;
- tratamento simples de erro;
- algum mecanismo de retry ou backoff.

---

## 20. O que esperamos na modelagem com dbt e BigQuery

Seria interessante ver pelo menos:

- criação de external tables ou leitura equivalente da bronze no BigQuery;
- tipagem na silver;
- deduplicação na silver;
- separação de entidades auxiliares via explode de arrays;
- construção do gold como modelo analítico final;
- documentação mínima dos principais modelos.

### Dica prática: exemplo de deduplicação no BigQuery

```sql
select *
from source_data
qualify row_number() over (
  partition by movie_id_tmdb
  order by etl_extraction_datetime desc, extraction_date desc
) = 1
```

### Dica prática: exemplo de explode de array

```sql
select distinct
  movie_id_tmdb,
  cast(company.id as int64) as company_id_tmdb,
  cast(company.name as string) as company_name
from {{ ref('silver_movie_details') }}, unnest(production_companies) as company
```

---

## 21. Entregáveis esperados

### 1. Código de extração

Scripts Python responsáveis pela coleta e gravação na bronze.

### 2. Bronze funcional

Arquivos salvos no Cloud Storage, organizados de forma clara.

### 3. External tables / leitura da bronze

Estrutura no BigQuery que permita ao dbt ler a bronze de forma clara e organizada.

### 4. Silver funcional

Modelos tratados no BigQuery.

### 5. Gold funcional

Views ou modelos analíticos finais no BigQuery, contendo o equivalente às 10 tabelas obrigatórias.

### 6. Projeto dbt organizado

Modelos, referências e documentação mínima.

### 7. README do projeto

Com instruções de execução e visão geral da arquitetura.

### 8. Apresentação final

Mostrando:

- arquitetura;
- estratégia de extração;
- organização da bronze;
- tratamento na silver;
- modelagem do gold;
- decisões e trade-offs.

---

## 22. O que vai ser observado na avaliação

### Arquitetura e organização

- clareza entre bronze, silver e gold;
- organização do bucket e dos caminhos;
- uso correto de `extraction_date`.

### Extração

- paginação correta;
- respeito ao rate limit;
- tratamento mínimo de falha;
- qualidade do código Python.

### Transformação

- tipagem correta;
- deduplicação coerente;
- boa separação entre entidades;
- qualidade do uso do dbt.

### Modelagem analítica

- grão correto de `ft_movies`;
- boa separação entre fato e dimensões;
- entendimento das tabelas de relacionamento;
- coerência do gold final para BI.

### Apresentação

- clareza técnica;
- domínio do que foi feito;
- capacidade de justificar decisões;
- capacidade de explicar limites e melhorias futuras.

---

## 23. Perguntas de negócio que o gold deve conseguir responder

Exemplos:

- quantos filmes existem por ano?
- quais gêneros aparecem com mais frequência?
- quais gêneros têm maior receita total ou média?
- como a popularidade média varia ao longo do tempo?
- quais empresas aparecem associadas aos filmes de maior receita?
- quais idiomas aparecem com mais frequência?
- quais filmes têm mais reviews?
- como a nota da TMDB se compara à nota média das reviews dos usuários?

Essas perguntas ajudam a validar se o modelo realmente ficou útil para análise.

---

## 24. Escopo mínimo e observações finais

### Essencial

- extração funcionando;
- bronze organizada corretamente;
- external tables ou leitura equivalente funcionando;
- silver bem tratada;
- gold contendo o conjunto final equivalente às 10 tabelas obrigatórias.

### Observação importante

Mesmo que vocês tenham acesso ao gold final de referência deste projeto, isso deve servir como **exemplo de formato esperado**, não como substituto da construção do pipeline.

O desafio é justamente:

- extrair;
- organizar;
- tratar;
- modelar;
- publicar.

### Resumo do escopo final

- domínio: filmes da TMDB;
- extração: Python;
- bronze: dados brutos ou quase brutos no GCS;
- leitura da bronze: BigQuery external tables ou solução equivalente;
- silver: modelos tratados no BigQuery via dbt;
- gold: modelos finais voltados a análise;
- volume recomendado: algo na faixa de 1.000 filmes detalhados;
- gold obrigatório:
  - `ft_movies`
  - `dm_movie`
  - `dm_date`
  - `dm_genre`
  - `movie_genres`
  - `ft_movie_reviews`
  - `dm_company`
  - `movie_companies`
  - `dm_language`
  - `movie_languages`

Esse é o escopo final esperado para este desafio.

---

## 25. Entrega do projeto

Ao finalizar o desafio, você deve:

1. subir o projeto no seu GitHub;
2. enviar o link por email para:
   - `gustavo@brivia.com.br`
   - `bfranco@brivia.com.br`

Se surgir qualquer dúvida durante o desenvolvimento, você pode:

- chamar essas duas pessoas por email;
- falar com a gente no WhatsApp;
- mandar mensagem no grupo, já que todos vocês têm nossos contatos por lá.
