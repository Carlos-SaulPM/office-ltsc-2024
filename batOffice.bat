@echo off
setlocal
set "SELF=%~f0"
set "WORKDIR=%TEMP%\InstallOffice2024"
set "EXIT_CODE=0"
set "ELEVATED_EXIT="
set "ODT_EXIT="
set "EXTRA_IDS="
set "ACTIVATION_STATUS="
set "CONFIG_FILE=config.xml"
set "DO_ACTIVATE="
set "ADD_EXTRAS="

title Office LTSC 2024 - Instalador

call :banner

:: ---------------------------------------------------
:: 1. PERMISOS DE ADMINISTRADOR
:: ---------------------------------------------------
call :step "1/5" "Comprobando permisos de administrador..."
fltmc >nul 2>&1
if not errorlevel 1 goto :is_admin

echo [!] No hay permisos de administrador.
echo [!] Solicitando elevacion de privilegios...
echo [!] Se abrira una ventana elevada. Esta ventana esperara a que termine.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $p = Start-Process -FilePath $env:SELF -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { exit 1 }"
set "ELEVATED_EXIT=%ERRORLEVEL%"
if not "%ELEVATED_EXIT%"=="0" (
    echo [ERROR] La ejecucion elevada termino con errores. Codigo: %ELEVATED_EXIT%
    echo [ERROR] Si cancelaste el aviso de UAC, vuelve a ejecutar el script y acepta.
    echo Pulsa una tecla para cerrar...
    pause >nul
)
exit /b %ELEVATED_EXIT%

:is_admin
echo [OK]  Permisos confirmados.

:: ---------------------------------------------------
:: 2. CARPETA TEMPORAL
:: ---------------------------------------------------
call :step "2/5" "Preparando carpeta temporal..."
if exist "%WORKDIR%" (
    rd /s /q "%WORKDIR%" >nul 2>&1
    if exist "%WORKDIR%" (
        echo [ERROR] No se pudo limpiar "%WORKDIR%".
        echo [ERROR] Cierra cualquier instalador de Office abierto e intentalo de nuevo.
        set "EXIT_CODE=3"
        goto :cleanup
    )
)
mkdir "%WORKDIR%" >nul 2>&1
if not exist "%WORKDIR%" (
    echo [ERROR] No se pudo crear "%WORKDIR%".
    set "EXIT_CODE=3"
    goto :cleanup
)
cd /d "%WORKDIR%"
if errorlevel 1 (
    echo [ERROR] No se pudo acceder a "%WORKDIR%".
    set "EXIT_CODE=3"
    goto :cleanup
)
echo [OK]  Carpeta lista.

:: ---------------------------------------------------
:: 3. DESCARGAS
:: ---------------------------------------------------
where curl >nul 2>&1
if errorlevel 1 (
    echo [ERROR] No se encontro curl.exe. Actualiza Windows o instala curl.
    set "EXIT_CODE=2"
    goto :cleanup
)

call :step "3/5" "Descargando instalador de Office (ODT)..."
curl -fsSL --retry 3 --retry-delay 2 -o "setup.exe" "https://officecdn.microsoft.com/pr/wsus/setup.exe"
if errorlevel 1 goto :download_error
call :check_file "setup.exe" 1000000
if errorlevel 1 goto :download_error
echo [OK]  setup.exe descargado.

call :step "4/5" "Descargando configuracion..."
curl -fsSL --retry 3 --retry-delay 2 -o "config.xml" "https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/config.xml"
if errorlevel 1 goto :download_error
call :check_file "config.xml" 100
if errorlevel 1 goto :download_error
findstr /c:"<Configuration>" "config.xml" >nul 2>&1
if errorlevel 1 goto :config_error
echo [OK]  config.xml descargado.

:: ---------------------------------------------------
:: 4. SELECCION DE APLICACIONES
:: ---------------------------------------------------
call :step "5/5" "Seleccion de aplicaciones"
echo [INFO] Base: Word, Excel, PowerPoint
echo.
set /p "ADD_EXTRAS=[?] Anadir apps extra? [s/N]: "
if /i "%ADD_EXTRAS:~0,1%"=="s" goto :ask_extras
goto :extras_apply

:ask_extras
:: Mantener esta lista sincronizada con los ExcludeApp de config.xml
echo.
echo   [1] Outlook
echo   [2] Teams
echo   [3] OneDrive
echo   [4] OneNote
echo   [5] Publisher
echo   [6] Access
echo   [7] Skype for Business
echo   [0] Terminar
echo.
:ask_extra_loop
set "EXTRA_NUM="
set /p "EXTRA_NUM=Numero (0 para terminar): "
if not defined EXTRA_NUM goto :extras_apply
if "%EXTRA_NUM%"=="0" goto :extras_apply
if "%EXTRA_NUM%"=="1" call :add_extra Outlook
if "%EXTRA_NUM%"=="2" call :add_extra Teams
if "%EXTRA_NUM%"=="3" call :add_extra OneDrive
if "%EXTRA_NUM%"=="4" call :add_extra OneNote
if "%EXTRA_NUM%"=="5" call :add_extra Publisher
if "%EXTRA_NUM%"=="6" call :add_extra Access
if "%EXTRA_NUM%"=="7" call :add_extra Lync
goto :ask_extra_loop

