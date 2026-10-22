# SQL-Abfragen (Google BigQuery)

Jede Datei erstellt eine View im Dataset `goexplore-wbs.goexplore_daten` (`CREATE OR REPLACE VIEW`).

## Reihenfolge

| Schritt | Ordner | Baut auf |
|---|---|---|
| 1 | `1_erkundung/` | Rohtabellen (`daily_sales`, `retailers`) – unabhängig von den anderen Views |
| 2 | `2_basis/` | Rohtabellen `daily_sales`, `retailers`, `products`, `methods` |
| 3 | `3_kpis/` | `v_verkaeufe` |
| 4 | `4_expansion/` | `v_verkaeufe`, `laender_extern`, `vergleichspaare` – `v_expansion_zielmarkt` braucht zusätzlich `v_expansion_vergleich` |

## Eigenes Projekt verwenden

Vor dem Ausführen `goexplore-wbs.goexplore_daten` durch das eigene Projekt und Dataset ersetzen.
