CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.Umsatz_lesbar` AS
SELECT FORMAT_DATE('%Y-%m', Date) AS monat,
       FORMAT('%.2f Mio. €', SUM(Quantity * `Unit sale price`) / 1e6) AS umsatz
FROM `goexplore-wbs.goexplore_daten.daily_sales`
GROUP BY monat
ORDER BY monat;
