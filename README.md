# Spicetify automático para Spotify de Microsoft Store

Cada vez que la Microsoft Store actualiza Spotify, Spicetify deja de funcionar: Spotify se instala en una carpeta nueva y los parches se pierden. La solución de siempre es ejecutar `spicetify auto` a mano antes de abrirlo.

Además, la carpeta de la Store (`WindowsApps`) es de solo lectura: Spicetify guarda la copia parcheada en `%APPDATA%\spicetify\AppX` y Spotify solo la carga si se abre con `--app-directory`. Abierto desde el menú Inicio o desde el icono normal de la barra de tareas, sale sin Spicetify.

Este lanzador lo hace solo. Se sustituye el acceso directo de Spotify del escritorio por uno que, sin abrir ninguna ventana:

1. Busca la carpeta actual de Spotify y la corrige en la configuración de Spicetify si ha cambiado.
2. Ejecuta `spicetify auto`, que vuelve a aplicar los parches solo si hace falta.
3. Si hay un Spotify abierto sin Spicetify, lo cierra.
4. Abre Spotify con `--app-directory` apuntando a la copia parcheada.

## Requisitos

- Windows 10 u 11.
- Spotify instalado desde la Microsoft Store.
- [Spicetify](https://spicetify.app) instalado en `%LOCALAPPDATA%\spicetify` y aplicado al menos una vez.

## Instalación

```powershell
powershell -ExecutionPolicy Bypass -File instalar.ps1
```

El instalador:

- copia `spotify-spicetify.ps1` a `%LOCALAPPDATA%\spicetify-auto`;
- guarda una copia fija del icono de Spotify, porque la ruta original cambia con cada actualización;
- hace una copia del acceso directo original (`Spotify-original.lnk`) y reescribe `Spotify.lnk` en el escritorio.

La salida de Spicetify queda en `%LOCALAPPDATA%\spicetify\auto.log` por si algo falla.

## Desinstalar

Copia `%LOCALAPPDATA%\spicetify-auto\Spotify-original.lnk` al escritorio como `Spotify.lnk` y borra la carpeta `%LOCALAPPDATA%\spicetify-auto`.

## Limitaciones

Solo cambia el acceso directo del escritorio. El Spotify del menú Inicio y el icono que ya tuvieras anclado lo abren sin Spicetify. Para usarlo desde la barra de tareas:

1. Clic derecho en el Spotify de la barra → **Desanclar de la barra de tareas**.
2. Clic derecho en `Spotify.lnk` del escritorio → **Mostrar más opciones** → **Anclar a la barra de tareas**.

Con Spotify abierto puede aparecer un segundo icono al lado del anclado: es la ventana de Spotify, que Windows agrupa aparte.
