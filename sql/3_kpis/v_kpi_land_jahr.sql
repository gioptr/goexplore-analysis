CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_land_jahr` AS
WITH l AS (
  SELECT
    land,
    jahr,
    SUM(umsatz)     AS umsatz,
    SUM(rohertrag)  AS rohertrag
  FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
  GROUP BY land, jahr
)
SELECT
  land,
  jahr,
  umsatz,
  rohertrag,
  SAFE_DIVIDE(rohertrag, umsatz)                                     AS rohertragsmarge,
  SAFE_DIVIDE(umsatz, SUM(umsatz) OVER (PARTITION BY jahr))          AS umsatzanteil_jahr,
  SAFE_DIVIDE(umsatz - LAG(umsatz) OVER (PARTITION BY land ORDER BY jahr),
              LAG(umsatz) OVER (PARTITION BY land ORDER BY jahr))    AS umsatz_wachstum_vj
FROM l
