{{ config(materialized='table') }}

--Dimensão calendário derivada da data de lançamento.

select
    cast(format_date('%Y%m%d', cast(release_date as date)) as int64) as date_key,
    cast(release_date as date) as full_date,
    extract(year from cast(release_date as date)) as year,
    extract(quarter from cast(release_date as date)) as quarter,
    extract(month from cast(release_date as date)) as month,
    format_date('%B', cast(release_date as date)) as month_name,
    extract(day from cast(release_date as date)) as day,
    cast(floor(extract(year from cast(release_date as date)) / 10) * 10 as int64) as decade -- Exemplo: 1990, 2000, 2010, etc.
from {{ ref('silver_movie_details') }}
where release_date is not null
order by date_key asc