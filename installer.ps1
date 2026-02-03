# Ermittelt den Ordner, in dem dieses Script liegt
$scriptDir = $PSScriptRoot

# Pfade zu den Dateien relativ zum Script-Pfad setzen
$appsPath = Join-Path $scriptDir "apps.txt"
$extsPath = Join-Path $scriptDir "extensions.txt"

# Prüfen, ob Dateien existieren, bevor wir fortfahren
if (!(Test-Path $appsPath) -or !(Test-Path $extsPath)) {
    Write-Error "Fehler: 'apps.txt' oder 'extensions.txt' wurden nicht im Ordner '$scriptDir' gefunden!"
    exit
}

# Dateien einlesen
$apps = Get-Content $appsPath | Where-Object { $_ -match '\S' }
$exts = Get-Content $extsPath | Where-Object { $_ -match '\S' }

Write-Host "--- SCHRITT 1: Installation der Programme ---" -ForegroundColor Cyan
foreach ($app in $apps) {
    Write-Host "Verarbeite: $app..." -ForegroundColor Yellow
    winget install --id $app --silent --accept-package-agreements --accept-source-agreements
}

# Pfade neu einlesen (für 'code' und 'python')
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "`n--- SCHRITT 2: Konfiguration von VS Code ---" -ForegroundColor Cyan
foreach ($ext in $exts) {
    Write-Host "Extension: $ext" -ForegroundColor Yellow
    # & sorgt dafür, dass der Befehl auch bei Leerzeichen im Pfad korrekt ausgeführt wird
    & code --install-extension $ext --force
}

Write-Host "`n--- SCHRITT 3: Anaconda/Conda Initialisierung ---" -ForegroundColor Cyan
$anacondaPath = "$env:UserProfile\anaconda3\Scripts\conda.exe"
if (Test-Path $anacondaPath) {
    & $anacondaPath "shell.powershell" "hook" | Out-String | Invoke-Expression
    Write-Host "Conda wurde für diese Session aktiviert." -ForegroundColor Green
}

Write-Host "`n--- FERTIG! Dein System ist bereit ---" -ForegroundColor Green