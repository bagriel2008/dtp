{{ config(materialized='table') }}

-- Tabela de dimensão para empresas.

select
    cast(company_id_tmdb as int64) as company_key,
    company_id_tmdb,
    name as company_name,
    origin_country
from {{ ref('silver_production_companies') }}
order by company_name asc