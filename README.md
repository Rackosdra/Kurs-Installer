# Auto-Dev-Setup 🚀

Dieses Repository enthält ein automatisiertes Setup-Script, um eine vollständige Python- und Data-Science-Entwicklungsumgebung unter Windows zu installieren.

## 📦 Enthaltene Software
Das Script installiert automatisch die folgenden Programme via **Winget**:
* **Python 3.12** (Offizielle Standalone-Version)
* **Anaconda3** (Environment- & Package-Management)
* **Git** (Versionsverwaltung)
* **Visual Studio Code** (Editor)

## 🧩 VS Code Extensions
Nach der Installation von VS Code werden folgende Erweiterungen automatisch konfiguriert:
* Python (Haupt-Extension)
* Python Debugger
* Pylance (Sprachunterstützung)
* Python Environments
* Jupyter (für Notebooks)

## 📂 Struktur
* `installer.ps1`: Das Haupt-Script (automatisiert Installation & Pfad-Konfiguration).
* `apps.txt`: Enthält die IDs der zu installierenden Programme.
* `extensions.txt`: Enthält die IDs der VS Code Erweiterungen.

## 🚀 Installation

1.  Lade alle Dateien in einen Ordner (z. B. `Kurs-Installer`).
2.  Öffne die **PowerShell als Administrator**.
3.  Setze die Berechtigung zum Ausführen von Scripten (falls nötig):
    ```powershell
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
    ```
4.  Starte das Installations-Script:
    ```powershell
    .\installer.ps1
    ```

## 🛠 Konfiguration
Das Script ist so programmiert, dass es die Textdateien (`apps.txt` & `extensions.txt`) immer im selben Verzeichnis sucht, in dem es selbst liegt (`$PSScriptRoot`). Du kannst die Dateien einfach erweitern, um weitere Software hinzuzufügen.

---
**Hinweis:** Nach der Installation von Anaconda wird ein Neustart des Systems empfohlen, um alle Umgebungsvariablen global verfügbar zu machen.