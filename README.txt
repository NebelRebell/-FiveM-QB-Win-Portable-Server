====================================================================
 Portabler FiveM QBCore Testserver
====================================================================

Dieser Ordner enthaelt einen vollstaendig portablen FiveM QBCore
Testserver. Er verwendet ausschliesslich relative Pfade (%~dp0 in
allen Batch-Dateien) und funktioniert daher unabhaengig vom
Laufwerksbuchstaben der Wechselfestplatte. Es werden keine
Registry-Eintraege, keine Windows-Dienste und keine Installationen
ausserhalb dieses Ordners vorgenommen.

--------------------------------------------------------------------
Fuer Team-Mitglieder: Erststart in 2 Schritten
--------------------------------------------------------------------
1. Repository klonen oder als ZIP herunterladen und entpacken.
2. In server-data\server.cfg die Zeile

       sv_licenseKey CHANGE-ME

   durch den EIGENEN kostenlosen Schluessel von
   https://keymaster.fivem.net/ ersetzen. Ohne gueltigen Key
   startet der Server nicht.

Danach einfach start-server.bat doppelklicken (siehe
"Startreihenfolge" unten). Beim allerersten Start wird die
Datenbank automatisch initialisiert (dauert ca. 30-60 Sekunden,
siehe Abschnitt "Datenbank-Erstinitialisierung") - das ist normal
und passiert nur einmal pro Rechner.

--------------------------------------------------------------------
Server-Einstellungen (server-data\server.cfg)
--------------------------------------------------------------------
Alles hier ist optional und kann jederzeit angepasst werden, ausser
sv_licenseKey (Pflicht, siehe oben):

- sv_projectName / sv_projectDesc: Name/Beschreibung fuer die
  Serverliste, leer lassen ist erlaubt.
- Admin-Rechte (Abschnitt "SERVER ADMINS"): add_principal
  identifier.fivem:xxxxx qbcore.god / ...yyyyyy qbcore.admin -
  die Platzhalter xxxxx/yyyyyy durch die eigene FiveM-Identifier
  ersetzen. Diese findet man in der Server-Konsole beim ersten
  Verbinden (Zeile mit license:/fivem:/discord: usw.). Die
  Rechte-Hierarchie ist God > Admin > Mod (siehe Kommentare in
  server.cfg).
- sv_enforceGameBuild: legt fest, mit welchem GTA5-Gamebuild sich
  Spieler verbinden muessen (Standard: 3095). Nur aendern, wenn ihr
  wisst, dass eure Ressourcen/MLOs einen anderen Build brauchen.
- load_server_icon / banner_detail / banner_connecting / Homepage /
  Discord usw.: reine Anzeige-Infos fuers Connect-Menue, ohne
  Funktion fuer den Serverbetrieb selbst.
- bl:framework / bl:inventory / bl:context / bl:target / bl:textui
  usw.: Bridge-Convars fuer spaeter nachinstallierte Community-
  Ressourcen (z.B. ox_lib-Textui). Ohne die passende Ressource
  haben sie keine Wirkung und koennen ignoriert werden.

--------------------------------------------------------------------
Ordnerstruktur
--------------------------------------------------------------------
server\                 FXServer Windows-Artifacts (Build 25770,
                         empfohlener "recommended" Build)
server-data\             Serverdaten: server.cfg, Ressourcen
server-data\resources\   cfx-server-data Basisressourcen +
                          resources\[qb]\  QBCore-Ressourcen
mariadb\                 Portable MariaDB 12.3.2 (Windows x64 ZIP)
mariadb\data\             Datenverzeichnis der Datenbank - wird NICHT
                          mitversioniert, sondern beim allerersten
                          Start automatisch neu angelegt (siehe unten)
init-db.bat               Einmalige Datenbank-Erstinitialisierung
                          (wird automatisch von start-db.bat
                          aufgerufen, kein manueller Aufruf noetig)
start-server.bat         Startet Datenbank (falls noetig) + FXServer
start-db.bat              Startet nur die Datenbank
stop-db.bat               Faehrt die Datenbank sauber herunter

--------------------------------------------------------------------
Datenbank-Erstinitialisierung
--------------------------------------------------------------------
mariadb\data\ ist bewusst NICHT Teil des Repositories, da es reiner
Laufzeitzustand ist (Binaerdateien, hostabhaengige Schluessel).
Stattdessen erkennt start-db.bat beim Start automatisch, ob
mariadb\data\ fehlt, und ruft in dem Fall init-db.bat auf:

  - legt die MariaDB-Systemdatenbanken an
  - setzt das Root-Passwort ("qbcore")
  - legt die Datenbank "qbcore" an
  - importiert das QBCore-Schema (qbcore.sql, qb-apartments.sql,
    qb-clothing.sql)

