-- models/marts/fct_afd_active_projects.sql
{{ config(
    materialized='table',
    tags=['afd', 'operational']
) }}

SELECT
    project_id,
    project_name,
    country,
    sector,
    region,
    total_commitment_eur,
    disbursed_eur,
    disbursement_rate,
    beneficiaries_direct,
    climate_marker,
    gender_marker,
    sdg_focus,
    implementing_partner,
    approval_date,
    start_date,
    end_date,
    status,
    -- Flags for analysis
    is_climate_strong,
    is_gender_strong,
    'SDG13' = ANY(sdg_focus) AS targets_climate_action,
    'SDG5' = ANY(sdg_focus) AS targets_gender_equality,
    -- Fiscal year (assuming July–June)
    EXTRACT(YEAR FROM 
        CASE 
            WHEN EXTRACT(MONTH FROM approval_date) >= 7 
            THEN approval_date + INTERVAL '6 months'
            ELSE approval_date
        END
    )::INT AS fiscal_year
FROM {{ ref('stg_afd_projects') }}
WHERE status IN ('En cours', 'Approuvé')
  AND approval_date BETWEEN '2020-01-01' AND '2025-12-31'
