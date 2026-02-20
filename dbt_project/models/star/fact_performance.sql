-- =============================================================================
-- Atelier 2 - Table de faits Performance (schéma en étoile)
-- Granularité : une ligne par (partie, joueur) = une ligne par participant par match
-- Mesures : durée, kills, deaths, assists, gold, cs, damage, victoire
-- Intégrité référentielle : clés étrangères vers les dimensions (sk_*)
-- =============================================================================

{{ config(
    materialized='table',
    schema='star'
) }}

WITH partie_joueur AS (
    SELECT
        p.id AS id_joueur_partie,
        p.match_id,
        p.player_puuid AS id_joueur,
        p.champion_id AS id_champion,
        p.kills,
        p.deaths,
        p.assists,
        p.gold_earned AS gold,
        p.cs,
        p.damage,
        p.win,
        m.game_date,
        m.platform_id,
        m.queue_id,
        m.game_duration AS duree_sec
    FROM {{ ref('stg_participants') }} p
    INNER JOIN {{ ref('stg_matches') }} m ON p.match_id = m.match_id
),
avec_sk AS (
    SELECT
        pt.sk_temps,
        pp.sk_plateforme,
        pc.sk_carte,
        pj.sk_joueur,
        pch.sk_champion,
        pa.id_joueur_partie,
        pa.duree_sec,
        pa.kills,
        pa.deaths,
        pa.assists,
        pa.gold,
        pa.cs,
        pa.damage,
        CASE WHEN pa.win THEN 1 ELSE 0 END AS victoire
    FROM partie_joueur pa
    INNER JOIN {{ ref('dim_temps') }} pt ON DATE(pa.game_date) = pt.date_jeu
    INNER JOIN {{ ref('dim_plateforme_star') }} pp ON pa.platform_id = pp.id_plateforme
    INNER JOIN {{ ref('dim_carte') }} pc ON COALESCE(pa.queue_id, 0) = pc.queue_id
    INNER JOIN {{ ref('dim_joueur') }} pj ON pa.id_joueur = pj.id_joueur
    INNER JOIN {{ ref('dim_champion') }} pch ON pa.id_champion = pch.id_champion
)
SELECT
    sk_temps,
    sk_plateforme,
    sk_carte,
    sk_joueur,
    sk_champion,
    id_joueur_partie,
    duree_sec,
    kills,
    deaths,
    assists,
    gold,
    cs,
    damage,
    victoire
FROM avec_sk
