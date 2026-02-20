-- =============================================================================
-- Atelier 2 - Dimension Joueur (schéma en étoile)
-- Clé technique (surrogate key) + unicité sur id_joueur (puuid)
-- =============================================================================

{{ config(
    materialized='table',
    schema='star'
) }}

WITH joueurs_uniques AS (
    SELECT DISTINCT player_puuid AS id_joueur
    FROM {{ ref('stg_participants') }}
    WHERE player_puuid IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY id_joueur) AS sk_joueur,
    id_joueur
FROM joueurs_uniques
