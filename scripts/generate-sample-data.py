#!/usr/bin/env python3
"""
Génère des données d'exemple pour le projet (format League of Legends).
Exécuter : python scripts/generate-sample-data.py
"""
import csv
import random
import uuid
from pathlib import Path

# Champions LoL (id, nom)
CHAMPIONS = [(1, "Aatrox"), (2, "Ahri"), (3, "Akali"), (4, "Akshan"), (5, "Alistar"),
             (6, "Amumu"), (7, "Anivia"), (8, "Annie"), (9, "Aphelios"), (10, "Ashe")]
PLATFORMS = ["EUW1", "NA1", "KR", "BR1"]
VERSIONS = ["14.1", "14.2", "13.24"]

def main():
    base = Path(__file__).parent.parent
    data_dir = base / "data"
    data_dir.mkdir(exist_ok=True)

    n_matches = 500  # Plusieurs dizaines de milliers simulé avec 500 pour demo
    matches = []
    participants = []

    for i in range(n_matches):
        match_id = f"EUW1_{i}_{uuid.uuid4().hex[:8]}"
        duration = random.randint(900, 3600)  # 15-60 min
        game_creation = 1704067200000 + i * 3600000  # Jan 2024 + offset

        matches.append({
            "match_id": match_id,
            "game_creation": game_creation,
            "game_duration": duration,
            "platform_id": random.choice(PLATFORMS),
            "queue_id": 420,  # Ranked Solo
            "game_version": random.choice(VERSIONS)
        })

        # 10 participants par partie (5v5)
        blue_wins = random.choice([True, False])
        for j in range(10):
            team_id = 100 if j < 5 else 200
            win = (team_id == 100 and blue_wins) or (team_id == 200 and not blue_wins)
            champ = random.choice(CHAMPIONS)[0]
            kills = random.randint(0, 15)
            deaths = random.randint(0, 12)
            assists = random.randint(0, 25)

            participants.append({
                "match_id": match_id,
                "puuid": str(uuid.uuid4()),
                "champion_id": champ,
                "team_id": team_id,
                "kills": kills,
                "deaths": deaths,
                "assists": assists,
                "gold_earned": random.randint(8000, 25000),
                "total_minions_killed": random.randint(100, 400),
                "total_damage_dealt": random.randint(5000, 50000),
                "win": win
            })

    # Écrire matches.csv
    with open(data_dir / "matches.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=matches[0].keys())
        w.writeheader()
        w.writerows(matches)

    # Écrire participants.csv
    with open(data_dir / "participants.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=participants[0].keys())
        w.writeheader()
        w.writerows(participants)

    print(f"Généré : {len(matches)} parties, {len(participants)} participants")
    print(f"Fichiers : {data_dir / 'matches.csv'}, {data_dir / 'participants.csv'}")

if __name__ == "__main__":
    main()
