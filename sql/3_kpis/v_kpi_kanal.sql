CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_kanal` AS
SELECT
  bestellweg,
  SUM(umsatz)                                                AS umsatz,
  SUM(rohertrag)                                             AS rohertrag,
  SAFE_DIVIDE(SUM(rohertrag), SUM(umsatz))                   AS rohertragsmarge,
  COUNT(DISTINCT bestell_id)                                 AS bestellungen,
  SAFE_DIVIDE(SUM(umsatz), COUNT(DISTINCT bestell_id))       AS durchschn_bestellwert,
  SAFE_DIVIDE(SUM(umsatz), SUM(SUM(umsatz)) OVER ())         AS umsatzanteil
FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
GROUP BY bestellweg
