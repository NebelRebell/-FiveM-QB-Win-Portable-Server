@echo off
REM ==========================================================
REM Faehrt die portable MariaDB-Instanz sauber herunter.
REM Verwendet ausschliesslich relative Pfade (%~dp0).
REM ==========================================================
setlocal

set "MARIADB_BIN=%~dp0mariadb\bin"

if not exist "%MARIADB_BIN%\mysqladmin.exe" (
    echo [FEHLER] mysqladmin.exe wurde nicht gefunden unter "%MARIADB_BIN%".
    pause
    exit /b 1
)

echo Fahre MariaDB sauber herunter ...
"%MARIADB_BIN%\mysqladmin.exe" -u root -pqbcore shutdown

if %errorlevel%==0 (
    echo MariaDB wurde erfolgreich heruntergefahren.
) else (
    echo [WARNUNG] Herunterfahren meldete einen Fehler ^(evtl. lief die DB nicht^).
)

endlocal
