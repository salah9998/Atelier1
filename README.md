# Data Warehouse -- Analyse de parties de jeu vidéo

**Ateliers 1, 2 et 3 -- Entrepôt de données et BI**

------------------------------------------------------------------------

## 👥 Équipe

-   EL HASNAOUI SALAHEDDINE\
-   FARIISSE MOHAMED AMINE

------------------------------------------------------------------------

## 🎮 Jeu choisi + lien du dataset

**Jeu :** League of Legends (MOBA, matchs classés)

**Dataset :**\
https://www.kaggle.com/datasets/paololol/league-of-legends-rankeds-2022

**Contenu et caractéristiques :**\
Parties ranked avec statistiques in‑game par participant : kills,
deaths, assists, gold, CS, dégâts, champion, durée, victoire.\
Granularité : 1 match avec 10 participants (5v5). Jeu à fortes
interactions.

------------------------------------------------------------------------

## ⚙️ Prérequis d'installation

-   Docker Desktop installé et démarré\
-   Docker Compose v2+\
-   PowerShell (Windows) ou Bash (Linux/Mac)\
-   Ports libres : **5432**, **3000**, **8080**\
-   8 Go RAM recommandés

------------------------------------------------------------------------

## ⚡ **Lancement en une commande**
```powershell
.\start.ps1

------------------------------------------------------------------------

## 🚀 Procédure de lancement complet de la stack



``` powershell
# 1. Lancer les conteneurs
docker compose up -d

# 2. Vérifier que les services tournent
docker compose ps

# 3. Importer les données CSV
.\scripts\import-csv.ps1

# 4. Exécuter les transformations dbt
docker compose run --rm dbt run
```

**Accès aux services :**

-   Metabase : http://localhost:3000\
-   Dozzle (logs) : http://localhost:8080

**Connexion Metabase au Data Warehouse :**

-   Type : PostgreSQL\
-   Hôte : `postgres`\
-   Port : `5432`\
-   Base : `game_matches`\
-   Utilisateur : `postgres`\
-   Mot de passe : `postgres`

------------------------------------------------------------------------

## 🔧 Valeurs configurables

  Composant    Variable            Valeur par défaut
  ------------ ------------------- -------------------
  PostgreSQL   POSTGRES_USER       postgres
  PostgreSQL   POSTGRES_PASSWORD   postgres
  PostgreSQL   POSTGRES_DB         game_matches
  dbt          DBT_HOST            postgres
  dbt          DBT_USER            postgres
  dbt          DBT_PASSWORD        postgres
  dbt          DBT_DATABASE        game_matches
  Ports        postgres            5432
  Ports        metabase            3000
  Ports        dozzle              8080

👉 Modifier dans `docker-compose.yml` si nécessaire.

------------------------------------------------------------------------

## 🧩 Modèle relationnel (Atelier 1)

**Tables principales :**\
PLATEFORME, PARTIE, JOUEUR, CHAMPION, JOUEUR_PARTIE, STATISTIQUE_JOUEUR.

**Implémentation :** schémas `raw` et `dw_dw` via dbt.

------------------------------------------------------------------------

## ⭐ Schéma dimensionnel (Atelier 2)

**Table de faits :** `fact_performance`\
Granularité : 1 ligne = 1 participant par match.

**Mesures :** - duree_sec - kills - deaths - assists - gold - cs -
damage - victoire

**Dimensions :** 
- dim_temps\
- dim_joueur\
- dim_champion\
- dim_plateforme\
- dim_carte

**Image :** `docs/schema-dimensionnel.png`

------------------------------------------------------------------------

## 📊 Centralisation des logs (Atelier 3)

**Outil :** 
Dozzle\
URL : http://localhost:8080

Tous les logs stdout/stderr des conteneurs sont visibles dans Dozzle.

**Erreur type simulée :** échec de connexion PostgreSQL\
Exemple : `could not translate host name "postgres" to address`

**Diagnostic :** 1. Ouvrir Dozzle\
2. Sélectionner le conteneur concerné\
3. Lire les logs en temps réel

**Correction :**

``` powershell
docker compose start datawarehouse-db
docker compose run --rm dbt run
```

------------------------------------------------------------------------

## ⚠️ Points de vigilance pour l'ajout d'un service

-   Utiliser `depends_on` avec `condition: service_healthy`\
-   Ajouter un **healthcheck** aux services critiques\
-   Utiliser le **nom du service Docker** comme hostname\
-   Préférer les variables d'environnement\
-   Utiliser des volumes nommés pour la persistance\
-   Vérifier la sortie des logs stdout/stderr\
-   Respecter l'ordre : **DB → ELT → BI → Monitoring**

------------------------------------------------------------------------

## ⚡ Démarrage rapide (correcteur)

``` powershell
docker compose up -d
```

Attendre \~30 s puis :

``` powershell
.\scripts\import-csv.ps1
docker compose run --rm dbt run
```

**Accès :** 
- Metabase : http://localhost:3000\
- Dozzle : http://localhost:8080

------------------------------------------------------------------------
