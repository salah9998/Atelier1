-- =============================================================================
-- Script d'initialisation : schémas
-- Exécuté au premier démarrage du conteneur PostgreSQL
-- =============================================================================

-- Schéma pour les données brutes (CSV importés)
CREATE SCHEMA IF NOT EXISTS raw;

-- Schéma pour le modèle relationnel normalisé (après transformation dbt)
CREATE SCHEMA IF NOT EXISTS dw;
