# GoExplore – Händler- und Marktanalyse

> 👥 **Teamprojekt** ([Georgij Vinnichenko](https://github.com/georgijvinnichenko97), [Tim Maximilian Ernst](https://github.com/Tim-M-Ernst) und Giovanni Petraroli) aus der Weiterbildung *Data Analytics & AI* an der WBS Coding School.
> **Mein Beitrag:** Analyse & Präsentation im Team.
> Original-Repository: [georgijvinnichenko97/goexplore-analysis](https://github.com/georgijvinnichenko97/goexplore-analysis)

![SQL](https://img.shields.io/badge/SQL-BigQuery-4285F4?logo=googlebigquery&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-Pivot%20%26%20Dashboard-217346?logo=microsoftexcel&logoColor=white)
![Looker Studio](https://img.shields.io/badge/Looker%20Studio-Dashboard-4285F4?logo=looker&logoColor=white)

Gruppenprojekt aus einer Data-Analytics-Weiterbildung. Wir haben die Verkaufsdaten des (fiktiven) Outdoor-Ausrüsters **GoExplore** analysiert, um zwei Fragen zu beantworten:

1. **Welche Händler und Händlertypen sind für GoExplore am wertvollsten?**
2. **Lohnt sich die Expansion in neue Märkte – Norwegen, Polen, Tschechien oder Portugal?**

👉 **[Interaktives Dashboard in Looker Studio ansehen](https://lookerstudio.google.com/reporting/fd84a5fc-30a2-4649-a597-ac7e6d70d325)**

---

## Inhalt

- [Fragestellung](#fragestellung)
- [Daten](#daten)
- [Vorgehen](#vorgehen)
- [SQL-Abfragen](#sql-abfragen)
- [Dashboard](#dashboard)
- [Kernergebnisse](#kernergebnisse)
- [Projektstruktur](#projektstruktur)
- [Reproduzieren](#reproduzieren)
- [Tools](#tools)
- [Team](#team)

---

## Fragestellung

Die Analyse ist um drei KPIs aufgebaut:

| KPI | Frage |
|---|---|
| **KPI 1 – Umsatz pro Händler und Geschäftstyp** | Welche Händler sind wirtschaftlich besonders attraktiv? |
| **KPI 2 – Verkaufsvolumen pro Händler und Geschäftstyp** | Welche Händler erzeugen besonders viel Absatz? |
| **KPI 3 – Umsatzentwicklung nach Land** | Welche bestehenden Märkte eignen sich als Vergleich für die Expansion? |

Darauf aufbauend haben wir das **Marktpotenzial** von vier möglichen Zielländern geschätzt.

---

## Daten

Die Rohdaten bestehen aus vier Tabellen (`data/GoExplore_Rohdaten.xlsx`, zusätzlich als CSV in `data/csv/`):

| Tabelle | Zeilen | Inhalt |
|---|---:|---|
| `daily_sales` | 149.257 | Einzelne Verkäufe: Händler, Produkt, Bestellweg, Datum, Menge, Listenpreis, Verkaufspreis |
| `retailers` | 562 | Händler mit Name, Typ (z. B. Golf Shop, Department Store) und Land |
| `products` | 274 | Produkte mit Produktlinie, Produkttyp, Marke, Farbe, Einkaufs- und Verkaufspreis |
| `methods` | 12 | Bestellwege (Web, Telefon, E-Mail, Fax, Außendienst …) |

Für die Expansionsanalyse haben wir zwei eigene Tabellen ergänzt (ebenfalls in `data/csv/`):

| Tabelle | Zeilen | Inhalt |
|---|---:|---|
| `laender_extern` | 16 | Einwohnerzahl und BIP 2018 der Ziel- und Vergleichsländer (Quelle: Weltbank, gerundet) |
| `vergleichspaare` | 14 | Welches Vergleichsland zu welchem Zielland gehört – und warum (ähnliches BIP, ähnliche Einwohnerzahl, Nachbarland) |

- **Zeitraum:** 12.01.2015 – 20.07.2018 (2018 ist also ein **unvollständiges Jahr**)
- **Abdeckung:** 289 aktive Händler in 21 Ländern, 244 verkaufte Produkte in 5 Produktlinien

---

## Vorgehen

1. **Daten zusammenführen**
   Die vier Tabellen wurden in **Google BigQuery** per SQL-`JOIN` über `Retailer code`, `Product number` und `Order method code` zu einer großen Tabelle (`all_in`) verbunden. In BigQuery übernimmt das die View [`v_verkaeufe`](sql/2_basis/v_verkaeufe.sql).

2. **Berechnete Spalten**
   | Spalte | Formel |
   |---|---|
   | `Umsatz` | `Quantity × Unit sale price` |
   | `Einzelmarge` | `Unit sale price − Unit cost` |
   | `Marge` (Rohertrag) | `Quantity × Einzelmarge` |
   | `Allgem vs Spezial` | Golf Shops und Eyewear Stores = Fachgeschäft, alle anderen = allgemeiner Händler |

3. **Analyse in Excel** (`data/GoExplore_Bigtable.xlsx`)
   - Pivot-Tabellen nach Händlertyp und nach Land
   - **Fairer Zeitvergleich:** Weil 2018 nur bis zum 20.07. reicht, vergleichen wir ganze Jahre nur für 2015–2017. 2018 wird mit dem **gleichen Zeitraum** 2017 verglichen (Jan bis Stichtag). Quartalsauswertungen enthalten nur vollständige Quartale.
   - Excel-Dashboard mit Top-10-Händlern nach Umsatz und Absatz

4. **KPI-Views in BigQuery**
   Auf Basis von `v_verkaeufe` gibt es für jede Auswertung eine eigene View – nach Jahr, Quartal, Land, Händlertyp, Händlergruppe und Bestellweg (siehe [SQL-Abfragen](#sql-abfragen)).

5. **Dashboard in Looker Studio** mit drei Seiten: Management-, Länder- und Händler-Übersicht

6. **Marktpotenzial schätzen**
   Für jedes Zielland haben wir drei bis vier Vergleichsländer gewählt, in denen GoExplore schon aktiv ist – mit **ähnlichem BIP**, mit **ähnlicher Einwohnerzahl** oder als **Nachbarland**. Für jedes Vergleichsland haben wir berechnet, wie viel Umsatz GoExplore 2017 **pro Milliarde € BIP** gemacht hat, und das mit dem BIP 2018 auf das Zielland hochgerechnet. Aus diesen Schätzungen zeigen wir die niedrigste, den Median und die höchste. Über den Umsatz pro Händler im Vergleichsland schätzen wir außerdem, wie viele Händler im Zielland nötig wären.

---

## SQL-Abfragen

Alle Abfragen liegen als BigQuery-Views in [`sql/`](sql/). Die Ordner sind nummeriert, in der Reihenfolge, in der die Views aufeinander aufbauen.

| Ordner | View | Inhalt |
|---|---|---|
| `1_erkundung` | [`Zeitraum_der_Daten`](sql/1_erkundung/Zeitraum_der_Daten.sql) | Zeitraum, Anzahl Verkäufe, Händler und Produkte |
| | [`Umsatz_p_Monat`](sql/1_erkundung/Umsatz_p_Monat.sql) · [`Umsatz_lesbar`](sql/1_erkundung/Umsatz_lesbar.sql) | Umsatz pro Monat (als Zahl / lesbar in Mio. €) |
| | [`Umsatz_p_Land`](sql/1_erkundung/Umsatz_p_Land.sql) · [`Umsatz_land_lesbar`](sql/1_erkundung/Umsatz_land_lesbar.sql) | Umsatz und Anzahl Händler pro Land |
| `2_basis` | [`v_verkaeufe`](sql/2_basis/v_verkaeufe.sql) | Verbindet alle vier Tabellen; berechnet Umsatz, Rohertrag, Händlergruppe, Jahr/Quartal/Monat und eine Bestell-ID |
| `3_kpis` | [`v_kpi_jahr`](sql/3_kpis/v_kpi_jahr.sql) | Umsatz, Rohertrag, Marge und Wachstum pro Jahr |
| | [`v_kpi_quartal`](sql/3_kpis/v_kpi_quartal.sql) | Umsatz und Marge pro Quartal, Wachstum zum Vorjahresquartal |
| | [`v_kpi_land_jahr`](sql/3_kpis/v_kpi_land_jahr.sql) | Umsatz, Marge, Umsatzanteil und Wachstum pro Land und Jahr |
| | [`v_kpi_haendlertyp`](sql/3_kpis/v_kpi_haendlertyp.sql) | Filialen, Bestellungen, Umsatz, Menge, Ø Bestellwert, Ø Stückpreis und Marge pro Händlertyp |
| | [`v_kpi_haendlergruppe`](sql/3_kpis/v_kpi_haendlergruppe.sql) | Dieselben Kennzahlen für Fachgeschäft vs. allgemeiner Händler |
| | [`v_kpi_kanal`](sql/3_kpis/v_kpi_kanal.sql) | Umsatz, Marge, Ø Bestellwert und Umsatzanteil pro Bestellweg |
| | [`v_kpi_kanal_monat`](sql/3_kpis/v_kpi_kanal_monat.sql) | Umsatzanteil der Bestellwege pro Monat |
| `4_expansion` | [`v_expansion_vergleich`](sql/4_expansion/v_expansion_vergleich.sql) | Eine Zeile pro Zielland × Vergleichsland mit Umsatzschätzung und Händlerbedarf |
| | [`v_expansion_zielmarkt`](sql/4_expansion/v_expansion_zielmarkt.sql) | Niedrigste, Median- und höchste Schätzung pro Zielland |

---

## Dashboard

**[Live-Dashboard in Looker Studio](https://lookerstudio.google.com/reporting/fd84a5fc-30a2-4649-a597-ac7e6d70d325)** · [PDF-Version](dashboard/GoExplore_Dashboard.pdf)

### 1. Management-Übersicht
Umsatz, Rohertrag und Wachstum 2015–2018, mit Jahresfilter, Weltkarte und Ländertabelle.

<img src="images/dashboard_management.png" alt="Management-Übersicht" width="700">

### 2. Länder-Übersicht
Marktpotenzial für Norwegen, Polen, Tschechien und Portugal.

<img src="images/dashboard_laender.png" alt="Länder-Übersicht" width="700">

### 3. Händler-Übersicht
Fachgeschäfte vs. allgemeine Händler: Bestellwert, Stückpreis, Bestellungen pro Filiale und Marge.

<img src="images/dashboard_haendler.png" alt="Händler-Übersicht" width="700">

---

## Kernergebnisse

### Gesamtentwicklung
- **Gesamtumsatz:** 1,25 Mrd. € (Jan 2015 – Jul 2018), **Rohertrag:** 527,7 Mio. €, **Rohertragsmarge:** ca. 42 %
- Der Umsatz stieg von **242,3 Mio. € (2015)** auf **401,4 Mio. € (2017)** – das sind ca. **29 % Wachstum pro Jahr**.
- Im gleichen Zeitraum (Jan – 20. Jul) liegt **2018 rund 30 % über 2017**.

### Händler (KPI 1 & 2)
| Händlertyp | Gruppe | Filialen | Umsatz | Ø Bestellwert | Ø Stückpreis | Marge |
|---|---|---:|---:|---:|---:|---:|
| Department Store | Allgemein | 38 | 433,7 Mio. € | 81.379 € | 54 € | 42 % |
| Outdoors Shop | Allgemein | 91 | 324,2 Mio. € | 51.615 € | 52 € | 41 % |
| Golf Shop | Fachgeschäft | 33 | 221,3 Mio. € | 82.968 € | 129 € | 47 % |
| Sports Store | Allgemein | 78 | 148,8 Mio. € | 27.893 € | 71 € | 42 % |
| Warehouse Store | Allgemein | 13 | 69,0 Mio. € | 109.683 € | 78 € | 31 % |
| Eyewear Store | Fachgeschäft | 24 | 53,6 Mio. € | 24.805 € | 69 € | 46 % |
| Direct Marketing | Allgemein | 12 | 0,8 Mio. € | 2.624 € | 10 € | 54 % |

- **Department Stores** bringen den meisten Umsatz (ca. 35 %) und die meisten Bestellungen pro Filiale.
- **Fachgeschäfte** (Golf, Eyewear) verkaufen teurere Produkte und haben eine höhere Marge (46–47 %) als die meisten allgemeinen Händler.
- **Warehouse Stores** haben die größten Bestellungen, aber die niedrigste Marge (31 %).
- **Top-Händler nach Umsatz:** Grand choix (67,1 Mio. €), Chen Yu Enterprise Co. (56,6 Mio. €), VIP Department Stores (43,7 Mio. €)

### Märkte (KPI 3)
- **Größter Markt:** USA mit 153,7 Mio. € Umsatz (2015–2017), danach Großbritannien (86,4 Mio. €) und Deutschland (83,8 Mio. €)
- **Stärkstes Wachstum 2015–2017 (pro Jahr):** Schweden (+109 %), Belgien (+98 %), Mexiko (+94 %)
- **Stärkstes Wachstum 2018 vs. 2017 (gleicher Zeitraum):** Australien (+58 %), China (+58 %)

### Marktpotenzial der Zielländer
| Zielland | Niedrigste Schätzung | Beste Schätzung (Median) | Höchste Schätzung | Benötigte Händler |
|---|---:|---:|---:|---:|
| Norwegen | 2,29 Mio. € | **7,98 Mio. €** | 18,23 Mio. € | 11 |
| Polen | 4,80 Mio. € | **7,30 Mio. €** | 7,51 Mio. € | 4 |
| Tschechien | 2,04 Mio. € | **5,59 Mio. €** | 10,38 Mio. € | 6 |
| Portugal | 3,01 Mio. € | **3,10 Mio. €** | 10,09 Mio. € | 3 |

- **Norwegen** hat die höchste Median-Schätzung, aber auch die größte Spannweite und braucht die meisten Händler.
- **Polen** liefert einen fast genauso hohen Umsatz mit nur 4 Händlern – und die Schätzungen liegen dort am engsten beieinander.

---

## Projektstruktur

```
goexplore-analysis/
├── README.md
├── data/
│   ├── GoExplore_Rohdaten.xlsx     # 4 Rohtabellen (retailers, products, daily_sales, methods)
│   ├── GoExplore_Bigtable.xlsx     # zusammengeführte Tabelle (all_in), Pivots, Excel-Dashboard
│   └── csv/                        # alle 6 BigQuery-Tabellen als CSV
├── sql/
│   ├── 1_erkundung/                # erste Übersichten (Zeitraum, Umsatz pro Monat/Land)
│   ├── 2_basis/                    # v_verkaeufe – verbindet alle Tabellen
│   ├── 3_kpis/                     # KPI-Views
│   └── 4_expansion/                # Marktpotenzial der Zielländer
├── dashboard/
│   └── GoExplore_Dashboard.pdf     # PDF-Export des Looker-Studio-Dashboards
└── images/                         # Screenshots für diese README
```

---

## Reproduzieren

1. In BigQuery ein Dataset anlegen und die sechs CSV-Dateien aus `data/csv/` als Tabellen hochladen (Tabellenname = Dateiname).
2. In den `.sql`-Dateien `goexplore-wbs.goexplore_daten` durch das eigene Projekt und Dataset ersetzen.
3. Die Views in der Reihenfolge der Ordner ausführen: `2_basis` → `3_kpis` → `4_expansion`. Die Views in `1_erkundung` sind unabhängig.

---

## Tools

- **Google BigQuery** – Daten zusammenführen und KPIs berechnen mit SQL
- **Microsoft Excel** – Pivot-Tabellen, Formeln, Diagramme
- **Looker Studio** – interaktives Dashboard

---

## Team

- **Georgij**
- **Tim**
- **Giovanni**
