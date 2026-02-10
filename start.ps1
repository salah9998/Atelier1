# =============================================================================
# Script de démarrage complet du projet
# Exécuter depuis la racine du projet
# =============================================================================

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "1. Demarrage Docker Compose..." -ForegroundColor Cyan
docker compose up -d

Write-Host "2. Attente du demarrage de PostgreSQL (30s)..." -ForegroundColor Cyan
Start-Sleep -Seconds 30

Write-Host "3. Import des donnees CSV..." -ForegroundColor Cyan
& "$PSScriptRoot\scripts\import-csv.ps1"

Write-Host "4. Execution des transformations dbt..." -ForegroundColor Cyan
docker compose run --rm dbt run

Write-Host "`nTermine ! Metabase : http://localhost:3000" -ForegroundColor Green
