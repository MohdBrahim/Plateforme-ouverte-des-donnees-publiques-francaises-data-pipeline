-- models/intermediate/int_afd_climate_projects.sql
{{ config(materialized='table') }}

SELECT *
FROM {{ ref('stg_afd_projects') }}
WHERE is_climate_strong = true
  AND status IN ('En cours', 'Approuvé', 'En évaluation')
  AND approval_date >= '2020-01-01'

