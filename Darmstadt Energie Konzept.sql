/* ============================================================================
   Projekt:      Sektorenkopplungskonzept für Darmstadt (Stündliches Modell 2023)
   Skript:       02_data_cleaning_and_kpi_analysis.sql
   Autor:        Bao Minh Chu
   Datenquellen: SMARD.de (Netzlast, Erzeugung, EPEX-SPOT-Preise DE/LU 2023),
                 PVGIS 5.3 (5-MWp-PV-Erzeugung Darmstadt)
   Zweck:        Datenbereinigung, Zeitstempel-Synchronisation (UTC / Europe/Berlin),
                 Aufbau der Master-Tabelle (8.760 Stunden) sowie KPI-Auswertung.
   ============================================================================ */

-- 1, Bereinigung deutscher Zahlenformate (Tausenderpunkt, Dezimalkomma, '-' als NULL) in den drei SMARD Tabellen
-- 1a, Prüfung und Typumwandlung der Erzeugungsdaten (SMARD)
SELECT 
	datum_von,
	datum_bis,
	NULLIF(REPLACE(REPLACE(biomasse,'.',''),',','.'),'-') :: NUMERIC AS biomasse ,
	NULLIF(REPLACE(REPLACE(wasserkraft,'.',''),',','.'),'-') :: NUMERIC AS wasserkraft,
	NULLIF(REPLACE(REPLACE(wind_onshore,'.',''),',','.'),'-') :: NUMERIC AS wind_onshore,
	NULLIF(REPLACE(REPLACE(photovoltaik,'.',''),',','.'),'-') :: NUMERIC AS photovoltaik,
	NULLIF(REPLACE(REPLACE(sonstige_ee,'.',''),',','.'),'-') :: NUMERIC AS sonstige_ee,
	NULLIF(REPLACE(REPLACE(kernenergie,'.',''),',','.'),'-') :: NUMERIC AS kernenergie,
	NULLIF(REPLACE(REPLACE(braunkohle,'.',''),',','.'),'-') :: NUMERIC AS braunkohle,
	NULLIF(REPLACE(REPLACE(steinkohle,'.',''),',','.'),'-') :: NUMERIC AS steinkohle,
	NULLIF(REPLACE(REPLACE(erdgas,'.',''),',','.'),'-') :: NUMERIC AS erdgas,
	NULLIF(REPLACE(REPLACE(pumpspeicher,'.',''),',','.'),'-') :: NUMERIC AS pumpspeicher,
	NULLIF(REPLACE(REPLACE(sonstige_konv,'.',''),',','.'),'-') :: NUMERIC AS sontige_konv
FROM smard_gen_raw AS sg
;

-- 1b, Prüfung und Typumwandlung der Netzlastdaten 
SELECT 
	datum_von,
	datum_bis,
	NULLIF(REPLACE(REPLACE(netzlast,'.',''),',','.'),'-') :: NUMERIC AS netzlast ,
	NULLIF(REPLACE(REPLACE(netzlast_ps,'.',''),',','.'),'-') :: NUMERIC AS netzlast_ps,
	NULLIF(REPLACE(REPLACE(pumpspeicher,'.',''),',','.'),'-') :: NUMERIC AS pumpspeicher,
	NULLIF(REPLACE(REPLACE(residuallast,'.',''),',','.'),'-') :: NUMERIC AS residuallast
FROM smard_load_raw AS sl
;

-- 1c, Prüfung und Typumwandlung der Großhandelspreise
SELECT 
	datum_von,
	datum_bis,
	NULLIF(REPLACE(REPLACE(price_de_lu,'.',''),',','.'),'-') :: NUMERIC AS price_de_lu ,
	NULLIF(REPLACE(REPLACE(price_anrainer,'.',''),',','.'),'-') :: NUMERIC AS price_anrainer,
	NULLIF(REPLACE(REPLACE(belgien,'.',''),',','.'),'-') :: NUMERIC AS belgien,
	NULLIF(REPLACE(REPLACE(dk1,'.',''),',','.'),'-') :: NUMERIC AS dk1,
	NULLIF(REPLACE(REPLACE(dk2,'.',''),',','.'),'-') :: NUMERIC AS dk2,
	NULLIF(REPLACE(REPLACE(frankreich,'.',''),',','.'),'-') :: NUMERIC AS frankreich,
	NULLIF(REPLACE(REPLACE(niederlande,'.',''),',','.'),'-') :: NUMERIC AS niederlande,
	NULLIF(REPLACE(REPLACE(norwegen2,'.',''),',','.'),'-') :: NUMERIC AS norwegen,
	NULLIF(REPLACE(REPLACE(polen,'.',''),',','.'),'-') :: NUMERIC AS polen,
	NULLIF(REPLACE(REPLACE(schweden4,'.',''),',','.'),'-') :: NUMERIC AS schweden,
	NULLIF(REPLACE(REPLACE(oesterreich,'.',''),',','.'),'-') :: NUMERIC AS oesterreich,
	NULLIF(REPLACE(REPLACE(schweiz,'.',''),',','.'),'-') :: NUMERIC AS schweiz,
	NULLIF(REPLACE(REPLACE(tschechien,'.',''),',','.'),'-') :: NUMERIC AS tschechien,
	NULLIF(REPLACE(REPLACE(de_at_lu,'.',''),',','.'),'-') :: NUMERIC AS de_at_lu,
	NULLIF(REPLACE(REPLACE(italien_nord,'.',''),',','.'),'-') :: NUMERIC AS italien_nord,
	NULLIF(REPLACE(REPLACE(slowenien,'.',''),',','.'),'-') :: NUMERIC AS slowenien,
	NULLIF(REPLACE(REPLACE(ungarn,'.',''),',','.'),'-') :: NUMERIC AS ungarn
