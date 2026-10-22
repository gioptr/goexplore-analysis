CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_kpi_haendlertyp` AS
SELECT
  haendler_gruppe,
  haendler_typ,
  COUNT(DISTINCT haendler_code)                                          AS filialen,
  COUNT(DISTINCT bestell_id)                                             AS bestellungen,
  SUM(umsatz)                                                            AS umsatz,
  SUM(rohertrag)                                                         AS rohertrag,
  SUM(menge)                                                             AS menge,   -- NEU
  SAFE_DIVIDE(SUM(umsatz), COUNT(DISTINCT bestell_id))                   AS durchschn_bestellwert,
  SAFE_DIVIDE(SUM(umsatz), SUM(menge))                                   AS durchschn_stueckpreis,
  SAFE_DIVIDE(COUNT(DISTINCT bestell_id), COUNT(DISTINCT haendler_code)) AS bestellungen_pro_filiale,
  SAFE_DIVIDE(SUM(rohertrag), SUM(umsatz))                               AS rohertragsmarge
FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
GROUP BY haendler_gruppe, haendler_typ
