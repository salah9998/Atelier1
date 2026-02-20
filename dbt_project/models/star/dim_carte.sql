-- =============================================================================
-- Atelier 2 - Dimension Carte / Mode (schéma en étoile)
-- queue_id = mode de jeu (ex. 420 = Ranked Solo) = "carte" pour les analyses
-- =============================================================================

{{ config(
    materialized='table',
    schema='star'
) }}

WITH queues AS (
    SELECT DISTINCT COALESCE(queue_id, 0) AS queue_id
    FROM {{ ref('stg_matches') }}
),
-- Libellé du mode de jeu (LoL)
avec_libelle AS (
    SELECT
        queue_id,
        CASE queue_id
            WHEN 420 THEN 'Ranked Solo'
            WHEN 440 THEN 'Ranked Flex'
            WHEN 400 THEN 'Normal Draft'
            WHEN 0 THEN 'Non défini'
            ELSE 'Autre (' || queue_id::TEXT || ')'
        END AS libelle_carte
    FROM queues
)
SELECT
    ROW_NUMBER() OVER (ORDER BY queue_id) AS sk_carte,
    queue_id,
    libelle_carte
FROM avec_libelle
