CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_expansion_zielmarkt` AS
WITH werte AS (
  SELECT
    *,
    PERCENTILE_CONT(schaetzung_umsatz, 0.5) OVER (PARTITION BY zielland) AS median_umsatz,
    PERCENTILE_CONT(haendler_bedarf,   0.5) OVER (PARTITION BY zielland) AS median_haendler
  FROM `goexplore-wbs.goexplore_daten.v_expansion_vergleich`
)
SELECT
  zielland,
  zielland_de,
  zielland_iso,
  ANY_VALUE(einwohner_ziel_mio)                                         AS einwohner_mio,
  ANY_VALUE(bip_ziel_mrd_eur)                                           AS bip_mrd_eur,
  ANY_VALUE(bip_pro_kopf_ziel_eur)                                      AS bip_pro_kopf_eur,
  COUNT(*)                                                              AS anzahl_vergleichslaender,
  MIN(schaetzung_umsatz)                                                AS schaetzung_niedrigste,
  ARRAY_AGG(vergleichsland_de ORDER BY schaetzung_umsatz ASC  LIMIT 1)[OFFSET(0)] AS land_niedrigste,
  ANY_VALUE(median_umsatz)                                              AS schaetzung_median,
  MAX(schaetzung_umsatz)                                                AS schaetzung_hoechste,
  ARRAY_AGG(vergleichsland_de ORDER BY schaetzung_umsatz DESC LIMIT 1)[OFFSET(0)] AS land_hoechste,
  ANY_VALUE(median_haendler)                                            AS haendler_bedarf_median
FROM werte
GROUP BY zielland, zielland_de, zielland_iso
