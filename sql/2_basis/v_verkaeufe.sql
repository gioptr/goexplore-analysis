CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.v_verkaeufe` AS
WITH basis AS (
  SELECT
    -- Datum steht im Format TT/MM/JJJJ (z. B. 12/01/2015 = 12. Januar).
    -- Falls die Spalte schon als DATE importiert wurde, greift die 2. Zeile.
    COALESCE(
      SAFE.PARSE_DATE('%d/%m/%Y', CAST(s.`Date` AS STRING)),
      SAFE_CAST(CAST(s.`Date` AS STRING) AS DATE)
    )                                        AS bestelldatum,

    s.`Retailer code`                        AS haendler_code,
    r.`Retailer name`                        AS haendler_name,
    r.`Type`                                 AS haendler_typ,
    -- Fachgeschäft vs. allgemein (Typen im Datensatz: Golf Shop, Eyewear Store,
    -- Outdoors Shop, Sports Store, Department Store, Warehouse Store,
    -- Direct Marketing, Equipment Rental Store)
    CASE
      WHEN r.`Type` IN ('Golf Shop', 'Eyewear Store') THEN 'Fachgeschäft'
      ELSE 'Allgemein'
    END                                      AS haendler_gruppe,
    r.`Country`                              AS land,

    s.`Order method code`                    AS bestellweg_code,
    m.`Order method type`                    AS bestellweg,

    s.`Product number`                       AS produkt_nr,
    p.`Product line`                         AS produktlinie,
    p.`Product type`                         AS produkttyp,
    p.`Product`                              AS produkt,

    s.`Quantity`                             AS menge,
    s.`Unit sale price`                      AS verkaufspreis,
    p.`Unit cost`                            AS stueckkosten

  FROM `goexplore-wbs.goexplore_daten.daily_sales`    AS s
  LEFT JOIN `goexplore-wbs.goexplore_daten.products`  AS p ON s.`Product number`    = p.`Product number`
  LEFT JOIN `goexplore-wbs.goexplore_daten.retailers` AS r ON s.`Retailer code`     = r.`Retailer code`
  LEFT JOIN `goexplore-wbs.goexplore_daten.methods`   AS m ON s.`Order method code` = m.`Order method code`
)
SELECT
  *,
  EXTRACT(YEAR    FROM bestelldatum)         AS jahr,
  EXTRACT(QUARTER FROM bestelldatum)         AS quartal,
  DATE_TRUNC(bestelldatum, MONTH)            AS monat,

  -- KPIs auf Zeilenebene
  menge * verkaufspreis                      AS umsatz,
  menge * (verkaufspreis - stueckkosten)     AS rohertrag,

  -- Eigene Bestell-ID (Nadines Logik): Händler + Tag + Bestellweg
  CONCAT(
    CAST(haendler_code AS STRING), '-',
    FORMAT_DATE('%Y%m%d', bestelldatum), '-',
    CAST(bestellweg_code AS STRING)
  )                                          AS bestell_id
FROM basis
