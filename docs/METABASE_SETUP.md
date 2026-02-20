# Configuration Metabase - Connexion au Data Warehouse

## Étape 1 : Accéder à Metabase

1. Ouvrir http://localhost:3000
2. Créer un compte administrateur (première connexion)

## Étape 2 : Ajouter la base de données

1. Cliquer sur **"Paramètres"** (icône engrenage) → **"Bases de données"**
2. Cliquer sur **"Ajouter une base de données"**
3. Remplir le formulaire :

| Champ | Valeur |
|-------|--------|
| **Type** | PostgreSQL |
| **Nom** | Game Matches DW |
| **Hôte** | `postgres` |
| **Port** | `5432` |
| **Nom de la base de données** | `game_matches` |
| **Nom d'utilisateur** | `postgres` |
| **Mot de passe** | `postgres` |
| **Schémas à synchroniser** | `raw`, `dw_dw`, `dw_star` |

4. Cliquer sur **"Enregistrer"**

## Étape 3 : Créer des questions (KPIs)

1. Cliquer sur **"Nouveau"** → **"Question"** → **"Requête SQL"**
2. Sélectionner la base **"Game Matches DW"**
3. Coller une requête SQL depuis `docs/KPIs.md`
4. Cliquer sur **"Exécuter"**
5. Choisir le type de visualisation (Bar chart, Line chart, etc.)
6. Cliquer sur **"Sauvegarder"**

## Étape 4 : Créer un dashboard

1. Cliquer sur **"Nouveau"** → **"Dashboard"**
2. Donner un nom (ex. "KPIs Performance Jeu")
3. Cliquer sur **"Ajouter une question"**
4. Sélectionner les questions sauvegardées
5. Organiser les visualisations sur le dashboard
