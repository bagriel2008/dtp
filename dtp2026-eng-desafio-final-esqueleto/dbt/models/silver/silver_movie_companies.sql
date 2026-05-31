{{ config(materialized='table') }}

--Relação entre filme e empresa.
select
    cast(movie_id_tmdb as int64) as movie_id_tmdb,
    cast(company_id_tmdb as int64) as company_id_tmdb,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ ref('silver_production_companies') }}
qualify row_number() over(partition by movie_id_tmdb, company_id_tmdb order by etl_extraction_datetime desc) = 1
    