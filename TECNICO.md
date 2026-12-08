# Notas técnicas (mantenimiento)

Documento interno para el responsable del repositorio. El usuario final solo necesita [`README.md`](README.md).

## Archivos

| Archivo | Función |
| --- | --- |
| `batOffice.bat` | Instalador principal. Se descarga y ejecuta en el equipo destino. |
| `config.xml` | Configuración del ODT (edición, idioma y apps excluidas). |
| `.gitattributes` | Fuerza que `.bat`/`.cmd` se guarden con CRLF real. |
| `README.md` | Guía para el usuario final. |
| `TECNICO.md` | Este documento. |

## Flujo del script

1. Comprueba permisos con `fltmc`. Si no es admin, se eleva con `Start-Process -Verb RunAs` y espera a que termine.
2. Prepara `%TEMP%\InstallOffice2024` (la borra y la recrea).
3. Descarga `setup.exe` y `config.xml` con `curl` (reintentos incluidos).
   - Valida el tamaño de ambos archivos y que el XML contenga `<Configuration>`.
4. Pregunta apps extra. Si eliges alguna, copia `config.xml` a `config.local.xml` y elimina los `<ExcludeApp>` correspondientes con PowerShell. El `config.xml` del repositorio no se modifica.
5. Ejecuta `setup.exe /configure <xml>` y captura `ERRORLEVEL`.
6. Si la instalación fue correcta, ofrece la activación opcional.
7. Limpia instaladores, XMLs, `%TEMP%\InstallOffice2024` y `%TEMP%\Office`, y muestra un resumen.

## URLs

- ODT: `https://officecdn.microsoft.com/pr/wsus/setup.exe`
- Config: `https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/config.xml`
- Activación: `https://get.activated.win` (script de terceros)

## config.xml

- Edición `ProPlus2024Volume`, canal `PerpetualVL2024`, idioma `es-mx`.
- Excluye Access, Lync, OneDrive, OneNote, Outlook, Teams y Publisher; por eso la base queda en Word, Excel y PowerPoint.
- `Display Level="Full"`: el instalador muestra su interfaz.
- `<RemoveMSI />` desinstala versiones previas de Office instaladas con MSI.
- Si cambias las exclusiones, sincroniza el menú de extras de `batOffice.bat` (hay un comentario en el script).

## Códigos de salida

| Código | Significado |
| --- | --- |
| 0 | Correcto |
| 2 | Error de descarga o falta `curl` |
| 3 | Error de entorno o de configuración |
| 4 | La instalación falló |

## Line endings: CRLF obligatorio

`batOffice.bat` **debe** estar en **CRLF**. `cmd.exe` falla con código **255** si recibe un `.bat` en LF, porque lo parsea mal.

- El repositorio guarda el `.bat` con CRLF real gracias a `.gitattributes`:

  ```gitattributes
  *.bat -text whitespace=cr-at-eol
  *.cmd -text whitespace=cr-at-eol
  ```

- **No cambies a `text eol=crlf`**: Git normalizaría el blob a LF y `raw.githubusercontent.com` sirve el blob tal cual (LF), rompiendo la descarga directa.
- Al editar `batOffice.bat`, guárdalo con CRLF. Verifica con:

  ```bash
  file batOffice.bat   # debe decir "with CRLF line terminators"
  ```

## Publicación

1. Editar y probar en Windows.
2. Verificar que el `.bat` sigue en CRLF: `file batOffice.bat`.
3. `git add`, `commit` y `push` a `main`.
4. Confirmar que el raw ya sirve CRLF:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/batOffice.bat | file -
   ```

## Pruebas

- Pensado para Windows 10/11 de 64 bits.
- En Linux no se puede probar de forma funcional (no hay `cmd.exe`); la validación local es estática: ASCII, CRLF, etiquetas `goto`/`call` y `git diff --check`.
- En Windows conviene probar: elevación UAC, descarga, instalación, selección de extras, activación y limpieza.
