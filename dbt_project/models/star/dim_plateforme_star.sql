-- =============================================================================
-- Atelier 2 - Dimension Plateforme (schéma en étoile)
-- Clé technique (surrogate key) pour jointure avec la table de faits
-- Nom du modèle unique pour éviter conflit avec dw.dim_plateforme
-- =============================================================================

{{ config(
    materialized='table',
    schema='star',
    alias='dim_plateforme'
) }}

WITH plateformes AS (
    SELECT DISTINCT platform_id AS id_plateforme
    FROM {{ ref('stg_matches') }}
    WHERE platform_id IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY id_plateforme) AS sk_plateforme,
    id_plateforme
FROM plateformes
