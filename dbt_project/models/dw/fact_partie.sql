-- =============================================================================
-- Fait : Partie (une ligne par partie)
-- =============================================================================

{{ config(
    materialized='table',
    schema='dw'
) }}

SELECT
    m.match_id AS id_partie,
    m.platform_id AS id_plateforme,
    m.game_date AS date_debut,
    m.game_duration AS duree_sec,
    m.game_version,
    m.queue_id
FROM {{ ref('stg_matches') }} m
