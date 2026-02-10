-- =============================================================================
-- Dimension : Plateforme (région de jeu)
-- =============================================================================

{{ config(
    materialized='table',
    schema='dw'
) }}

WITH plateformes AS (
    SELECT DISTINCT platform_id AS id_plateforme
    FROM {{ ref('stg_matches') }}
    WHERE platform_id IS NOT NULL
)
SELECT
    id_plateforme AS id_plateforme_pk,
    id_plateforme
FROM plateformes
