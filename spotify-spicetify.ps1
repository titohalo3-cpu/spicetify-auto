# Abre Spotify con Spicetify aplicado, sin tener que ejecutar "spicetify auto" a mano.
# Si la Microsoft Store ha actualizado Spotify, la carpeta de instalación cambia:
# el script corrige la ruta en la config de Spicetify y "spicetify auto"
# vuelve a aplicar los parches antes de abrir Spotify.

$spicetify = "$env:LOCALAPPDATA\spicetify\spicetify.exe"
$log = "$env:LOCALAPPDATA\spicetify\auto.log"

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

& $spicetify auto *> $log
