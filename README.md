# Our-Cookbook

Ein gemeinsames, digitales Kochbuch im warmen Earthy-Design. Rezepte sammeln, den Haushaltsvorrat pflegen und passende Gerichte finden.

## Aktueller Stand

- Responsive Oberfläche in Creme, Sand, Olivgrün und Terrakotta
- Rezeptübersicht mit Suche und Kategorien
- Rezepte hinzufügen und ansehen
- Favoriten
- Vorrats- und Einkaufsliste
- Rezeptvorschläge anhand vorhandener Zutaten
- Lokaler Vorschaumodus (Daten werden im Browser gespeichert)

**Wichtig:** Das Frontend ist als funktionsfähige Vorschau angelegt. Daten liegen vorerst lokal im jeweiligen Browser. Damit ihr beide dieselben Daten auf unterschiedlichen Geräten seht, muss die Supabase-Verbindung noch eingerichtet und in der App aktiviert werden.

## Gemeinsame Datenbank einrichten

1. Ein Supabase-Projekt anlegen: https://supabase.com/
2. Im Supabase SQL Editor den Inhalt von `supabase/schema.sql` ausführen.
3. Projekt-URL und den öffentlichen anon/publishable Key aus den Supabase-Projekteinstellungen kopieren.
4. Diese Werte in `config.js` in `supabaseUrl` und `supabaseAnonKey` eintragen.
5. Die Authentifizierung (E-Mail/Passwort) im Supabase-Projekt aktivieren.

Den `service_role`-Key niemals in eine Browser-Datei eintragen oder veröffentlichen.

## Lokal starten

Die Dateien über einen lokalen Webserver öffnen (nicht per Doppelklick auf `index.html`). Zum Beispiel mit der VS-Code-Erweiterung Live Server.

## Nächste Ausbaustufe

- Supabase Auth mit zwei persönlichen Konten
- Einen Haushalt anlegen und den zweiten Nutzer per Einladungscode hinzufügen
- Rezepte, Vorrat, Favoriten und Einkaufsliste in Echtzeit synchronisieren
- Rezeptbilder hochladen
- Mengen und Portionen flexibel anpassen