Das passiert nur beim allerersten Start auf einem Rechner und dauert
ca. 30-60 Sekunden. Bei jedem weiteren Start wird die bereits
vorhandene mariadb\data\ direkt verwendet.

--------------------------------------------------------------------
Startreihenfolge
--------------------------------------------------------------------
1. Normalfall: start-server.bat doppelklicken.
   - Prueft, ob MariaDB laeuft, initialisiert die Datenbank beim
     allerersten Mal automatisch (s.o.) und startet sie andernfalls
     in einem eigenen Fenster (ueber start-db.bat).
   - Wartet, bis Port 3306 erreichbar ist (max. 60 Sekunden).
   - Startet anschliessend server\FXServer.exe mit +exec server.cfg
     aus server-data\ heraus.

2. Manuell (optional):
   a) start-db.bat ausfuehren und warten, bis
      "ready for connections" in der Konsole erscheint.
   b) start-server.bat ausfuehren (erkennt die laufende DB und
      ueberspringt den Datenbankstart).

3. Zum Beenden:
   - FXServer-Konsole mit "quit" oder Fenster schliessen.
   - Anschliessend stop-db.bat ausfuehren, um MariaDB sauber
     herunterzufahren (verhindert Datenkorruption).

--------------------------------------------------------------------
Zugangsdaten der Datenbank
--------------------------------------------------------------------
Host:      127.0.0.1
Port:      3306
Datenbank: qbcore
Benutzer:  root
Passwort:  qbcore

Verbindungsstring (oxmysql, in server.cfg hinterlegt):
  mysql://root:qbcore@127.0.0.1:3306/qbcore?charset=utf8mb4

--------------------------------------------------------------------
Wichtige Hinweise
--------------------------------------------------------------------
- Serverdname: sv_hostname ist fest auf "Localhost Testserver"
  gesetzt (server-data\server.cfg) und sollte nicht geaendert werden.
- Lizenzschluessel: server.cfg enthaelt standardmaessig den
  Platzhalter "CHANGE-ME". Jedes Teammitglied traegt dort seinen
  EIGENEN kostenlosen Key von https://keymaster.fivem.net/ ein.
  Aus diesem Grund liegt in server.cfg absichtlich KEIN echter
  Lizenzschluessel - der ist personengebunden und darf nicht
  geteilt werden.
- Beim allerersten Start von server\FXServer.exe UND/ODER
  mariadb\bin\mysqld.exe fragt die Windows-Firewall, ob der
  Netzwerkzugriff erlaubt werden soll. Diese Abfrage MUSS bestaetigt
  werden (Zugriff zulassen), sonst funktionieren Spielerverbindungen
  bzw. die Datenbankverbindung nicht.
- Der Server ist bewusst NICHT oeffentlich gelistet (sv_master1 "" in
  server.cfg) und ist ausschliesslich fuer lokalen Testbetrieb
  (sv_maxclients 8) gedacht.
- In-Game-Verbindung im lokalen Test: connect 127.0.0.1:30120
- Enthaltene QBCore-Ressourcen (server-data\resources\[qb]\):
  qb-core, qb-multicharacter, qb-spawn, qb-apartments, qb-clothing,
  qb-weathersync, qb-smallresources, oxmysql (Release-Build).
  Zusaetzlich qb-interior und PolyZone, da qb-apartments diese als
  fxmanifest-Abhaengigkeiten zwingend benoetigt (ohne sie startet
  qb-apartments nicht) - im Teststart verifiziert.
- Wird der Ordner auf eine andere Wechselfestplatte / einen anderen
  Rechner mit anderem Laufwerksbuchstaben kopiert oder ueber Git
  geklont, funktionieren alle Batch-Dateien ohne Anpassung, da sie
  ihren eigenen Speicherort ueber %~dp0 zur Laufzeit ermitteln.

--------------------------------------------------------------------
Fehlersuche
--------------------------------------------------------------------
- "Can't connect to MySQL": pruefen, ob start-db.bat laeuft bzw. ob
  Port 3306 von einem anderen Prozess belegt ist.
- oxmysql meldet Verbindungsfehler: mysql_connection_string in
  server-data\server.cfg pruefen (Benutzer/Passwort/Datenbankname).
- Server startet gar nicht / bricht sofort ab: pruefen, ob in
  server-data\server.cfg noch der Platzhalter "CHANGE-ME" bei
  sv_licenseKey steht - dort muss ein eigener Key eingetragen sein.
- qb-core startet nicht: Konsolenausgabe von FXServer.exe pruefen,
  insbesondere ob oxmysql VOR qb-core geladen wurde (ensure-
  Reihenfolge in server.cfg).
