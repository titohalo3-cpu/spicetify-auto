# Instala el lanzador: copia el script a %LOCALAPPDATA%\spicetify-auto
# y cambia el acceso directo de Spotify del escritorio para que lo use.
# Uso: powershell -ExecutionPolicy Bypass -File instalar.ps1

$ErrorActionPreference = 'Stop'

$destino = "$env:LOCALAPPDATA\spicetify-auto"
$script  = Join-Path $destino 'spotify-spicetify.ps1'
$icono   = Join-Path $destino 'spotify.ico'
$lnk     = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Spotify.lnk'

$pkg = Get-AppxPackage SpotifyAB.SpotifyMusic | Select-Object -First 1
if (-not $pkg) { throw 'No se encuentra Spotify de Microsoft Store.' }
if (-not (Test-Path "$env:LOCALAPPDATA\spicetify\spicetify.exe")) {
    throw 'No se encuentra Spicetify en %LOCALAPPDATA%\spicetify.'
}

New-Item -ItemType Directory -Force $destino | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'spotify-spicetify.ps1') $script -Force
Copy-Item (Join-Path $PSScriptRoot 'vigilante.ps1') (Join-Path $destino 'vigilante.ps1') -Force

# El vigilante arranca al iniciar sesión y reabre con Spicetify cualquier Spotify
# abierto sin él (menú Inicio, barra de tareas, inicio de Windows).
$vigilante = "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$destino\vigilante.ps1`""
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'SpicetifyAuto' -Value $vigilante

# Copia fija del icono: la ruta de Spotify cambia en cada actualización.
Add-Type -AssemblyName System.Drawing
$ico = [System.Drawing.Icon]::ExtractAssociatedIcon("$($pkg.InstallLocation)\Spotify.exe")
$fs = [IO.File]::Create($icono); $ico.Save($fs); $fs.Close()

if ((Test-Path $lnk) -and -not (Test-Path "$destino\Spotify-original.lnk")) {
    Copy-Item $lnk "$destino\Spotify-original.lnk"
}

$sh = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$sh.TargetPath   = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$sh.Arguments    = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$sh.IconLocation = "$icono,0"
$sh.WindowStyle  = 7
$sh.Description  = 'Spotify con Spicetify'
$sh.Save()

# Arranca el vigilante ya, sin esperar al próximo inicio de sesión.
Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @(
    '-NoProfile', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass',
    '-File', "$destino\vigilante.ps1")

Write-Host "Listo. Spotify se abrirá con Spicetify desde cualquier sitio."
