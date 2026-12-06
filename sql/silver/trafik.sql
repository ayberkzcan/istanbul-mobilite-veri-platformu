-- Adım 1: API yanıtlarının tipli görünümü
CREATE OR REPLACE VIEW trafik_api AS
SELECT r.DATE_TIME::TIMESTAMP AS DATE_TIME,
       r.GEOHASH,
       r.LATITUDE::DOUBLE AS LATITUDE,
       r.LONGITUDE::DOUBLE AS LONGITUDE,
       r.MINIMUM_SPEED::BIGINT AS MINIMUM_SPEED,
       r.MAXIMUM_SPEED::BIGINT AS MAXIMUM_SPEED,
       r.AVERAGE_SPEED::BIGINT AS AVERAGE_SPEED,
       r.NUMBER_OF_VEHICLES::BIGINT AS NUMBER_OF_VEHICLES,
       parse_filename(filename) AS _kaynak_dosya,
       strptime(left(parse_filename(filename), 16), '%Y-%m-%dT%H-%M') AS _cekim_zamani
FROM (SELECT unnest(result.records) AS r, filename
      FROM read_json('veri/api/trafik_*_subat/*.json', filename = true));

-- Adım 2: Silver trafik tablosu
CREATE TABLE IF NOT EXISTS lake.silver.trafik (
    DATE_TIME TIMESTAMP,
    GEOHASH VARCHAR,
    LATITUDE DOUBLE,
    LONGITUDE DOUBLE,
    MINIMUM_SPEED BIGINT,
    MAXIMUM_SPEED BIGINT,
    AVERAGE_SPEED BIGINT,
    NUMBER_OF_VEHICLES BIGINT,
    _kaynak_dosya VARCHAR,
    _cekim_zamani TIMESTAMP)
PARTITIONED BY (month(DATE_TIME));

-- Adım 3: Ocak'ın backfill'i
MERGE INTO lake.silver.trafik AS h
USING (
    SELECT * EXCLUDE (_yukleme_zamani),
           _yukleme_zamani::TIMESTAMP AS _cekim_zamani
    FROM lake.bronze.trafik
    WHERE _kaynak_dosya = 'trafik_2024_01.csv.gz'
    QUALIFY row_number() OVER (PARTITION BY DATE_TIME, GEOHASH ORDER BY _yukleme_zamani DESC) = 1
) AS k
ON h.DATE_TIME = k.DATE_TIME AND h.GEOHASH = k.GEOHASH
WHEN MATCHED AND k._cekim_zamani > h._cekim_zamani THEN UPDATE BY NAME
WHEN NOT MATCHED THEN INSERT BY NAME;

-- Adım 4: API kayıtlarının yüklenmesi
MERGE INTO lake.silver.trafik AS h
USING (
    SELECT *
    FROM trafik_api
    QUALIFY row_number() OVER (PARTITION BY DATE_TIME, GEOHASH ORDER BY _cekim_zamani DESC) = 1
) AS k
ON h.DATE_TIME = k.DATE_TIME AND h.GEOHASH = k.GEOHASH
WHEN MATCHED AND k._cekim_zamani > h._cekim_zamani THEN UPDATE BY NAME
WHEN NOT MATCHED THEN INSERT BY NAME;

-- Adım 5: Kontrol sorguları
SELECT CASE WHEN DATE_TIME < DATE '2024-02-01' THEN 'Ocak' ELSE day(DATE_TIME) || ' Şubat' END AS donem,
       count(*) AS satir,
       sum(NUMBER_OF_VEHICLES) AS arac
FROM lake.silver.trafik
GROUP BY ALL
ORDER BY min(DATE_TIME);

SELECT count(*) AS snapshot_sayisi
FROM iceberg_snapshots('lake.silver.trafik');