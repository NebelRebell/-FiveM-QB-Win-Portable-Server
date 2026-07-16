@echo off
REM ==========================================================
REM Startet den portablen FiveM QBCore Testserver.
REM Prueft, ob die Datenbank laeuft, startet sie andernfalls,
REM wartet auf Port 3306 und startet dann FXServer.exe.
REM Verwendet ausschliesslich relative Pfade (%~dp0).
REM ==========================================================
setlocal enabledelayedexpansion

set "ROOT=%~dp0"
set "MARIADB_BIN=%ROOT%mariadb\bin"
set "SERVER_EXE=%ROOT%server\FXServer.exe"
set "SERVER_DATA=%ROOT%server-data"

if not exist "%SERVER_EXE%" (
    echo [FEHLER] FXServer.exe wurde nicht gefunden unter "%SERVER_EXE%".
    pause
    exit /b 1
)

if not exist "%SERVER_DATA%\server.cfg" (
    echo [FEHLER] server.cfg wurde nicht gefunden unter "%SERVER_DATA%".
    pause
    exit /b 1
)

echo Pruefe, ob MariaDB bereits laeuft ...
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore ping >nul 2>&1

if %errorlevel%==0 (
    echo MariaDB laeuft bereits.
) else (
    echo MariaDB laeuft nicht - starte Datenbank in eigenem Fenster ...
    start "MariaDB (QBCore Testserver)" cmd /c ""%ROOT%start-db.bat""

    echo Warte auf Datenbank ^(Port 3306^) ...
    set /a WAITED=0
    :waitdb
    timeout /t 1 /nobreak >nul
    "%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore ping >nul 2>&1
    if not %errorlevel%==0 (
        set /a WAITED+=1
        if !WAITED! GEQ 60 (
            echo [FEHLER] Datenbank ist nach 60 Sekunden nicht erreichbar.
            pause
            exit /b 1
        )
        goto waitdb
    )
    echo MariaDB ist bereit.
)

echo.
echo Starte FXServer ...
echo.

cd /d "%SERVER_DATA%"
"%SERVER_EXE%" +exec server.cfg

endlocal
