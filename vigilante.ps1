# Vigilante en segundo plano: se arranca al iniciar sesión y, cada vez que Spotify
# se abre sin Spicetify (desde el menú Inicio, la barra de tareas o al arrancar
# Windows), lo cierra y lo vuelve a abrir con el parche mediante spotify-spicetify.ps1.
# No importa cuántas veces se abra y se cierre Spotify: actúa en todas.
#
# Consume muy poco: cada segundo mira la lista de procesos y solo consulta la línea
# de comandos de Spotify cuando aparece un proceso principal nuevo.

$mutex = New-Object System.Threading.Mutex($false, 'Local\SpicetifyAutoVigilante')
if (-not $mutex.WaitOne(0)) { exit }   # Ya hay un vigilante funcionando.

$lanzador = Join-Path $PSScriptRoot 'spotify-spicetify.ps1'
$principalBueno = $null   # PID del Spotify que ya se ha comprobado que lleva el parche.

# Solo cuentan los intentos fallidos seguidos (Spotify sigue sin parche después de
# reabrirlo). Tras 3 fallos seguidos espera 5 minutos para no entrar en bucle.
$fallos = 0
$pausaHasta = [datetime]::MinValue

function Get-SpotifyPrincipal {
    Get-CimInstance Win32_Process -Filter "Name='Spotify.exe'" |
        Where-Object { $_.CommandLine -notmatch '--type=' } |
        Select-Object -First 1
}

while ($true) {
    try {
        $procesos = Get-Process Spotify -ErrorAction SilentlyContinue

        if (-not $procesos) {
            $principalBueno = $null
        }
        elseif (-not ($principalBueno -and ($procesos.Id -contains $principalBueno)) -and
                (Get-Date) -ge $pausaHasta) {
            $principal = Get-SpotifyPrincipal

            if ($principal -and $principal.CommandLine -match 'app-directory') {
                $principalBueno = $principal.ProcessId
                $fallos = 0
            }
            elseif ($principal) {
                # Abierto sin Spicetify: el lanzador lo cierra y lo reabre con el parche.
                & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $lanzador

                $despues = Get-SpotifyPrincipal
                if ($despues -and $despues.CommandLine -match 'app-directory') {
                    $principalBueno = $despues.ProcessId
                    $fallos = 0
                }
                else {
                    $principalBueno = $null
                    $fallos++
                    if ($fallos -ge 3) {
                        $pausaHasta = (Get-Date).AddMinutes(5)
                        $fallos = 0
                    }
                }
            }
        }
    }
    catch {
        # Un error puntual (p. ej. un proceso que se cierra mientras se consulta)
        # no debe parar el vigilante.
    }

    Start-Sleep -Seconds 1
}
