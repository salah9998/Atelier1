# KPIs - Indicateurs Clés de Performance

## Agrégations simples

### 1. Taux de victoire global
**Définition métier** : Pourcentage de parties gagnées sur l'ensemble des matchs.

**Formule SQL** :
```sql
SELECT 
  ROUND(AVG(victoire) * 100, 2) AS taux_victoire_pct
FROM dw_star.fact_performance;
```

**Visualisation** : **Number card** (grand nombre avec pourcentage)

**Granularité** : Global

---

### 2. Durée moyenne des parties
**Définition métier** : Temps moyen d'une partie en minutes.

**Formule SQL** :
```sql
SELECT 
  ROUND(AVG(duree_sec) / 60.0, 2) AS duree_moyenne_minutes
FROM dw_star.fact_performance;
```

**Visualisation** : **Number card** (grand nombre avec unité "min")

**Granularité** : Global

---

### 3. Nombre de joueurs actifs
**Définition métier** : Nombre de joueurs uniques ayant participé à au moins une partie.

**Formule SQL** :
```sql
SELECT 
  COUNT(DISTINCT sk_joueur) AS nb_joueurs_actifs
FROM dw_star.fact_performance;
```

**Visualization** : **Number card**

**Granularité** : Global

---

### 4. Score moyen (KDA)
**Définition métier** : Ratio moyen Kills/Deaths/Assists (KDA) par joueur.

**Formule SQL** :
```sql
SELECT 
  ROUND(AVG(kills), 2) AS kills_moyens,
  ROUND(AVG(deaths), 2) AS deaths_moyens,
  ROUND(AVG(assists), 2) AS assists_moyens,
  ROUND(
    CASE 
      WHEN AVG(deaths) > 0 
      THEN (AVG(kills) + AVG(assists)) / AVG(deaths)
      ELSE AVG(kills) + AVG(assists)
    END, 2
  ) AS kda_ratio
FROM dw_star.fact_performance;
```

**Visualisation** : **Table** (4 colonnes)

**Granularité** : Global

---

## Mesures croisées

### 5. Taux de victoire par classe de champion
**Définition métier** : Pourcentage de victoires selon la classe de champion jouée (Tank, Mage, Assassin, etc.).

**Formule SQL** :
```sql
SELECT 
  c.classe,
  COUNT(*) AS nb_parties,
  ROUND(AVG(f.victoire) * 100, 2) AS taux_victoire_pct
FROM dw_star.fact_performance f
JOIN dw_star.dim_champion c ON f.sk_champion = c.sk_champion
GROUP BY c.classe
ORDER BY taux_victoire_pct DESC;
```

**Visualisation** : **Bar chart** (classe en X, taux de victoire en Y)

**Granularité** : Par classe

---

### 6. Évolution du taux de victoire par plateforme
**Définition métier** : Taux de victoire moyen par région/serveur (EUW, NA, KR, etc.).

**Formule SQL** :
```sql
SELECT 
  p.id_plateforme,
  COUNT(*) AS nb_parties,
  ROUND(AVG(f.victoire) * 100, 2) AS taux_victoire_pct,
  ROUND(AVG(f.duree_sec) / 60.0, 2) AS duree_moyenne_min
FROM dw_star.fact_performance f
JOIN dw_star.dim_plateforme p ON f.sk_plateforme = p.sk_plateforme
GROUP BY p.id_plateforme
ORDER BY taux_victoire_pct DESC;
```

**Visualisation** : **Bar chart** (plateforme en X, taux de victoire en Y)

**Granularité** : Par plateforme

---

### 7. Performance week-end vs semaine
**Définition métier** : Comparaison des statistiques de jeu entre les week-ends et les jours de semaine.

**Formule SQL** :
```sql
SELECT 
  t.is_weekend,
  COUNT(*) AS nb_parties,
  ROUND(AVG(f.victoire) * 100, 2) AS taux_victoire_pct,
  ROUND(AVG(f.duree_sec) / 60.0, 2) AS duree_moyenne_min,
  ROUND(AVG(f.kills), 2) AS kills_moyens
FROM dw_star.fact_performance f
JOIN dw_star.dim_temps t ON f.sk_temps = t.sk_temps
GROUP BY t.is_weekend
ORDER BY t.is_weekend;
```