FROM smard_price_raw AS sp
;



-- 2, Aufbereitung der PVGIS-Zeitreihe (Umrechnung von W in MWh und Zeitstempel Bereinigung auf volle Stunden)
SELECT 
	time_utc,
	DATE_TRUNC('hour', TO_TIMESTAMP(time_utc || '+00', 'YYYYMMDD:HH24MITZH')) AT TIME ZONE 'Europe/Berlin' AS time,
	p_watt,
	ROUND(p_watt :: NUMERIC/1000000.0,5)  AS p
FROM pvgis_raw
;




-- 3, Aufbau einer lückenlosen UTC-Zeitachse über row_id (Vermeidung von Duplikaten bei der Zeitumstellung MEZ/MESZ)
SELECT 
	(TIMESTAMPTZ '2022-12-31 23:00:00 +00' + (row_id-1)* INTERVAL '1 hour')  AS "new time"
FROM smard_gen_raw
;




-- 4: Aufbau der Master-Tabelle 

DROP TABLE IF EXISTS darmstadt_master_2023;

CREATE TABLE darmstadt_master_2023 AS
-- CTE 1: Zusammenführung der drei SMARD Tabellen über row_id, Generierung von UTC-/Berlin-Zeitstempeln und Zahlenbereinigung

WITH smard_clean AS (
    SELECT 
        l.row_id,
        (TIMESTAMPTZ '2022-12-31 23:00:00+00' + (l.row_id - 1) * INTERVAL '1 hour') AS ts_utc,
        (TIMESTAMPTZ '2022-12-31 23:00:00+00' + (l.row_id - 1) * INTERVAL '1 hour') AT TIME ZONE 'Europe/Berlin' AS ts_berlin,
        l.datum_von,
        NULLIF(REPLACE(REPLACE(l.netzlast, '.', ''), ',', '.'), '-')::NUMERIC AS netzlast_amprion_mwh,
        NULLIF(REPLACE(REPLACE(g.biomasse, '.', ''), ',', '.'), '-')::NUMERIC AS biomasse_amprion_mwh,
        NULLIF(REPLACE(REPLACE(p.price_de_lu, '.', ''), ',', '.'), '-')::NUMERIC AS spot_price_eur_mwh
    FROM smard_load_raw AS l
    JOIN smard_gen_raw AS g ON l.row_id = g.row_id
    JOIN smard_price_raw AS p ON l.row_id = p.row_id
),
-- CTE 2: Rundung der PVGIS-Zeitstempel auf volle UTC-Stunden und Umrechnung von Watt in MWh
pvgis_clean AS (
    SELECT 
        DATE_TRUNC('hour', TO_TIMESTAMP(time_utc || '+00', 'YYYYMMDD:HH24MITZH')) AS ts_utc,
        ROUND(p_watt::NUMERIC / 1000000.0, 5) AS pv_darmstadt_mwh
    FROM pvgis_raw
)
-- Letzte Zusammenführung: LEFT JOIN sichert alle 8.760 Stunden; Modellierung von 1.000 Pendler-EVs (15 kWh/Werktag, Mo-Fr 08:00-16:00 -> 1,875 MWh/h)
SELECT 
    s.row_id,
    s.ts_berlin,
    EXTRACT(MONTH FROM s.ts_berlin)::INT AS month_num,
    EXTRACT(HOUR FROM s.ts_berlin)::INT AS hour_num,
    EXTRACT(ISODOW FROM s.ts_berlin)::INT AS day_of_week,
    COALESCE(pv.pv_darmstadt_mwh, 0) AS pv_mwh,
    CASE 
        WHEN EXTRACT(ISODOW FROM s.ts_berlin) BETWEEN 1 AND 5 
         AND EXTRACT(HOUR FROM s.ts_berlin) >= 8 
         AND EXTRACT(HOUR FROM s.ts_berlin) < 16 
        THEN 1.875 
        ELSE 0.0 
    END AS ev_demand_mwh,
    s.netzlast_amprion_mwh,
    s.biomasse_amprion_mwh,
    s.spot_price_eur_mwh
