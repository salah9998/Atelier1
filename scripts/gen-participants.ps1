$matches = Import-Csv "data\matches.csv"
$champs = 1..10
$lines = @("match_id,puuid,champion_id,team_id,kills,deaths,assists,gold_earned,total_minions_killed,total_damage_dealt,win")
$r = Get-Random
foreach ($m in $matches) {
  $blueWins = (Get-Random -Minimum 0 -Maximum 2) -eq 1
  for ($i = 0; $i -lt 10; $i++) {
    $tid = if ($i -lt 5) { 100 } else { 200 }
    $win = ($tid -eq 100 -and $blueWins) -or ($tid -eq 200 -and -not $blueWins)
    $champ = $champs[(Get-Random -Minimum 0 -Maximum 10)]
    $winStr = if ($win) { "true" } else { "false" }
$lines += "$($m.match_id),$(New-Guid),$champ,$tid,$(Get-Random -Min 0 -Max 15),$(Get-Random -Min 0 -Max 12),$(Get-Random -Min 0 -Max 25),$(Get-Random -Min 8000 -Max 25000),$(Get-Random -Min 100 -Max 400),$(Get-Random -Min 5000 -Max 50000),$winStr"
  }
}
$lines | Out-File -FilePath "data\participants.csv" -Encoding utf8
