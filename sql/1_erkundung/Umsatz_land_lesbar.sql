CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.Umsatz_land_lesbar` AS
SELECT r.Country AS land,
       COUNT(DISTINCT r.`Retailer code`) AS anzahl_retailer,
       FORMAT('%.2f Mio. €', SUM(s.Quantity * s.`Unit sale price`) / 1e6) AS umsatz
FROM `goexplore-wbs.goexplore_daten.daily_sales` s
JOIN `goexplore-wbs.goexplore_daten.retailers` r
  ON s.`Retailer code` = r.`Retailer code`
GROUP BY land
ORDER BY SUM(s.Quantity * s.`Unit sale price`) DESC;
