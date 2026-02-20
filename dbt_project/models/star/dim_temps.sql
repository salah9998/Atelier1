-- =============================================================================
-- Atelier 2 - Dimension Temps (schéma en étoile)
-- Clé technique (surrogate key) + attributs pour analyse par date/week-end
-- =============================================================================

{{ config(
    materialized='table',
    schema='star'
) }}

WITH dates AS (
    SELECT DISTINCT
        DATE(game_date) AS date_jeu
    FROM {{ ref('stg_matches') }}
    WHERE game_date IS NOT NULL
),
enrichi AS (
    SELECT
        date_jeu,
        TO_CHAR(date_jeu, 'YYYY-MM-DD') AS libelle_date,
        EXTRACT(DOW FROM date_jeu)::INTEGER AS jour_semaine,  -- 0=dimanche, 6=samedi
        EXTRACT(DAY FROM date_jeu)::INTEGER AS jour_mois,
        EXTRACT(WEEK FROM date_jeu)::INTEGER AS semaine,
        EXTRACT(MONTH FROM date_jeu)::INTEGER AS mois,
        EXTRACT(YEAR FROM date_jeu)::INTEGER AS annee,
        -- Week-end : samedi (6) ou dimanche (0)
        CASE WHEN EXTRACT(DOW FROM date_jeu) IN (0, 6) THEN true ELSE false END AS is_weekend
    FROM dates
)
SELECT
    ROW_NUMBER() OVER (ORDER BY date_jeu) AS sk_temps,
    date_jeu,
    libelle_date,
    jour_semaine,
    jour_mois,
    semaine,
    mois,
    annee,
    is_weekend
FROM enrichi