**Visualisation** : **Bar chart** (week-end vs semaine, plusieurs métriques)

**Granularité** : Par période (week-end / semaine)

---

### 8. Distribution des choix de champions par classe
**Définition métier** : Nombre de parties jouées par classe de champion, avec répartition par plateforme.

**Formule SQL** :
```sql
SELECT 
  c.classe,
  p.id_plateforme,
  COUNT(*) AS nb_parties
FROM dw_star.fact_performance f
JOIN dw_star.dim_champion c ON f.sk_champion = c.sk_champion
JOIN dw_star.dim_plateforme p ON f.sk_plateforme = p.sk_plateforme
GROUP BY c.classe, p.id_plateforme
ORDER BY c.classe, nb_parties DESC;
```

**Visualisation** : **Heatmap** (classe en X, plateforme en Y, intensité = nb_parties)

**Granularité** : Par classe × plateforme

---

### 9. Taux de victoire par classe sur carte durant le week-end
**Définition métier** : Question complexe de l'Atelier 2 - Analyse croisée classe × carte × période.

**Formule SQL** :
```sql
SELECT 
  c.classe,
  ca.libelle_carte,
  COUNT(*) AS nb_parties,
  ROUND(AVG(f.victoire) * 100, 2) AS taux_victoire_pct
FROM dw_star.fact_performance f
JOIN dw_star.dim_temps t ON f.sk_temps = t.sk_temps
JOIN dw_star.dim_champion c ON f.sk_champion = c.sk_champion
JOIN dw_star.dim_carte ca ON f.sk_carte = ca.sk_carte
WHERE t.is_weekend = true
GROUP BY c.classe, ca.libelle_carte
ORDER BY taux_victoire_pct DESC;
```

**Visualisation** : **Bar chart** groupé (classe en X, barres par carte, taux de victoire en Y)

**Granularité** : Par classe × carte (filtre week-end)

---

### 10. Évolution des performances par mois
**Définition métier** : Tendances mensuelles du taux de victoire et de la durée moyenne des parties.

**Formule SQL** :
```sql
SELECT 
  t.annee,
  t.mois,
  COUNT(*) AS nb_parties,
  ROUND(AVG(f.victoire) * 100, 2) AS taux_victoire_pct,
  ROUND(AVG(f.duree_sec) / 60.0, 2) AS duree_moyenne_min
FROM dw_star.fact_performance f
JOIN dw_star.dim_temps t ON f.sk_temps = t.sk_temps
GROUP BY t.annee, t.mois
ORDER BY t.annee, t.mois;
```

**Visualisation** : **Line chart** (mois en X, métriques en Y, 2 lignes : taux victoire + durée)

**Granularité** : Par mois

---

## Résumé des KPIs

| # | KPI | Type | Visualisation | Granularité |
|---|-----|------|---------------|-------------|
| 1 | Taux de victoire global | Agrégation simple | Number card | Global |
| 2 | Durée moyenne des parties | Agrégation simple | Number card | Global |
| 3 | Nombre de joueurs actifs | Agrégation simple | Number card | Global |
| 4 | Score moyen (KDA) | Agrégation simple | Table | Global |
| 5 | Taux de victoire par classe | Mesure croisée | Bar chart | Par classe |
| 6 | Taux de victoire par plateforme | Mesure croisée | Bar chart | Par plateforme |
| 7 | Performance week-end vs semaine | Mesure croisée | Bar chart | Par période |
| 8 | Distribution champions par classe | Mesure croisée | Heatmap | Classe × Plateforme |
| 9 | Taux victoire classe/carte/week-end | Mesure croisée | Bar chart groupé | Classe × Carte |
| 10 | Évolution mensuelle | Mesure croisée | Line chart | Par mois |
