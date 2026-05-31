-- Atualize <bucket> para o nome do seu bucket GCS antes de executar.
-- Primeiro, criamos o dataset (schema) bronze. Sem isso, as tabelas não têm onde "morar".
CREATE SCHEMA IF NOT EXISTS `analise-filmes-496919.bronze`
OPTIONS(
  location="US"
);

create or replace external table `analise-filmes-496919.bronze.movies`
options (
  format = 'PARQUET',
  uris = ['gs://tmdb-bronze/movies/*.parquet']
);

create or replace external table `analise-filmes-496919.bronze.movie_details`
options (
  format = 'PARQUET',
  uris = ['gs://tmdb-bronze/movie_details/*.parquet']
);

create or replace external table `analise-filmes-496919.bronze.movie_reviews`
options (
  format = 'PARQUET',
  uris = ['gs://tmdb-bronze/movie_reviews/*.parquet']
);

create or replace external table `analise-filmes-496919.bronze.genres`
options (
  format = 'PARQUET',
  uris = ['gs://tmdb-bronze/genres/*.parquet']
);