@echo off
REM ==========================================================
REM Startet die portable MariaDB-Instanz.
REM Verwendet ausschliesslich relative Pfade (%~dp0), damit das
REM Skript unabhaengig vom Laufwerksbuchstaben funktioniert.
REM ==========================================================
setlocal

set "ROOT=%~dp0"
set "MARIADB_BIN=%~dp0mariadb\bin"
set "MARIADB_DATA=%~dp0mariadb\data"

if not exist "%MARIADB_BIN%\mysqld.exe" (
    echo [FEHLER] mysqld.exe wurde nicht gefunden unter "%MARIADB_BIN%".
    pause
    exit /b 1
)

if not exist "%MARIADB_DATA%\mysql" (
    call "%ROOT%init-db.bat"
    if not %errorlevel%==0 (
        echo [FEHLER] Datenbank-Erstinitialisierung fehlgeschlagen.
        pause
        exit /b 1
    )
)

echo Starte portable MariaDB ...
echo Datenverzeichnis: %MARIADB_DATA%
echo Port: 3306
echo.

"%MARIADB_BIN%\mysqld.exe" --datadir="%MARIADB_DATA%" --port=3306 --console

endlocal
