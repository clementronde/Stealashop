# Installe le plugin local « V1 candidate » dans Studio (voir V1Candidate.lua).
# Lancer depuis la racine du dépôt :  powershell -ExecutionPolicy Bypass -File tools\ironix\plugin-studio\installer.ps1
$dossier = Join-Path $env:LOCALAPPDATA "Roblox\Plugins"
New-Item -ItemType Directory -Force -Path $dossier | Out-Null
Copy-Item -Force (Join-Path $PSScriptRoot "V1Candidate.lua") (Join-Path $dossier "V1Candidate.lua")
Write-Host "Plugin installé dans $dossier. Rouvre Studio si le bouton « V1 candidate » n'apparaît pas dans l'onglet Plugins."
