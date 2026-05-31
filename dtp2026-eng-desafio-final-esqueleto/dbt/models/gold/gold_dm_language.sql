{{ config(materialized='table') }}

select
    language_code as language_key,
    language_code,
    english_name,
    language_name
from {{ ref('silver_spoken_languages') }}
order by language_key asc
