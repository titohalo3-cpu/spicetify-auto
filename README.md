# Spicetify automático para Spotify de Microsoft Store

Cada vez que la Microsoft Store actualiza Spotify, Spicetify deja de funcionar: Spotify se instala en una carpeta nueva y los parches se pierden. La solución de siempre es ejecutar `spicetify auto` a mano antes de abrirlo.

Además, la carpeta de la Store (`WindowsApps`) es de solo lectura: Spicetify guarda la copia parcheada en `%APPDATA%\spicetify\AppX` y Spotify solo la carga si se abre con `--app-directory`. Abierto desde el menú Inicio, el icono de la barra de tareas o al arrancar Windows, sale sin Spicetify.

Este proyecto lo arregla solo, lo abras desde donde lo abras:

- **`vigilante.ps1`** arranca al iniciar sesión y se queda en segundo plano. Si ve un Spotify abierto sin Spicetify, llama al lanzador para reabrirlo con él. Tarda uno o dos segundos.
- **`spotify-spicetify.ps1`** es el lanzador. Sin abrir ninguna ventana:
  1. corrige la carpeta de Spotify en la configuración de Spicetify si la Store lo ha actualizado;
  2. ejecuta `spicetify auto`, que vuelve a aplicar los parches solo si hace falta;
  3. si hay un Spotify abierto sin Spicetify, lo cierra y espera a que termine;
  4. abre Spotify con `--app-directory` y comprueba que sale la ventana (si no, lo reintenta).

Actúa cada vez que se abre Spotify, da igual cuántas veces lo abras y lo cierres. Consume muy poco: cada segundo mira la lista de procesos y solo consulta la línea de comandos de Spotify cuando aparece uno nuevo. Para no entrar en bucle si algo se rompe, si tres reaperturas seguidas fallan espera 5 minutos antes de volver a intentarlo.

## Requisitos

- Windows 10 u 11.
- Spotify instalado desde la Microsoft Store.
- [Spicetify](https://spicetify.app) instalado en `%LOCALAPPDATA%\spicetify` y aplicado al menos una vez.

## Instalación

```powershell
powershell -ExecutionPolicy Bypass -File instalar.ps1
```

El instalador:

- copia `spotify-spicetify.ps1` y `vigilante.ps1` a `%USERPROFILE%\Scripts\spicetify-auto` (fuera de AppData a propósito: si lo ejecuta una app empaquetada, lo que escriba en AppData puede quedarse en una copia privada que el resto de Windows no ve);
- crea la tarea programada `SpicetifyAuto`, que arranca el vigilante al iniciar sesión y vuelve a comprobar cada 5 minutos que sigue en marcha (si ya lo está, no hace nada), y la lanza ya;
- guarda una copia fija del icono de Spotify, porque la ruta original cambia con cada actualización;
- hace una copia del acceso directo original (`Spotify-original.lnk`) y reescribe `Spotify.lnk` en el escritorio para que use el lanzador directamente.

La salida de Spicetify queda en `%LOCALAPPDATA%\spicetify\auto.log` por si algo falla.

## Desinstalar

```powershell
Stop-ScheduledTask SpicetifyAuto
Unregister-ScheduledTask SpicetifyAuto -Confirm:$false
```

Después copia `%USERPROFILE%\Scripts\spicetify-auto\Spotify-original.lnk` al escritorio como `Spotify.lnk` y borra la carpeta `%USERPROFILE%\Scripts\spicetify-auto`.

## Limitaciones

Si abres Spotify desde la barra de tareas o el menú Inicio, verás que se abre, se cierra y se vuelve a abrir en un par de segundos: es el vigilante poniéndole Spicetify. Desde el acceso directo del escritorio se abre ya parcheado, sin ese salto.
