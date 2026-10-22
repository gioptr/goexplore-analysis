CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_quartal` AS
WITH q AS (
  SELECT
    jahr,
    quartal,
    SUM(umsatz)     AS umsatz,
    SUM(rohertrag)  AS rohertrag
  FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
  GROUP BY jahr, quartal
)
SELECT
  jahr,
  quartal,
  CONCAT(CAST(jahr AS STRING), '-Q', CAST(quartal AS STRING))         AS jahr_quartal,
  umsatz,
  rohertrag,
  SAFE_DIVIDE(rohertrag, umsatz)                                      AS rohertragsmarge,
  SAFE_DIVIDE(umsatz - LAG(umsatz) OVER (PARTITION BY quartal ORDER BY jahr),
              LAG(umsatz) OVER (PARTITION BY quartal ORDER BY jahr))  AS umsatz_wachstum_vj
FROM q
