CREATE OR REPLACE VIEW `goexplore-wbs.goexplore_daten.Zeitraum_der_Daten` AS
# Welchen Zeitraum decken die Daten ab ?

SELECT MIN(Date) AS von, MAX(Date) AS bis,
       COUNT(*) AS verkaeufe,
       COUNT(DISTINCT `Retailer code`) AS retailer,
       COUNT(DISTINCT `Product number`) AS produkte
FROM `goexplore-wbs.goexplore_daten.daily_sales`;
