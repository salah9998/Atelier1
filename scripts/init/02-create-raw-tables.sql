-- =============================================================================
-- Tables brutes : structure type pour import CSV (ex. League of Legends)
-- Adapter les colonnes selon le jeu de données réel
-- =============================================================================

-- Schéma staging pour les vues dbt intermédiaires
CREATE SCHEMA IF NOT EXISTS staging;

-- Table des parties brutes (une ligne par partie)
CREATE TABLE IF NOT EXISTS raw.matches (
    match_id VARCHAR(50) PRIMARY KEY,
    game_creation BIGINT,
    game_duration INTEGER,
    platform_id VARCHAR(20),
    queue_id INTEGER,
    game_version VARCHAR(50)
);

-- Table des participants brutes (10 lignes par partie : 5v5)
CREATE TABLE IF NOT EXISTS raw.participants (
    id SERIAL PRIMARY KEY,
    match_id VARCHAR(50),
    puuid VARCHAR(100),
    champion_id INTEGER,
    team_id INTEGER,
    kills INTEGER,
    deaths INTEGER,
    assists INTEGER,
    gold_earned INTEGER,
    total_minions_killed INTEGER,
    total_damage_dealt INTEGER,
    win BOOLEAN
);

-- Index pour les jointures
CREATE INDEX IF NOT EXISTS idx_participants_match ON raw.participants(match_id);
