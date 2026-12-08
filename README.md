# Instalador Office LTSC 2024

Script para Windows que instala Office LTSC 2024 (64 bits) mediante el Office Deployment Tool (ODT) y, opcionalmente, lo activa.

## Requisitos

- Windows 10 u 11 de 64 bits.
- Conexión a internet.
- Unos 5 GB de espacio libre.
- No hace falta abrir PowerShell como administrador: el script se eleva solo mediante UAC.

## Uso rápido

Abre PowerShell (no hace falta como administrador) y pega:

```powershell
$bat = Join-Path $env:TEMP 'batOffice.bat'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/batOffice.bat' -OutFile $bat
& $bat
Remove-Item -LiteralPath $bat -Force
```

Sigue las preguntas que aparecen en pantalla. También puedes descargar `batOffice.bat` y ejecutarlo con doble clic.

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

> El instalador usa `<RemoveMSI />`: desinstala versiones anteriores de Office instaladas con MSI. Tenlo en cuenta antes de ejecutarlo.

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

## Si algo falla

- Comprueba la conexión a internet y el espacio libre en disco.
- Cierra cualquier instalador de Office que esté abierto.
- Revisa los logs de Office en `%TEMP%`.
- Si la instalación falla, no se ofrece la activación.
