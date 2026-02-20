# Vérification – Ateliers 1, 2 et 3

## Atelier 1 – Statistiques de parties

| Exigence | Statut | Où c’est fait |
|----------|--------|----------------|
| **Étape 1 – Jeu de données** | | |
| Plusieurs (dizaines de) milliers de parties | ✅ | Lien Kaggle ; données démo dans `data/` |
| Statistiques in-game (pas seulement joueur + résultat) | ✅ | kills, deaths, assists, gold, CS, dégâts, etc. |
| Jeu à fortes interactions (pas puzzle/plateau) | ✅ | League of Legends (MOBA) |
| **Étape 2 – Architecture technique** | | |
| ELT via docker-compose | ✅ | `docker-compose.yml` |
| Extract/Load : PostgreSQL + import CSV en tables | ✅ | `postgres` + `scripts/init/`, `scripts/import-csv.ps1` |
| Transformation : dbt (SQL) | ✅ | `dbt_project/` |
| Visualisation : Metabase | ✅ | Service `metabase` |
| README : lien vers le jeu de données | ✅ | Section « Jeu choisi + lien du dataset » |
| README : présentation brève + caractéristiques | ✅ | Paragraphe « Contenu et caractéristiques » |
| README : prénom et initiale du nom des membres | ✅ | Section « Équipe » |
| **Étape 3 – Modèle relationnel** | | |
| Modèle relationnel (ERD/MCD) en forme normale | ✅ | Section « Modèle relationnel » du README |
| Inclus dans le README | ✅ | Idem |
| **Étape 4 – Chargement des données** | | |
| Transformations brutes → modèle relationnel | ✅ | `dbt_project/models/staging/` + `dbt_project/models/dw/` |

---

## Atelier 2 – Modèle dimensionnel

| Exigence | Statut | Où c’est fait |
|----------|--------|----------------|
| **Étape 1 – Modélisation dimensionnelle** | | |
| Schéma en étoile | ✅ | `dbt_project/models/star/` |
| Table(s) de faits identifiées (mesures, granularité) | ✅ | `fact_performance` (1 ligne = 1 participant/match) |
| Dimensions : temps, joueurs, personnages/classes, cartes | ✅ | dim_temps, dim_joueur, dim_champion, dim_plateforme, dim_carte |
| Modèle permet « taux de victoire par classe sur carte en week-end » | ✅ | Filtres is_weekend, groupe par classe et carte |
| Image du schéma dimensionnel dans le dépôt | ✅ | `docs/schema-dimensionnel.png` (ou référence README) |
| README mis à jour avec schéma | ✅ | Section « Schéma dimensionnel en étoile » |
| **Étape 2 – Alimentation des dimensions** | | |
| Outil Atelier 1 (dbt) pour remplir les dimensions | ✅ | `dbt_project/models/star/dim_*.sql` |
| Unicité des membres des dimensions | ✅ | `SELECT DISTINCT` + `ROW_NUMBER()` |
| Clés techniques (surrogate keys) | ✅ | sk_temps, sk_joueur, sk_champion, sk_plateforme, sk_carte |
| Nettoyage / transformation (dates, libellés, classes) | ✅ | dim_temps (is_weekend), dim_carte (libelle), dim_champion (classe) |
| **Étape 3 – Remplissage des faits** | | |
| Remplissage de la table de faits | ✅ | `fact_performance.sql` |
| Récupération des clés étrangères vers les dimensions | ✅ | Jointures vers toutes les dimensions |
| Mesures (durée, scores, dégâts, etc.) | ✅ | duree_sec, kills, deaths, assists, gold, cs, damage, victoire |
| Intégrité référentielle faits–dimensions | ✅ | INNER JOIN dans `fact_performance.sql` |

---

## Atelier 3 – Visualisation

| Exigence | Statut | Où c’est fait |
|----------|--------|----------------|
| **Étape 1 – Déploiement BI** | | |
| Outil de visualisation dans l’architecture (conteneurs) | ✅ | Metabase dans `docker-compose.yml` |
| Connexion directe au Data Warehouse | ✅ | Metabase → PostgreSQL (base `game_matches`) |
| Service BI démarre via docker-compose | ✅ | `docker compose up -d` |
| **Étape 2 – Indicateurs (KPIs)** | | |
| Au moins 5 KPIs | ✅ | 10 KPIs dans `docs/KPIs.md` |
| Au moins 2 agrégations simples | ✅ | 4 : taux victoire, durée moyenne, joueurs actifs, KDA |
| Au moins 2 mesures croisées | ✅ | 6 : par classe, plateforme, week-end, heatmap, etc. |
| Mesures croisées avec graphique pertinent | ✅ | Bar chart, Line chart, Heatmap indiqués dans KPIs.md |
| **Étape 3 – Centralisation des logs** | | |
| Service de gestion des logs (ex. Dozzle) | ✅ | `dozzle` dans `docker-compose.yml` |
| Logs de tous les conteneurs (DB, ELT, BI) en un point | ✅ | Dozzle lit via Docker socket |
| stdout/stderr consultables depuis l’interface | ✅ | Dozzle affiche les logs en temps réel |
| Erreur type documentée dans le README | ✅ | Section « Centralisation des logs – Erreur type » |
| **Étape 4 – Documentation** | | |
| Prérequis d’installation | ✅ | Section « Prérequis d’installation » du README |
| Procédure de lancement complet de la stack | ✅ | Section « Procédure de lancement » |
| Valeurs configurables | ✅ | Tableau « Valeurs configurables » |
| Points de vigilance pour l’ajout d’un service | ✅ | Section « Points de vigilance » |
