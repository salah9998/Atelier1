#!/bin/bash
# =============================================================================
# Script d'import des CSV vers PostgreSQL
# Exécuter depuis la racine du projet : ./scripts/import-csv.sh
# =============================================================================

CONTAINER="datawarehouse-db"
DB="game_matches"
DATA_DIR="./data"

echo "Import des CSV..."
docker exec -i $CONTAINER psql -U postgres -d $DB -c "
\copy raw.matches FROM '/data/matches.csv' CSV HEADER
" 2>/dev/null || docker exec -i $CONTAINER psql -U postgres -d $DB -c "\copy raw.matches FROM '/data/matches.csv' CSV HEADER"

docker exec -i $CONTAINER psql -U postgres -d $DB -c "\copy raw.participants FROM '/data/participants.csv' CSV HEADER"

echo "Import terminé."