:extras_apply
if defined EXTRA_IDS (
    copy /y "config.xml" "config.local.xml" >nul 2>&1
    if errorlevel 1 goto :config_error
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $p='config.local.xml'; [xml]$x=Get-Content -Raw -LiteralPath $p; $ids=$env:EXTRA_IDS -split ','; $x.SelectNodes('//ExcludeApp') | Where-Object { $ids -contains $_.ID } | ForEach-Object { [void]$_.ParentNode.RemoveChild($_) }; $x.Save((Join-Path (Get-Location) $p))"
    if errorlevel 1 goto :config_error
    set "CONFIG_FILE=config.local.xml"
    echo [INFO] Extras: %EXTRA_IDS%
) else (
    echo [INFO] Extras: ninguno
)

:: ---------------------------------------------------
:: 5. INSTALACION
:: ---------------------------------------------------
echo.
echo [INFO] Instalando Office LTSC 2024...
echo [INFO] Se abrira la ventana del instalador. No cierres este proceso.
echo.
setup.exe /configure "%CONFIG_FILE%"
set "ODT_EXIT=%ERRORLEVEL%"
if not "%ODT_EXIT%"=="0" (
    echo.
    echo [ERROR] La instalacion no termino correctamente. Codigo: %ODT_EXIT%
    echo [ERROR] Causas comunes: sin espacio en disco, sin internet o conflicto con otra version de Office.
    set "EXIT_CODE=4"
    goto :cleanup
)
echo [OK]  Instalacion completada.

:: ---------------------------------------------------
:: 6. ACTIVACION OPCIONAL
:: ---------------------------------------------------
echo.
echo [WARN] La activacion ejecuta un script de terceros como administrador.
echo [WARN] Solo continua si confias en el origen. Defender puede bloquearlo.
set /p "DO_ACTIVATE=[?] Ejecutar activacion ahora? [s/N]: "
if /i "%DO_ACTIVATE:~0,1%"=="s" goto :do_activation
set "ACTIVATION_STATUS=omitida"
goto :activation_done

:do_activation
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://get.activated.win | iex"
if errorlevel 1 (
    set "ACTIVATION_STATUS=con errores o bloqueada"
    echo.
    echo [WARN] La activacion termino con errores o fue bloqueada.
    echo [WARN] Puedes ejecutarla manualmente mas tarde.
) else (
    set "ACTIVATION_STATUS=completada"
    echo.
    echo [OK]  Activacion finalizada.
)
:activation_done

:: ---------------------------------------------------
:: 7. LIMPIEZA Y RESUMEN
:: ---------------------------------------------------
goto :cleanup

:download_error
echo.
echo [ERROR] No se pudo descargar un archivo necesario.
echo [ERROR] Revisa tu conexion a internet e intentalo de nuevo.
set "EXIT_CODE=2"
goto :cleanup

:config_error
echo.
echo [ERROR] El archivo config.xml no es valido o no se pudo preparar.
set "EXIT_CODE=3"
goto :cleanup

:cleanup
echo.
if "%EXIT_CODE%"=="0" (
    echo [OK]  Proceso finalizado.
    echo [INFO] Apps base: Word, Excel, PowerPoint
    if defined EXTRA_IDS echo [INFO] Extras: %EXTRA_IDS%
    if defined ACTIVATION_STATUS echo [INFO] Activacion: %ACTIVATION_STATUS%
    echo [INFO] Logs de Office: "%TEMP%"
    echo [INFO] Puedes verificar el estado en Word ^> Cuenta.
) else (
    echo [ERROR] Proceso finalizado con errores. Codigo: %EXIT_CODE%
    echo [INFO] Logs de Office: "%TEMP%"
)
echo.

:: Borrar instaladores, XMLs y carpeta temporal
if exist "%WORKDIR%\setup.exe" del /f /q "%WORKDIR%\setup.exe" >nul 2>&1
if exist "%WORKDIR%\config.xml" del /f /q "%WORKDIR%\config.xml" >nul 2>&1
if exist "%WORKDIR%\config.local.xml" del /f /q "%WORKDIR%\config.local.xml" >nul 2>&1
if exist "%WORKDIR%\Office" rd /s /q "%WORKDIR%\Office" >nul 2>&1
cd /d "%TEMP%" >nul 2>&1
if exist "%TEMP%\Office" rd /s /q "%TEMP%\Office" >nul 2>&1
if exist "%WORKDIR%" rd /s /q "%WORKDIR%" >nul 2>&1
if exist "%WORKDIR%" (
    echo [WARN] No se pudo borrar todo "%WORKDIR%". Puedes eliminarla manualmente.
) else (
    echo [INFO] Archivos temporales eliminados.
)

if "%EXIT_CODE%"=="0" (
    echo La ventana se cerrara en 10 segundos ^(pulsa una tecla para salir ya^)...
    timeout /t 10 >nul 2>&1
) else (
    echo Pulsa una tecla para cerrar...
    pause >nul
)
exit /b %EXIT_CODE%

:banner
echo ============================================================
echo   Office LTSC 2024 - Instalador
echo ============================================================
echo.
exit /b 0

:step
echo.
echo [%~1] %~2
exit /b 0

:check_file
if not exist "%~1" exit /b 1
for %%F in ("%~1") do if %%~zF LSS %~2 exit /b 1
exit /b 0

:add_extra
if defined EXTRA_IDS (
    set "EXTRA_IDS=%EXTRA_IDS%,%~1"
) else (
    set "EXTRA_IDS=%~1"
)
exit /b 0
