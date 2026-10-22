CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.Umsatz_p_Land` AS
SELECT r.Country AS land,
       COUNT(DISTINCT r.`Retailer code`) AS anzahl_retailer,
       ROUND(SUM(s.Quantity * s.`Unit sale price`), 2) AS umsatz
FROM `goexplore-wbs.goexplore_daten.daily_sales` s
JOIN `goexplore-wbs.goexplore_daten.retailers` r
  ON s.`Retailer code` = r.`Retailer code`
GROUP BY land
ORDER BY umsatz DESC;
