-- models/staging/stg_afd_projects.sql
{{ config(materialized='view') }}

SELECT
    project_id,
    project_name,
    country,
    region,
    sector,
    subsector,
    approval_date::DATE AS approval_date,
    start_date::DATE AS start_date,
    end_date::DATE AS end_date,
    status,
    total_commitment_eur,
    disbursed_eur,
    COALESCE(disbursed_eur, 0)::NUMERIC / NULLIF(total_commitment_eur, 0) AS disbursement_rate,
    beneficiaries_direct,
    gender_marker,
    climate_marker,
    sdg_focus,  -- already TEXT[]
    implementing_partner,
    project_document_url,
    -- Add derived fields
    CASE 
        WHEN climate_marker = 'Fort' THEN true
        ELSE false
    END AS is_climate_strong,
    CASE 
        WHEN gender_marker = 'Fort' THEN true
        ELSE false
    END AS is_gender_strong
FROM {{ source('raw', 'afd_projects') }}
WHERE project_id IS NOT NULL
