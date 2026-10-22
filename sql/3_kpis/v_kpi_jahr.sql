CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_jahr` AS
WITH j AS (
  SELECT
    jahr,
    COUNT(DISTINCT monat)       AS monate_mit_daten,
    SUM(umsatz)                 AS umsatz,
    SUM(rohertrag)              AS rohertrag,
    COUNT(DISTINCT bestell_id)  AS bestellungen
  FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
  GROUP BY jahr
)
SELECT
  jahr,
  monate_mit_daten,
  umsatz,
  rohertrag,
  SAFE_DIVIDE(rohertrag, umsatz) AS rohertragsmarge,
  bestellungen,
  SAFE_DIVIDE(umsatz - LAG(umsatz) OVER (ORDER BY jahr),
              LAG(umsatz) OVER (ORDER BY jahr))           AS umsatz_wachstum_vj,
  SAFE_DIVIDE(rohertrag - LAG(rohertrag) OVER (ORDER BY jahr),
              LAG(rohertrag) OVER (ORDER BY jahr))        AS rohertrag_wachstum_vj
FROM j
