# =============================================================================
# Script d'import des CSV vers PostgreSQL (PowerShell)
# Exécuter depuis la racine du projet
# =============================================================================

$Container = "datawarehouse-db"
$DB = "game_matches"

Write-Host "Import des CSV..."
docker exec $Container psql -U postgres -d $DB -c "\copy raw.matches(match_id, game_creation, game_duration, platform_id, queue_id, game_version) FROM '/data/matches.csv' CSV HEADER"
docker exec $Container psql -U postgres -d $DB -c "\copy raw.participants(match_id, puuid, champion_id, team_id, kills, deaths, assists, gold_earned, total_minions_killed, total_damage_dealt, win) FROM '/data/participants.csv' CSV HEADER"
Write-Host "Import terminé."
