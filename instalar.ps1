# Instala el lanzador: copia los scripts a %USERPROFILE%\Scripts\spicetify-auto
# y cambia el acceso directo de Spotify del escritorio para que lo use.
# Uso: powershell -ExecutionPolicy Bypass -File instalar.ps1

$ErrorActionPreference = 'Stop'

# Fuera de AppData a propósito: algunas apps empaquetadas (MSIX) tienen su propia
# copia privada de AppData, y lo que instalen ahí no lo ve el resto de Windows.
$destino = "$env:USERPROFILE\Scripts\spicetify-auto"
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
Remove-Item (Join-Path $destino 'iniciar-vigilante.vbs') -ErrorAction SilentlyContinue

# El vigilante reabre con Spicetify cualquier Spotify abierto sin él (menú Inicio,
# barra de tareas, inicio de Windows). Lo arranca una tarea programada al iniciar
# sesión y la repite cada 5 minutos por si se hubiera cerrado: mientras siga en
# marcha, las repeticiones se ignoran y no se abre nada. La tarea no tiene límite
# de tiempo: el vigilante es la propia tarea.
# "conhost --headless" no muestra ninguna ventana. Con Windows Terminal como consola
# predeterminada, "-WindowStyle Hidden" no basta y se queda una ventana negra abierta.
$conhost = "$env:WINDIR\System32\conhost.exe"
$powershell = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$accion = New-ScheduledTaskAction -Execute $conhost `
    -Argument "--headless `"$powershell`" -NoProfile -ExecutionPolicy Bypass -File `"$destino\vigilante.ps1`""
$alEntrar = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$cada5min = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5)
$ajustes = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero)
$usuario = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName 'SpicetifyAuto' -Action $accion -Trigger $alEntrar, $cada5min `
    -Settings $ajustes -Principal $usuario -Description 'Abre Spotify de la Store siempre con Spicetify' -Force | Out-Null

# Versiones anteriores lo arrancaban desde la clave Run, que Windows puede saltarse.
Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'SpicetifyAuto' -ErrorAction SilentlyContinue

# Copia fija del icono: la ruta de Spotify cambia en cada actualización.
Add-Type -AssemblyName System.Drawing
$ico = [System.Drawing.Icon]::ExtractAssociatedIcon("$($pkg.InstallLocation)\Spotify.exe")
$fs = [IO.File]::Create($icono); $ico.Save($fs); $fs.Close()

if ((Test-Path $lnk) -and -not (Test-Path "$destino\Spotify-original.lnk")) {
    Copy-Item $lnk "$destino\Spotify-original.lnk"
}

$sh = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$sh.TargetPath   = $conhost
$sh.Arguments    = "--headless `"$powershell`" -NoProfile -ExecutionPolicy Bypass -File `"$script`""
$sh.IconLocation = "$icono,0"
$sh.WindowStyle  = 7
$sh.Description  = 'Spotify con Spicetify'
$sh.Save()

# Arranca el vigilante ya, sin esperar al próximo inicio de sesión.
Start-ScheduledTask -TaskName 'SpicetifyAuto'

Write-Host "Listo. Spotify se abrirá con Spicetify desde cualquier sitio."
