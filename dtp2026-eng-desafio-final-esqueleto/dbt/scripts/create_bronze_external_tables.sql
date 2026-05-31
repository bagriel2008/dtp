create schema if not exists `brv-dtp-movies-db.bronze`;

create or replace external table `seu-projeto-gcp-aqui.bronze.movies`
with partition columns
options (
  format = 'PARQUET',
  uris = ['gs://seu-bucket-aqui/movies/*'],
  hive_partition_uri_prefix = 'gs://seu-bucket-aqui/movies/',
  enable_list_inference = true
);
