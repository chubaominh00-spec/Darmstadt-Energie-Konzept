/* ============================================================================
   Projekt:      Sektorenkopplungskonzept für Darmstadt (Stündliches Modell 2023)
   Skript:       01_create_raw_tables.sql
   Autor:        Bao Minh Chu
   Zweck:        Anlage der Staging-/Rohdaten-Tabellen (TEXT-Format für sicheren
                 CSV-Import vor der Datenbereinigung) für PVGIS- und SMARD-Daten.
   ============================================================================ */

-- Bestehende Rohdaten-Tabellen bei Bedarf zurücksetzen
DROP TABLE IF EXISTS pvgis_raw, smard_load_raw, smard_gen_raw, smard_price_raw CASCADE;

-- 1. PVGIS-Rohdaten: Stündliche PV-Erzeugung und Wetterparameter für Darmstadt
CREATE TABLE pvgis_raw (
    time_utc TEXT, 
	p_watt TEXT, 
	g_i TEXT, 
	h_sun TEXT, 
	t2m TEXT,
	ws10m TEXT, 
	int_flag TEXT
);

-- 2. SMARD-Rohdaten Netzlast: Stündlicher Stromverbrauch inkl. fortlaufender Zeilen-ID
CREATE TABLE smard_load_raw (
    row_id SERIAL, 
	datum_von TEXT, 
	datum_bis TEXT, 
	netzlast TEXT, 
	netzlast_ps TEXT, 
	pumpspeicher TEXT, 
	residuallast TEXT
);

-- 3. SMARD-Rohdaten Erzeugung: Realisierte Stromerzeugung nach Energieträgern, Fokus Biomasse 
CREATE TABLE smard_gen_raw (
    row_id SERIAL,
	datum_von TEXT, 
	datum_bis TEXT, 
	biomasse TEXT, 
	wasserkraft TEXT, 
	wind_onshore TEXT, 
    	photovoltaik TEXT, 
	sonstige_ee TEXT, 
	kernenergie TEXT, 
	braunkohle TEXT, 
	steinkohle TEXT, 
    	erdgas TEXT, 
	pumpspeicher TEXT, 
	sonstige_konv TEXT
);

-- 4. SMARD-Rohdaten (Marktdaten): Großhandelspreise EPEX SPOT DE/LU und Nachbarländer 
CREATE TABLE smard_price_raw (
	row_id SERIAL,
	datum_von TEXT, 
	datum_bis TEXT, 
	price_de_lu TEXT, 
	price_anrainer TEXT, 
	belgien TEXT, 
    	dk1 TEXT, 
	dk2 TEXT, 
	frankreich TEXT, 
	niederlande TEXT,
	norwegen2 TEXT, 
	oesterreich TEXT, 
    polen TEXT, 
	schweden4 TEXT, 
	schweiz TEXT, 
	tschechien TEXT,
	de_at_lu TEXT, 
	italien_nord TEXT, 
	slowenien TEXT, 
	ungarn TEXT
);