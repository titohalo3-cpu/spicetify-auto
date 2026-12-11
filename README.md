# Spicetify automático para Spotify de Microsoft Store

Cada vez que la Microsoft Store actualiza Spotify, Spicetify deja de funcionar: Spotify se instala en una carpeta nueva y los parches se pierden. La solución de siempre es ejecutar `spicetify auto` a mano antes de abrirlo.

Este lanzador lo hace solo. Se sustituye el acceso directo de Spotify del escritorio por uno que, sin abrir ninguna ventana:

1. Busca la carpeta actual de Spotify y la corrige en la configuración de Spicetify si ha cambiado.
2. Ejecuta `spicetify auto`, que vuelve a aplicar los parches solo si hace falta y abre Spotify.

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

Solo cambia el acceso directo del escritorio. Si abres Spotify desde el menú Inicio o desde un icono anclado antes, se salta este paso: ancla a la barra de tareas el acceso directo nuevo.
