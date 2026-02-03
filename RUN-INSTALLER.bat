@echo off
:: Dieses Script erzwingt Admin-Rechte und startet den PowerShell-Installer
:: %~dp0 sorgt dafür, dass das Arbeitsverzeichnis dem Speicherort der Batch entspricht

echo Fordere Administratorrechte an...
powershell -Command "Start-Process powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0installer.ps1\"' -Verb RunAs"

if %ERRORLEVEL% EQU 0 (
    echo Installer wurde erfolgreich gestartet.
) else (
    echo Fehler beim Starten des Installers.
)
exit