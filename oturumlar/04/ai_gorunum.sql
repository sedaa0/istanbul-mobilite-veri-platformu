-- Oturum 4 | AI'ın görünümü
-- AI asistanının yazdığı CREATE OR REPLACE VIEW trafik_api_ai ifadesi bu satırların altına yapıştırılır.
-- Dosya kaydedilir (Ctrl+S) ve test dosyası çalışır: .read oturumlar/04/b2_ai_testi.sql
CREATE OR REPLACE VIEW trafik_api_ai AS
SELECT
    r.DATE_TIME::TIMESTAMP AS DATE_TIME,
    r.GEOHASH,
    r.LATITUDE::DOUBLE AS LATITUDE,
    r.LONGITUDE::DOUBLE AS LONGITUDE,
    r.MINIMUM_SPEED::BIGINT AS MINIMUM_SPEED,
    r.MAXIMUM_SPEED::BIGINT AS MAXIMUM_SPEED,
    r.AVERAGE_SPEED::BIGINT AS AVERAGE_SPEED,
    r.NUMBER_OF_VEHICLES::BIGINT AS NUMBER_OF_VEHICLES,
    parse_filename(filename) AS _kaynak_dosya,
    strptime(left(parse_filename(filename), 16), '%Y-%m-%dT%H-%M') AS _cekim_zamani
FROM (
    SELECT unnest(result.records) AS r, filename
    FROM read_json('veri/api/trafik_1_subat/*.json', filename=true)
);

