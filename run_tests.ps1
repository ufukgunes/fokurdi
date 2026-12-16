# Tüm testleri çalıştırır. Kullanım: ./run_tests.ps1  (godot komutu PATH'te olmalı veya $env:GODOT ayarlanmalı)
$godot = if ($env:GODOT) { $env:GODOT } else { (Get-Command godot*console*, godot -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
if (-not $godot) { Write-Error "Godot bulunamadı. `$env:GODOT ile yolunu verin."; exit 2 }

# Betikte ayrıştırma hatası olursa sahne hiç kapanmaz: zaman aşımıyla başarısız say.
function Invoke-GodotScene([string]$scene, [int]$timeoutSec = 300) {
	$p = Start-Process $godot -ArgumentList '--headless', '--path', "`"$PSScriptRoot`"", $scene -NoNewWindow -PassThru
	$null = $p.Handle  # ExitCode okunabilsin diye tutamacı al
	if (-not $p.WaitForExit($timeoutSec * 1000)) {
		$p.Kill()
		Write-Host "ZAMAN AŞIMI: $scene $timeoutSec sn içinde bitmedi (betik ayrıştırma hatası olabilir)" -ForegroundColor Red
		return 124
	}
	return $p.ExitCode
}

& $godot --headless --path $PSScriptRoot --import | Out-Null
$unit = Invoke-GodotScene "res://tests/TestRunner.tscn"
$flow = Invoke-GodotScene "res://tests/FlowTest.tscn"
# Maymun testi: rastgele dokunuşlar, her çalıştırmada başka tohum (hata olursa tohum yazılır, tekrarlanabilir).
$seed = if ($env:MONKEY_SEED) { $env:MONKEY_SEED } else { Get-Random -Maximum 100000 }
$fresh = if ([int]$seed % 2 -eq 1) { " --fresh" } else { "" }  # tek tohumlarda ilk kez açan çocuk
if ([int]$seed % 4 -eq 3) { $fresh += " --owned" }  # bunların yarısında paketler alınmış (deneme sürümü gibi)
$monkey = Invoke-GodotScene "res://tests/MonkeyTest.tscn -- --seconds=30 --seed=$seed$fresh"
if ($unit -eq 0 -and $flow -eq 0 -and $monkey -eq 0) { Write-Host "TÜM TESTLER GEÇTİ" -ForegroundColor Green; exit 0 }
Write-Host "BAŞARISIZ (birim=$unit, akış=$flow, maymun=$monkey tohum=$seed)" -ForegroundColor Red; exit 1
