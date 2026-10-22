CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.Umsatz_p_Monat` AS
SELECT FORMAT_DATE('%Y-%m', Date) AS monat,
       ROUND(SUM(Quantity * `Unit sale price`), 2) AS umsatz
FROM `goexplore-wbs.goexplore_daten.daily_sales`
GROUP BY monat
ORDER BY monat;
