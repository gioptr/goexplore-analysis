CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_expansion_vergleich` AS
WITH umsatz_2017 AS (
  SELECT
    land,
    SUM(umsatz)                    AS umsatz,
    SUM(rohertrag)                 AS rohertrag,
    COUNT(DISTINCT haendler_code)  AS filialen
  FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
  WHERE jahr = 2017
  GROUP BY land
),
wachstum_h1 AS (   -- fairer Vergleich: Q1–Q2 2018 vs. Q1–Q2 2017
  SELECT
    land,
    SAFE_DIVIDE(SUM(IF(jahr = 2018, umsatz, 0)) - SUM(IF(jahr = 2017, umsatz, 0)),
                SUM(IF(jahr = 2017, umsatz, 0)))  AS umsatz_wachstum_h1_2018
  FROM `goexplore-wbs.goexplore_daten.v_verkaeufe`
  WHERE jahr IN (2017, 2018) AND quartal <= 2
  GROUP BY land
)
SELECT
  p.zielland,
  z.land_de                                              AS zielland_de,
  z.land_iso                                             AS zielland_iso,
  p.vergleichsland,
  v.land_de                                              AS vergleichsland_de,
  CONCAT('wie ', v.land_de)                              AS szenario,        -- Beschriftung im Diagramm
  p.kriterium,
  -- Strukturdaten
  z.einwohner_mio                                        AS einwohner_ziel_mio,
  z.bip_mrd_eur                                          AS bip_ziel_mrd_eur,
  SAFE_DIVIDE(z.bip_mrd_eur * 1000, z.einwohner_mio)     AS bip_pro_kopf_ziel_eur,
  v.einwohner_mio                                        AS einwohner_vergleich_mio,
  v.bip_mrd_eur                                          AS bip_vergleich_mrd_eur,
  SAFE_DIVIDE(v.bip_mrd_eur * 1000, v.einwohner_mio)     AS bip_pro_kopf_vergleich_eur,
  -- GoExplore im Vergleichsland
  u.umsatz                                               AS umsatz_vergleich_2017,
  u.filialen                                             AS filialen_vergleich,
  SAFE_DIVIDE(u.umsatz, u.filialen)                      AS umsatz_pro_filiale,
  SAFE_DIVIDE(u.rohertrag, u.umsatz)                     AS rohertragsmarge_vergleich,
  w.umsatz_wachstum_h1_2018                              AS wachstum_vergleich_h1_2018,
  SAFE_DIVIDE(u.umsatz, v.bip_mrd_eur)                   AS umsatz_pro_mrd_bip,
  -- Schätzung für das Zielland
  SAFE_DIVIDE(u.umsatz, v.bip_mrd_eur) * z.bip_mrd_eur   AS schaetzung_umsatz,
  SAFE_DIVIDE(SAFE_DIVIDE(u.umsatz, v.bip_mrd_eur) * z.bip_mrd_eur,
              SAFE_DIVIDE(u.umsatz, u.filialen))         AS haendler_bedarf
FROM `goexplore-wbs.goexplore_daten.vergleichspaare`  AS p
JOIN `goexplore-wbs.goexplore_daten.laender_extern`   AS z ON z.land = p.zielland
JOIN `goexplore-wbs.goexplore_daten.laender_extern`   AS v ON v.land = p.vergleichsland
LEFT JOIN umsatz_2017 AS u ON u.land = p.vergleichsland
LEFT JOIN wachstum_h1 AS w ON w.land = p.vergleichsland
