# ==============================================================================
# Dev-Environment Installer (PowerShell Core)
# ==============================================================================

$scriptDir = $PSScriptRoot
$appsPath = Join-Path $scriptDir "apps.txt"
$extsPath = Join-Path $scriptDir "extensions.txt"

if (!(Test-Path $appsPath) -or !(Test-Path $extsPath)) {
    Write-Error "Fehler: 'apps.txt' oder 'extensions.txt' fehlen im Ordner '$scriptDir'!"
    exit
}

# 1. Programme einlesen und installieren
$apps = Get-Content $appsPath | Where-Object { $_ -match '\S' }

Write-Host "`n--- SCHRITT 1: Programme installieren (Winget) ---" -ForegroundColor Cyan
foreach ($app in $apps) {
    Write-Host "Verarbeite: $app..." -ForegroundColor Yellow

    # Spezielle Behandlung für Anaconda (Fehlervermeidung Exitcode 2)
    if ($app -like "*Anaconda*") {
        $anacondaTarget = "C:\ProgramData\anaconda3"
        if (Test-Path $anacondaTarget) {
            Write-Host "Alte Anaconda-Reste in $anacondaTarget gefunden. Bereinige Ordner..." -ForegroundColor Gray
            Remove-Item -Path $anacondaTarget -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    # Winget Installation
    winget install --id $app --silent --accept-package-agreements --accept-source-agreements
    
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 0x8A15002B) {
        Write-Warning "Installation von $app fehlgeschlagen (Code: $LASTEXITCODE). Fahre fort..."
    }
}

# 2. Umgebungsvariablen aktualisieren
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# 3. VS Code Extensions konfigurieren
$extensions = Get-Content $extsPath | Where-Object { $_ -match '\S' }

Write-Host "`n--- SCHRITT 2: VS Code Extensions konfigurieren ---" -ForegroundColor Cyan
if (Get-Command code -ErrorAction SilentlyContinue) {
    foreach ($ext in $extensions) {
        Write-Host "Extension: $ext..." -ForegroundColor Yellow
        & code --install-extension $ext --force
    }
}

# 4. LibreOffice Datei-Verknüpfungen & VS Code Integration
Write-Host "`n--- SCHRITT 3: LibreOffice Integration einrichten ---" -ForegroundColor Cyan
$loPath = "C:\Program Files\LibreOffice\program\soffice.exe"
$formats = @(".docx", ".xlsx", ".pptx", ".doc", ".xls", ".ppt")

if (Test-Path $loPath) {
    # Windows-weite Verknüpfung
    foreach ($ext in $formats) {
        Write-Host "Verknüpfe $ext systemweit mit LibreOffice..." -ForegroundColor Gray
        cmd /c "assoc $ext=LibreOffice.Doc"
        cmd /c "ftype LibreOffice.Doc=`"$loPath`" --o `"%1`""
    }

    # VS Code Konfiguration für 'open-in-external-app'
    $vscSettingsPath = Join-Path $env:APPDATA "Code\User\settings.json"
    if (Test-Path $vscSettingsPath) {
        Write-Host "Konfiguriere VS Code für externe Office-Öffnung..." -ForegroundColor Gray
        
        $externalAppConfig = @()
        foreach ($ext in $formats) {
            $cleanExt = $ext.Replace(".", "")
            $externalAppConfig += @{
                extensionName = $cleanExt
                apps = @(@{
                    title = "LibreOffice"
                    openCommand = $loPath.Replace("\", "\\")
                })
            }
        }

        # Lese bestehende Einstellungen
        if (Test-Path $vscSettingsPath) {
            $settingsContent = Get-Content $vscSettingsPath -Raw
            if ($settingsContent) {
                $settings = $settingsContent | ConvertFrom-Json
            } else {
                $settings = @{}
            }
        } else {
            $settings = @{}
        }

        # Füge Konfiguration hinzu oder überschreibe sie
        $settings | Add-Member -MemberType NoteProperty -Name "openInExternalApp.config" -Value $externalAppConfig -Force
        $settings | ConvertTo-Json -Depth 10 | Set-Content $vscSettingsPath
    }
}

# 5. Anaconda Initialisierung
Write-Host "`n--- SCHRITT 4: Anaconda Konfiguration ---" -ForegroundColor Cyan
$anacondaPath = "$env:UserProfile\anaconda3\Scripts\conda.exe"
$anacondaAdminPath = "C:\ProgramData\anaconda3\Scripts\conda.exe"

# Prüfe beide gängigen Installationspfade
$finalConda = if (Test-Path $anacondaPath) { $anacondaPath } else { $anacondaAdminPath }

if (Test-Path $finalConda) {
    & $finalConda "shell.powershell" "hook" | Out-String | Invoke-Expression
    Write-Host "Anaconda erfolgreich registriert." -ForegroundColor Green
}

Write-Host "`n===============================================" -ForegroundColor Green
Write-Host "SETUP ERFOLGREICH ABGESCHLOSSEN!" -ForegroundColor Green
Write-Host "Nutze in VS Code: Rechtsklick -> 'Open in external app'" -ForegroundColor White
Write-Host "===============================================" -ForegroundColor Green

# Neu hinzugefügt: Aufforderung zum Schließen
Write-Host "`nDrücke eine beliebige Taste, um dieses Fenster zu schließen..." -ForegroundColor Yellow
$null = [System.Console]::ReadKey($true)
exit