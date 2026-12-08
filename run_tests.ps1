# Tüm testleri çalıştırır. Kullanım: ./run_tests.ps1  (godot komutu PATH'te olmalı veya $env:GODOT ayarlanmalı)
$godot = if ($env:GODOT) { $env:GODOT } else { (Get-Command godot*console*, godot -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
if (-not $godot) { Write-Error "Godot bulunamadı. `$env:GODOT ile yolunu verin."; exit 2 }
& $godot --headless --path $PSScriptRoot --import | Out-Null
& $godot --headless --path $PSScriptRoot res://tests/TestRunner.tscn
$unit = $LASTEXITCODE
& $godot --headless --path $PSScriptRoot res://tests/FlowTest.tscn
$flow = $LASTEXITCODE
if ($unit -eq 0 -and $flow -eq 0) { Write-Host "TÜM TESTLER GEÇTİ" -ForegroundColor Green; exit 0 }
Write-Host "BAŞARISIZ (birim=$unit, akış=$flow)" -ForegroundColor Red; exit 1