FROM smard_clean s
LEFT JOIN pvgis_clean pv ON s.ts_utc = pv.ts_utc
ORDER BY s.row_id;

-- Stichprobenkontrolle der erstellten Master Tabelle
SELECT * FROM darmstadt_master_2023;



-- SCHRITT 5: KPI AUSWERTUNG & WIRTSCHAFTLICHKEITSANALYSE


-- Analyse 1: Jahresbilanz der urbanen PV- und E-Mobilitäts-Kopplung durch Berechnung Autarkiegrad & Eigenverbrauchsquote
SELECT 
    ROUND(SUM(pv_mwh), 2) AS tong_pv_mwh,
    ROUND(SUM(ev_demand_mwh), 2) AS sum_ev_demand_mwh,

    -- Stündliche Direktdeckung des EV-Ladebedarfs durch PV (Minimum zwischen Erzeugung und Bedarf)
    ROUND(SUM(LEAST(pv_mwh, ev_demand_mwh)), 2) AS pv_direkt_ev_mwh,

    -- PV-Überschuss (Netzeinspeisung) und verbleibendes Defizit durch Biogas
    ROUND(SUM(GREATEST(0, pv_mwh - ev_demand_mwh)), 2) AS pv_ueberschuss_mwh,
    ROUND(SUM(GREATEST(0, ev_demand_mwh - pv_mwh)), 2) AS defizit_mwh,

    -- Berechnung des Autarkiegrads (%)
    ROUND((SUM(LEAST(pv_mwh, ev_demand_mwh)) / NULLIF(SUM(ev_demand_mwh), 0)) * 100, 2) AS autarkiegrad_pct,

    -- Berechnung der Eigenverbrauchsquote (%)
    ROUND((SUM(LEAST(pv_mwh, ev_demand_mwh)) / NULLIF(SUM(pv_mwh), 0)) * 100, 2) AS eigenverbrauchsquote_pct
FROM darmstadt_master_2023;


-- Analyse 2: Saisonale Verteilung (Monatsübersicht) – Direktdeckung vs. flexibler Biogas Reservebedarf
SELECT 
    month_num,
    ROUND(SUM(pv_mwh), 2) AS pv_mwh,
    ROUND(SUM(ev_demand_mwh), 2) AS ev_demand_mwh,
    ROUND(SUM(LEAST(pv_mwh, ev_demand_mwh)), 2) AS direct_pv_ev_mwh,
    ROUND(SUM(GREATEST(0, ev_demand_mwh - pv_mwh)), 2) AS biogas_deficit_mwh,
    ROUND((SUM(LEAST(pv_mwh, ev_demand_mwh)) / NULLIF(SUM(ev_demand_mwh), 0)) * 100, 2) AS autarkie_pct
FROM darmstadt_master_2023
GROUP BY month_num
ORDER BY month_num;


-- Analyse 3: Wirtschaftliche Bewertung auf Basis der EPEX SPOT Großhandelspreise (2023)
SELECT 
    -- Vermiedene Strombeschaffungskosten durch direktes PV-Laden (konservative Großhandelsbewertung)
    ROUND(SUM(LEAST(pv_mwh, ev_demand_mwh) * spot_price_eur_mwh), 2) AS vermiedene_strombeschaffungskosten_eur,

    -- Netto-Vermarktungserlöse aus der Netzeinspeisung von PV-Überschüssen zum Spotmarktpreis
    ROUND(SUM(GREATEST(0, pv_mwh - ev_demand_mwh) * spot_price_eur_mwh), 2) AS erloese_pv_ueberschuss_eur,

    -- Theoretische Beschaffungskosten für die Deckung des gesamten EV-Defizits am Spotmarkt
    ROUND(SUM(GREATEST(0, ev_demand_mwh - pv_mwh) * spot_price_eur_mwh), 2) AS kosten_deckung_ev_defizit_eur
FROM darmstadt_master_2023;


-- Abschließende Plausibilitätsprüfung (Vollständigkeit der 8.760 Stunden und Jahressummen)
SELECT COUNT(*), SUM(pv_mwh) AS sum_pv_mwh, SUM(ev_demand_mwh) AS sum_ev_demand_mwh FROM darmstadt_master_2023;