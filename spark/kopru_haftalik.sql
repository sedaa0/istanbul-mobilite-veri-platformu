-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla
-- 7 gün önceki satırı olmayan satırlar tabloya girmez.
CREATE OR REPLACE TABLE lake.gold.kopru_haftalik USING iceberg AS
SELECT 
    b.kopru, 
    b.tarih, 
    b.saat, 
    b.ort_arac, 
    g.ort_arac AS gecen_hafta, 
    round(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g 
    ON b.kopru = g.kopru 
    AND b.saat = g.saat 
    AND g.tarih = date_sub(b.tarih, 7);


-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprü
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması (abs), büyükten küçüğe.
SELECT 
    kopru, 
    round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;


-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap: Spark, join işlemi için BroadcastHashJoin stratejisini seçti; bunu fiziksel planın
-- en üstündeki Project adımının hemen altındaki "+- BroadcastHashJoin" satırında gördük.
-- Kaynak tablo (lake.gold.kopru_saatlik) sadece 1 dosya ve 208.8 KB boyutunda olup
-- Spark'ın varsayılan broadcast eşiğinin (10 MB) çok altındadır. Bu nedenle Spark,
-- veriyi ağ üzerinden karıştırmak (shuffle) yerine tabloyu doğrudan belleğe kopyalayarak
-- (broadcast) hızlı bir şekilde birleştirmiştir.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap: lake.gold.kopru_haftalik tablosu 1 dosya ve 261.5 KB boyutundan oluşuyor.
-- Bu tabloya partition eklemezdim. Uygulama 4'te gördüğümüz üzere böyle küçük bir
-- tabloya partition eklemek, tek dosya yerine yüzlerce çok küçük dosya oluşturur ve
-- her dosya için ayrı üst veri okuma maliyeti yaratarak sorgu sürelerini uzatır.
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap: Adım 2 sonucuna göre gece 03.00'te ortalama 13.1 araçlık farkla en çok oynama
-- Yavuz Sultan Selim Köprüsü'nde görülmektedir; dolayısıyla bakım ekibi geçen haftanın
-- gece trafiğine en az bu köprüde güvenebilir.

