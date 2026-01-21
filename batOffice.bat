@echo off
setlocal EnableDelayedExpansion

:: ---------------------------------------------------
:: 0. VERIFICACIÓN DE PERMISOS DE ADMINISTRADOR
:: ---------------------------------------------------
:: Intentamos escribir en una zona de sistema para probar permisos
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [OK] Permisos de Administrador confirmados.
) else (
    echo [!] El script no tiene permisos de Administrador.
    echo [!] Solicitando elevacion de privilegios...
    
    :: Se relanza el script actual usando PowerShell con el verbo RunAs
    powershell -Command "Start-Process cmd -ArgumentList '/c, %~f0' -Verb RunAs"
    exit /b
)

:: ---------------------------------------------------
:: PREPARACIÓN DEL ENTORNO
:: ---------------------------------------------------
:: Nos movemos al directorio temporal correcto
cd /d "%TEMP%"

:: Crear una carpeta dedicada para evitar conflictos con otros archivos setup.exe
if not exist "InstallOffice2024" mkdir "InstallOffice2024"
cd "InstallOffice2024"

echo "Descargando Herramienta de Implementacion de Office (ODT)..."
curl -L -o setup.exe "https://officecdn.microsoft.com/pr/wsus/setup.exe"

echo "Descargando archivo de configuracion..."
:: Asegúrate de que este link apunte a tu archivo RAW actualizado en GitHub
curl -L -o config.xml "https://raw.githubusercontent.com/Carlos-SaulPM/office-ltsc-2024/main/config.xml"

:: ---------------------------------------------------
:: 1. INSTALACIÓN DE OFFICE
:: ---------------------------------------------------
echo.
echo "Iniciando instalacion de Office LTSC 2024..."
echo "IMPORTANTE: Si la configuracion esta en modo 'None', no veras ventanas."
echo "Por favor espera a que este script continue..."
echo.

:: Ejecutamos el setup. Si falla, mostramos el código de error.
start /wait setup.exe /configure config.xml

if %ERRORLEVEL% EQU 0 (
    echo [EXITO] La instalacion de Office parece haber terminado correctamente.
) else (
    echo [ERROR] Hubo un problema con la instalacion. Codigo de error: %ERRORLEVEL%
    echo Posibles causas: Espacio en disco, internet inestable o conflicto con otra version de Office.
    pause
)

:: ---------------------------------------------------
:: 2. SECCIÓN DE ACTIVACIÓN
:: ---------------------------------------------------
echo.
echo "Iniciando script de activacion (MAS)..."
echo "Se abrira una ventana de PowerShell. Sigue las instrucciones ahi."
echo.

:: El script de activación también necesita permisos, pero ya los tenemos heredados
powershell -Command "irm https://get.activated.win | iex"

:: ---------------------------------------------------
:: 3. LIMPIEZA
:: ---------------------------------------------------
echo.
echo "Limpiando archivos temporales..."
cd ..
:: Borramos la carpeta contenedora completa
rd /s /q "InstallOffice2024"

echo "Listo. La ventana se cerrara en 5 segundos."
timeout /t 5 /nobreak > nul
exit