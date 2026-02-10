-- =============================================================================
-- Fait : Joueur par partie (statistiques détaillées)
-- =============================================================================

{{ config(
    materialized='table',
    schema='dw'
) }}

SELECT
    p.id AS id_joueur_partie,
    p.match_id AS id_partie,
    p.player_puuid AS id_joueur,
    p.champion_id AS id_champion,
    p.cote,
    p.kills,
    p.deaths,
    p.assists,
    p.gold_earned AS gold,
    p.cs,
    p.damage,
    p.win
FROM {{ ref('stg_participants') }} p
