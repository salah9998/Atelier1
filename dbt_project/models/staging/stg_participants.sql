-- =============================================================================
-- Modèle staging : Participants (nettoyage et typage)
-- =============================================================================

{{ config(
    materialized='view',
    schema='staging'
) }}

SELECT
    id,
    match_id,
    puuid AS player_puuid,
    champion_id,
    CASE WHEN team_id = 100 THEN 'blue' ELSE 'red' END AS cote,
    kills,
    deaths,
    assists,
    gold_earned,
    total_minions_killed AS cs,
    total_damage_dealt AS damage,
    win
FROM {{ source('raw', 'participants') }}
WHERE match_id IS NOT NULL
