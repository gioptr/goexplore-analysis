CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_kanal_monat` AS
SELECT
  monat,
  bestellweg,
  SUM(umsatz)                                                          AS umsatz,
  SUM(rohertrag)                                                       AS rohertrag,
  COUNT(DISTINCT bestell_id)                                           AS bestellungen,
  SAFE_DIVIDE(SUM(umsatz), SUM(SUM(umsatz)) OVER (PARTITION BY monat)) AS umsatzanteil_monat
FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
GROUP BY monat, bestellweg
