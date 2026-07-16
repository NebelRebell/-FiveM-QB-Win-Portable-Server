# Anleitung – Nach dem Download

Diese Anleitung richtet sich an Team-Mitglieder ohne FiveM/QBCore-
Vorwissen. Sie beschreibt, was nach dem Herunterladen zwingend
angepasst werden muss und wie der Server danach startet.

## 1. Herunterladen

- Repository klonen **oder** auf GitHub oben rechts auf **Code >
  Download ZIP** klicken und den Ordner entpacken.
- Der Ordner funktioniert von jedem Laufwerksbuchstaben aus
  (USB-Stick, externe Platte, beliebiges Verzeichnis) – es ist keine
  Installation nötig.

## 2. Pflicht: Eigenen Lizenzschlüssel eintragen

Ohne diesen Schritt startet der Server **nicht**.

1. Gehe auf https://keymaster.fivem.net/ und logge dich mit deinem
   FiveM/Cfx.re-Account ein (kostenlos).
2. Klicke auf **"Create key"**, wähle **"Server"** als Typ und
   kopiere den erzeugten Key (beginnt mit `cfxk_...`).
3. Öffne `server-data\server.cfg` in einem Texteditor (z.B. Notepad)
   und suche die Zeile:

   ```
   sv_licenseKey CHANGE-ME
   ```

4. Ersetze `CHANGE-ME` durch deinen eigenen Key, z.B.:

   ```
   sv_licenseKey cfxk_DEINKEYHIERXXXXXXXXXXXXXXXXXXXX
   ```

5. Datei speichern.

**Wichtig:** Der Lizenzschlüssel ist persönlich – nicht an andere
weitergeben und nicht in ein öffentliches Repository committen.

## 3. Server starten

1. Doppelklick auf `start-server.bat`.
2. Beim allerersten Start fragt Windows eventuell nach, ob
   `mysqld.exe` und/oder `FXServer.exe` durch die Firewall dürfen –
   das **muss bestätigt werden** ("Zugriff zulassen"), sonst
   funktionieren Spielerverbindungen bzw. die Datenbank nicht.
3. Ebenfalls nur beim allerersten Start: Die Datenbank wird
   automatisch eingerichtet (dauert ca. 30–60 Sekunden zusätzlich,
   erkennbar an der Meldung "Erststart erkannt..."). Das passiert nur
   einmal pro Rechner.
4. Wenn in der Konsole `Started resource qb-apartments` (oder eine
   der letzten Ressourcen) erscheint, ohne dass rote Fehlermeldungen
   folgen, läuft der Server.

## 4. Verbinden

1. FiveM starten.
2. `F8` drücken, um die Konsole zu öffnen.
3. Eingeben: `connect 127.0.0.1:30120`

## 5. Server beenden

1. In der FXServer-Konsole `quit` eingeben (oder das Fenster
   schließen).
2. Danach `stop-db.bat` ausführen, damit die Datenbank sauber
   heruntergefahren wird. **Nicht** einfach das Datenbank-Fenster per
   Kreuz schließen oder den PC herunterfahren, ohne vorher
   `stop-db.bat` auszuführen – das kann die Datenbank beschädigen.

## 6. Optional: Dir selbst Admin-Rechte geben

1. Server einmal starten (siehe oben) und einmal mit dem Spiel
   verbinden.
2. In der Server-Konsole erscheint beim Verbinden eine Zeile mit
   deinen Identifiers, z.B. `license:xxxx fivem:123456 discord:...`.
   Den `fivem:`-Wert (nur die Zahl) kopieren.
3. In `server-data\server.cfg` im Abschnitt `SERVER ADMINS` die
   Platzhalter ersetzen:

   ```
   add_principal identifier.fivem:xxxxx qbcore.god
   ```

   `xxxxx` durch deine eigene fivem-ID ersetzen. Für weitere
   Admins/Moderatoren einfach zusätzliche Zeilen mit
   `qbcore.admin`/`qbcore.mod` hinzufügen.
4. Server neu starten, damit die Änderung greift.

## 7. Was NICHT geändert werden sollte

- `sv_hostname "Localhost Testserver"` – bleibt fest so, damit alle
  Team-Mitglieder denselben Servernamen sehen.
- Die Datenbank-Zugangsdaten (`root` / `qbcore`, Port 3306) – gelten
  nur lokal auf `127.0.0.1`, sind von außen nicht erreichbar und
  müssen nicht geändert werden.
- `mariadb\data\` – wird absichtlich nicht mitgeliefert/versioniert
  und entsteht automatisch beim ersten Start (siehe README.txt,
  Abschnitt "Datenbank-Erstinitialisierung").

## 8. Weitere optionale Einstellungen

Alles Folgende in `server-data\server.cfg` ist rein kosmetisch bzw.
für später und kann unverändert bleiben, ohne dass der Server
schlechter funktioniert:

- `sv_projectName` / `sv_projectDesc` – Name/Beschreibung in der
  Serverliste.
- `load_server_icon`, `banner_detail`, `banner_connecting` – Bild-URLs
  fürs Connect-Menü.
- `Homepage`, `Discord` – Community-Links.
- `sv_enforceGameBuild` – GTA5-Gamebuild, mit dem sich Spieler
  verbinden müssen (Standard: 3095). Nur ändern, wenn ihr wisst,
  dass eure Ressourcen/MLOs einen anderen Build benötigen.

Details zu allen Einstellungen: siehe `README.txt`, Abschnitt
"Server-Einstellungen".

## Problembehebung

| Problem | Lösung |
|---|---|
| Server startet gar nicht / bricht sofort ab | Prüfen, ob in `server.cfg` noch `CHANGE-ME` bei `sv_licenseKey` steht |
| "Can't connect to MySQL" | Prüfen, ob ein anderes Programm Port 3306 belegt, sonst `start-db.bat` manuell starten und Fehlermeldung lesen |
| oxmysql-Verbindungsfehler | `mysql_connection_string` in `server.cfg` prüfen (sollte unverändert bleiben) |
| Spiel findet den Server nicht | Firewall-Freigabe für `FXServer.exe` prüfen (Windows-Sicherheitscenter > Firewall) |

Weitere Details: `README.txt` im selben Ordner.
