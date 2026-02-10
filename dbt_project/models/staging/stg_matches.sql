-- =============================================================================
-- Modèle staging : Parties (nettoyage et typage)
-- =============================================================================

{{ config(
    materialized='view',
    schema='staging'
) }}

SELECT
    match_id,
    game_creation::BIGINT AS game_creation,
    game_duration::INTEGER AS game_duration,
    platform_id,
    queue_id,
    game_version,
    -- Conversion timestamp si disponible
    TO_TIMESTAMP(game_creation / 1000) AS game_date
FROM {{ source('raw', 'matches') }}
WHERE match_id IS NOT NULL
