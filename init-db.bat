@echo off
REM ==========================================================
REM Einmalige Erstinitialisierung der portablen MariaDB-Datenbank.
REM Wird automatisch von start-db.bat aufgerufen, wenn mariadb\data
REM noch nicht existiert (z.B. direkt nach dem Entpacken auf einem
REM neuen Rechner). Legt die Systemdatenbanken an, setzt das
REM Root-Passwort, erstellt die Datenbank "qbcore" und importiert
REM das QBCore-Schema. Verwendet ausschliesslich relative Pfade
REM (%~dp0), damit das Skript unabhaengig vom Laufwerksbuchstaben
REM funktioniert.
REM ==========================================================
setlocal enabledelayedexpansion

set "ROOT=%~dp0"
set "MARIADB_BIN=%ROOT%mariadb\bin"
set "MARIADB_DATA=%ROOT%mariadb\data"
set "RESOURCES=%ROOT%server-data\resources\[qb]"

echo ============================================================
echo  Erststart erkannt - initialisiere portable Datenbank ...
echo  (Das passiert nur einmal und dauert ca. 30-60 Sekunden)
echo ============================================================

if not exist "%MARIADB_DATA%" mkdir "%MARIADB_DATA%"

"%MARIADB_BIN%\mariadb-install-db.exe" --datadir="%MARIADB_DATA%" --password=qbcore --port=3306
if not %errorlevel%==0 (
    echo [FEHLER] mariadb-install-db.exe ist fehlgeschlagen.
    endlocal
    exit /b 1
)

echo Starte MariaDB temporaer, um das QBCore-Schema zu importieren ...
start "MariaDB Init (temporaer)" /min "%MARIADB_BIN%\mysqld.exe" --datadir="%MARIADB_DATA%" --port=3306

set /a WAITED=0
:waitdb
timeout /t 1 /nobreak >nul
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore ping >nul 2>&1
if not %errorlevel%==0 (
    set /a WAITED+=1
    if !WAITED! GEQ 60 (
        echo [FEHLER] Datenbank ist nach 60 Sekunden nicht erreichbar.
        endlocal
        exit /b 1
    )
    goto waitdb
)

echo Lege Datenbank "qbcore" an ...
"%MARIADB_BIN%\mysql.exe" -u root -pqbcore -e "CREATE DATABASE IF NOT EXISTS qbcore CHARACTER SET utf8mb4;"
if not %errorlevel%==0 (
    echo [FEHLER] Datenbank "qbcore" konnte nicht angelegt werden.
    goto initfail
)

echo Importiere QBCore-Schema ...
"%MARIADB_BIN%\mysql.exe" -u root -pqbcore qbcore < "%RESOURCES%\qb-core\qbcore.sql"
if not %errorlevel%==0 (
    echo [FEHLER] Import von qbcore.sql fehlgeschlagen.
    goto initfail
)

"%MARIADB_BIN%\mysql.exe" -u root -pqbcore qbcore < "%RESOURCES%\qb-apartments\qb-apartments.sql"
if not %errorlevel%==0 (
    echo [FEHLER] Import von qb-apartments.sql fehlgeschlagen.
    goto initfail
)

"%MARIADB_BIN%\mysql.exe" -u root -pqbcore qbcore < "%RESOURCES%\qb-clothing\qb-clothing.sql"
if not %errorlevel%==0 (
    echo [FEHLER] Import von qb-clothing.sql fehlgeschlagen.
    goto initfail
)

echo Fahre temporaere Datenbankinstanz sauber herunter ...
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore shutdown

set /a WAITED=0
:waitshutdown
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore ping >nul 2>&1
if %errorlevel%==0 (
    timeout /t 1 /nobreak >nul
    set /a WAITED+=1
    if !WAITED! LSS 30 goto waitshutdown
)

echo Datenbank-Erstinitialisierung abgeschlossen.
endlocal
exit /b 0

:initfail
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore shutdown >nul 2>&1
endlocal
exit /b 1
