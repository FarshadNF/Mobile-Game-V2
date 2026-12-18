$ErrorActionPreference = 'Stop'
$sourceDir = 'C:\Users\farsh\Downloads'
$targetDir = 'F:\Mobile Game V2\assets\audio_inbox'
$manifest = @'
sfx_engine_loop|1797589163546|4
sfx_springs_shot|1797589270404|0.3
sfx_rocket_shot|1797589329404|0.7
sfx_saw_shot|1797589334913|0.6
sfx_foam_shot|1797589339524|0.4
sfx_zapper_shot|1797589343360|0.5
sfx_part_catch|1797589389466|0.6
sfx_plate_break|1797589399975|0.5
sfx_crash|1797589407877|1.5
sfx_power_up|1797589416110|0.8
sfx_new_weapon|1797589425943|1
sfx_bomb_popcorn|1797589436254|1.5
sfx_repair_wrench|1797589447304|0.7
sfx_pigeon_squad|1797589469015|1.2
sfx_enemy_charge|1797589479229|0.5
sfx_enemy_shot|1797589487303|0.3
sfx_pigeon_dive|1797589499237|0.8
sfx_crow_caw|1797589509227|0.6
sfx_balloon_pop|1797589519263|0.4
sfx_explosion_small|1797589527852|0.8
sfx_explosion_big|1797589536806|1.6
sfx_cow_moo|1797589543503|1
sfx_chest_open|1797589551801|0.8
sfx_coin|1797589559858|0.25
sfx_king_coo|1797589575306|1.2
sfx_king_angry|1797589583133|1.2
sfx_washer_loop|1797589598246|4
sfx_mom_throw|1797589669749|0.5
sfx_slipper_hit|1797589677049|0.4
sfx_boss_alarm|1797589686166|1.5
sfx_boss_defeat|1797589695177|2
sfx_baron_flyby|1797589703038|2
ui_click|1797589719389|0.15
ui_back|1797589725907|0.2
ui_upgrade|1797589733268|0.9
ui_new_look|1797589741747|1.5
ui_reward|1797589750834|0.8
ui_medal|1797589759092|0.6
ui_dialog_blip|1797589765934|0.1
ui_win_sting|1797589776653|2.5
ui_lose_sting|1797589786975|2
'@
$results = foreach ($line in ($manifest -split "`n")) {
    $parts = $line.Trim() -split '\|'
    if ($parts.Count -ne 3) { continue }
    $name, $stamp, $seconds = $parts
    $matches = @(Get-ChildItem -LiteralPath $sourceDir -File -Filter "*-$stamp.mp3")
    if ($matches.Count -ne 1) { throw "Expected one download for $name ($stamp), found $($matches.Count)" }
    $destination = Join-Path $targetDir "$name.mp3"
    if (Test-Path -LiteralPath $destination) { throw "Refusing to overwrite $destination" }
    Copy-Item -LiteralPath $matches[0].FullName -Destination $destination
    [pscustomobject]@{ name=$name; source=$matches[0].FullName; target=$destination; requested_seconds=[double]$seconds; bytes=(Get-Item -LiteralPath $destination).Length }
}
$results | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath 'F:\Mobile Game V2\gpt_out\AUDIO01-manifest.json' -Encoding utf8
Write-Output "Imported $($results.Count) files."
