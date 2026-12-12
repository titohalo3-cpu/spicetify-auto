# Abre Spotify de Microsoft Store con Spicetify cargado.
#
# La versión de la Store no se puede parchear en su carpeta (WindowsApps es de
# solo lectura): Spicetify guarda la copia parcheada en %APPDATA%\spicetify\AppX
# y Spotify solo la usa si se abre con --app-directory. Abierto desde el menú
# Inicio o la barra de tareas normal, sale sin Spicetify.
#
# Pasos:
#  1. Si la Store ha actualizado Spotify, corrige la ruta en la config.
#  2. "spicetify auto" vuelve a hacer la copia y a parchear si hace falta.
#  3. Si hay un Spotify abierto sin el parche, lo cierra.
#  4. Abre Spotify con --app-directory (si ya estaba abierto bien, solo lo trae al frente).

$spicetify = "$env:LOCALAPPDATA\spicetify\spicetify.exe"
$log       = "$env:LOCALAPPDATA\spicetify\auto.log"
$appDir    = "$env:APPDATA\spicetify\AppX"
$alias     = "$env:LOCALAPPDATA\Microsoft\WindowsApps\Spotify.exe"

if (-not (Test-Path $spicetify)) {
    # Sin Spicetify instalado, abre Spotify tal cual.
    Start-Process "shell:AppsFolder\SpotifyAB.SpotifyMusic_zpdnekdrzrea0!Spotify"
    exit
}

$pkg = Get-AppxPackage SpotifyAB.SpotifyMusic | Select-Object -First 1
if ($pkg) {
    $actual = (& $spicetify config spotify_path 2>$null | Out-String).Trim()
    if ($actual -ne $pkg.InstallLocation) {
        & $spicetify config spotify_path $pkg.InstallLocation *> $null
    }
}

# Con la versión de la Store, Spicetify pregunta antes de hacer la copia: se responde que sí.
"y`ny`ny`n" | & $spicetify auto *> $log

# Proceso principal de Spotify (los secundarios llevan --type=).
function Get-SpotifyPrincipal {
    Get-CimInstance Win32_Process -Filter "Name='Spotify.exe'" |
        Where-Object { $_.CommandLine -notmatch '--type=' }
}

$sinParche = Get-SpotifyPrincipal | Where-Object { $_.CommandLine -notmatch 'app-directory' }
if ($sinParche) {
    Get-Process Spotify -ErrorAction SilentlyContinue | Stop-Process -Force
    # Hay que esperar a que se cierre del todo: si no, el Spotify nuevo
    # le pasa el control al que se está cerrando y no se abre nada.
    for ($i = 0; $i -lt 100 -and (Get-Process Spotify -ErrorAction SilentlyContinue); $i++) {
        Start-Sleep -Milliseconds 100
    }
    Start-Sleep -Seconds 1
}

# Lo abre y comprueba que sale la ventana; si no, lo vuelve a intentar.
for ($intento = 1; $intento -le 3; $intento++) {
    & $alias "--app-directory=$appDir"
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 250
        $ventana = Get-Process Spotify -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowHandle -ne 0 }
        if ($ventana) { exit }
    }
}
