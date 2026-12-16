-- Deneme dosyası | İleri görevlerin sorgularını buraya yapıştırıp çalıştırın:
-- bash oturumlar/07/akis.sh akis/deneme.sql
--SELECT window(zaman, '10 minutes', '5 minutes').start AS baslangic,
--       window(zaman, '10 minutes', '5 minutes').end AS bitis,
  --
  --     durak,
  --     count(*) AS gecis
--FROM gecisler
--WHERE durak = 'TAKSIM'
--GROUP BY window(zaman, '10 minutes', '5 minutes'), durak;


SELECT turnike,
       olay_id,
       count(*) AS tekrar_sayisi
FROM (SELECT olay_id, turnike, zaman
      FROM gecisler WATERMARK zaman DELAY OF INTERVAL 15 MINUTES)
GROUP BY window(zaman, '5 minutes'), turnike, olay_id
HAVING count(*) = 2;