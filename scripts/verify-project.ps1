# =============================================================================
# Script de vérification complète du projet Data Warehouse
# =============================================================================

$ErrorActionPreference = "Continue"
$allGood = $true

Write-Host "`n=== VERIFICATION DU PROJET DATA WAREHOUSE ===" -ForegroundColor Cyan
Write-Host ""

# 1. Vérifier Docker
Write-Host "1. Verification Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    Write-Host "   ✓ Docker: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Docker non disponible" -ForegroundColor Red
    $allGood = $false
}

try {
    $composeVersion = docker compose version 2>&1
    Write-Host "   ✓ Docker Compose: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Docker Compose non disponible" -ForegroundColor Red
    $allGood = $false
}

# 2. Vérifier les conteneurs
Write-Host "`n2. Verification des conteneurs..." -ForegroundColor Yellow
$containers = docker compose ps --format json 2>&1 | ConvertFrom-Json
if ($containers.Count -eq 0) {
    Write-Host "   ⚠ Aucun conteneur en cours d'execution" -ForegroundColor Yellow
    Write-Host "   → Lancer: docker compose up -d" -ForegroundColor Cyan
    $allGood = $false
} else {
    foreach ($c in $containers) {
        $status = $c.State
        $name = $c.Name
        if ($status -eq "running") {
            Write-Host "   ✓ $name : $status" -ForegroundColor Green
        } else {
            Write-Host "   ✗ $name : $status" -ForegroundColor Red
            $allGood = $false
        }
    }
}

# 3. Vérifier PostgreSQL
Write-Host "`n3. Verification PostgreSQL..." -ForegroundColor Yellow
try {
    $pgCheck = docker exec datawarehouse-db pg_isready -U postgres 2>&1
    if ($pgCheck -match "accepting connections") {
        Write-Host "   ✓ PostgreSQL est pret" -ForegroundColor Green
        
        # Vérifier les schémas
        $schemas = docker exec datawarehouse-db psql -U postgres -d game_matches -t -c "SELECT schema_name FROM information_schema.schemata WHERE schema_name IN ('raw', 'dw_dw', 'dw_star');" 2>&1
        if ($schemas -match "raw|dw_dw|dw_star") {
            Write-Host "   ✓ Schemas crees (raw, dw_dw, dw_star)" -ForegroundColor Green
        } else {
            Write-Host "   ⚠ Schemas manquants" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ✗ PostgreSQL non accessible" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ✗ Impossible de se connecter a PostgreSQL" -ForegroundColor Red
    Write-Host "   → Verifier: docker compose ps" -ForegroundColor Cyan
    $allGood = $false
}

# 4. Vérifier les données
Write-Host "`n4. Verification des donnees..." -ForegroundColor Yellow
try {
    $rawMatches = docker exec datawarehouse-db psql -U postgres -d game_matches -t -c "SELECT COUNT(*) FROM raw.matches;" 2>&1
    $rawParticipants = docker exec datawarehouse-db psql -U postgres -d game_matches -t -c "SELECT COUNT(*) FROM raw.participants;" 2>&1
    
    if ($rawMatches -match "\d+" -and [int]$rawMatches.Trim() -gt 0) {
        Write-Host "   ✓ raw.matches : $($rawMatches.Trim()) lignes" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ raw.matches : vide" -ForegroundColor Yellow
        Write-Host "   → Executer: .\scripts\import-csv.ps1" -ForegroundColor Cyan
    }
    
    if ($rawParticipants -match "\d+" -and [int]$rawParticipants.Trim() -gt 0) {
        Write-Host "   ✓ raw.participants : $($rawParticipants.Trim()) lignes" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ raw.participants : vide" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ✗ Erreur lors de la verification des donnees" -ForegroundColor Red
}

# 5. Vérifier le modèle en étoile
Write-Host "`n5. Verification du modele en etoile..." -ForegroundColor Yellow
try {
    $factPerf = docker exec datawarehouse-db psql -U postgres -d game_matches -t -c "SELECT COUNT(*) FROM dw_star.fact_performance;" 2>&1
    if ($factPerf -match "\d+" -and [int]$factPerf.Trim() -gt 0) {
        Write-Host "   ✓ dw_star.fact_performance : $($factPerf.Trim()) lignes" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ dw_star.fact_performance : vide ou inexistant" -ForegroundColor Yellow
        Write-Host "   → Executer: docker compose run --rm dbt run" -ForegroundColor Cyan
    }
} catch {
    Write-Host "   ⚠ Modele en etoile non cree" -ForegroundColor Yellow
    Write-Host "   → Executer: docker compose run --rm dbt run" -ForegroundColor Cyan
}

# 6. Vérifier Metabase
Write-Host "`n6. Verification Metabase..." -ForegroundColor Yellow
try {
    $metabaseHealth = Invoke-WebRequest -Uri "http://localhost:3000/api/health" -TimeoutSec 5 -UseBasicParsing 2>&1
    if ($metabaseHealth.StatusCode -eq 200) {
        Write-Host "   ✓ Metabase accessible sur http://localhost:3000" -ForegroundColor Green
    }
} catch {
    Write-Host "   ⚠ Metabase non accessible" -ForegroundColor Yellow
    Write-Host "   → Verifier: docker compose ps metabase" -ForegroundColor Cyan
}

# 7. Vérifier Dozzle
Write-Host "`n7. Verification Dozzle..." -ForegroundColor Yellow
try {
    $dozzleHealth = Invoke-WebRequest -Uri "http://localhost:8080" -TimeoutSec 5 -UseBasicParsing 2>&1
    if ($dozzleHealth.StatusCode -eq 200) {
        Write-Host "   ✓ Dozzle accessible sur http://localhost:8080" -ForegroundColor Green
    }
} catch {
    Write-Host "   ⚠ Dozzle non accessible" -ForegroundColor Yellow
    Write-Host "   → Verifier: docker compose ps dozzle" -ForegroundColor Cyan
}

# Résumé
Write-Host "`n=== RESUME ===" -ForegroundColor Cyan
if ($allGood) {
    Write-Host "✓ Projet operationnel !" -ForegroundColor Green
    Write-Host "`nAcces:" -ForegroundColor Cyan
    Write-Host "  - Metabase : http://localhost:3000" -ForegroundColor White
    Write-Host "  - Dozzle   : http://localhost:8080" -ForegroundColor White
} else {
    Write-Host "⚠ Certains elements necessitent une attention" -ForegroundColor Yellow
    Write-Host "`nCommandes utiles:" -ForegroundColor Cyan
    Write-Host "  - docker compose ps          (etat des conteneurs)" -ForegroundColor White
    Write-Host "  - docker compose logs <service>  (logs d'un service)" -ForegroundColor White
    Write-Host "  - docker compose up -d        (demarrer la stack)" -ForegroundColor White
}
