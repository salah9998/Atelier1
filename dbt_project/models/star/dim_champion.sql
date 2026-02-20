-- =============================================================================
-- Atelier 2 - Dimension Champion / Classe (schéma en étoile)
-- Clé technique (surrogate key) + rôle/classe pour analyses "par classe"
-- =============================================================================

{{ config(
    materialized='table',
    schema='star'
) }}

WITH champions_uniques AS (
    SELECT DISTINCT champion_id AS id_champion
    FROM {{ ref('stg_participants') }}
    WHERE champion_id IS NOT NULL
),
-- Regroupement par "classe" (rôle LoL) pour répondre à "taux de victoire par classe"
avec_classe AS (
    SELECT
        id_champion,
        -- Mapping simplifié : id 1-2 = Tank, 3-4 = Mage, 5-6 = Support, 7-8 = ADC, 9-10 = Fighter
        CASE
            WHEN id_champion IN (1, 5, 6) THEN 'Tank'
            WHEN id_champion IN (2, 7, 8) THEN 'Mage'
            WHEN id_champion IN (3, 4) THEN 'Assassin'
            WHEN id_champion IN (9, 10) THEN 'ADC'
            ELSE 'Fighter'
        END AS classe
    FROM champions_uniques
)
SELECT
    ROW_NUMBER() OVER (ORDER BY id_champion) AS sk_champion,
    id_champion,
    classe
FROM avec_classe
