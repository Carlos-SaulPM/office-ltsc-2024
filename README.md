# Instalador Office LTSC 2024

Script para Windows que instala Office LTSC 2024 (64 bits) mediante el Office Deployment Tool (ODT) y, opcionalmente, lo activa.

## Requisitos

- Windows 10 u 11 de 64 bits.
- Conexión a internet.
- Unos 5 GB de espacio libre.
- No hace falta abrir PowerShell como administrador: el script se eleva solo mediante UAC.

## Uso rápido

En PowerShell:

```powershell
$bat = Join-Path $env:TEMP 'batOffice.bat'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/batOffice.bat' -OutFile $bat
& $bat
Remove-Item -LiteralPath $bat -Force
```

También puedes descargar `batOffice.bat` y ejecutarlo con doble clic.

## Qué instala

Por defecto instala **ProPlus 2024 Volume** con:

- Word
- Excel
- PowerPoint

Durante la ejecución puedes añadir extras:

| Opción | Aplicación |
| --- | --- |
| 1 | Outlook |
| 2 | Teams (si está disponible) |
| 3 | OneDrive |
| 4 | OneNote |
| 5 | Publisher |
| 6 | Access |
| 7 | Skype for Business |

Introduce el número de cada app y pulsa `0` para terminar. Si no eliges ninguna, se instala solo el paquete básico.

## Activación

Al final, si la instalación terminó correctamente, el script pregunta si quieres ejecutar la activación. Por defecto **no** se ejecuta.

> La activación usa un script de terceros (`get.activated.win`) que se ejecuta como administrador. Solo continúa si confías en ese origen. Microsoft Defender puede bloquearlo.

## Limpieza

Al terminar, el script elimina:

- `setup.exe` (ODT)
- `config.xml` y `config.local.xml`
- La carpeta temporal `%TEMP%\InstallOffice2024`
- La carpeta de descarga temporal `%TEMP%\Office` que crea el ODT

Si usas el comando de uso rápido, el lanzador `%TEMP%\batOffice.bat` también se elimina al terminar.

Los logs de Office se conservan en `%TEMP%` por si necesitas revisarlos.

## Personalización

La configuración base está en [`config.xml`](config.xml). El script la descarga desde la rama `main` y, si eliges extras, genera una copia temporal `config.local.xml` quitando los `<ExcludeApp>` correspondientes. El `config.xml` del repositorio no se modifica.

Si quieres cambiar el idioma, la edición o las apps por defecto, edita `config.xml` y sube el cambio a `main`.

> `<RemoveMSI />` desinstala versiones anteriores de Office instaladas con MSI. Tenlo en cuenta antes de ejecutar el script.

## Notas

- `setup.exe` se descarga desde el CDN oficial de Microsoft y se valida antes de continuar.
- Si la instalación falla, no se ofrece la activación.
- El script devuelve un código de salida distinto de cero si algo falla.
