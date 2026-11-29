# Sektorenkopplung für Darmstadt – Datenmodell (PostgreSQL & Power BI)

## Hintergrund & Motivation
Dieses Projekt entstand ursprünglich als 800–900 Wörter umfassendes Essay zum Thema Sektorenkopplung im Modul *Wirtschaftsenglisch* (B.Sc. Energiewirtschaft, Hochschule Darmstadt). Um das theoretische Konzept anhand realer Markt- und Erzeugungsdaten zu überprüfen, habe ich mir eigenständig **PostgreSQL** und **Power BI** angeeignet und die Arbeit zu einem stündlichen Datenmodell erweitert.

## Datenpipeline & Methodik
* **Datenbasis (2023, stündliche Auflösung):** PV Erzeugungsdaten für Darmstadt und Großhandelspreise im Marktgebiet DE/LU (**SMARD.de** / EPEX SPOT), verknüpft mit einem modellierten Ladeprofil für 1.000 Pendler E-Fahrzeuge.
* **Datenaufbereitung (PostgreSQL):** Datenbereinigung, Synchronisierung der stündlichen Zeitstempel sowie Berechnung technischer und wirtschaftlicher Kennzahlen (Autarkiegrad, saisonaler Biogas Ausgleichsbedarf, PV Marktwert und Negativpreis Risiken).
* **Visualisierung (Power BI):** Interaktive Dashboards zur Auswertung von Erzeugung, Ladebedarf, PV Kannibalisierung und IT-gestützten Optimierungsmaßnahmen (V1G Laden, automatisierte Abregelung).

## Zentrale Visualisierungen
![PV Kannibalisierung 2023](<Bilder Darmstadt Energie Konzept/PV Kannibalisierung.png>)
![PV Erzeugung und EV-Nachfrage 2023](<Bilder Darmstadt Energie Konzept/Summe der PV, EV Nachfrage und Autarkiesgrad.png>)

## Projektstruktur
* `*.sql` – PostgreSQL Skripte (Tabellenerstellung, Datenbereinigung, Zeitstempel Abgleich, KPI Modellierung)
* `*.pbix` – Power BI Berichtsdatei
* `Darmstadt Energy Coupling.pdf` – Vollständiger Projektbericht
* `Bilder Darmstadt Energie Konzept/` – Screenshots der Power BI Dashboards
