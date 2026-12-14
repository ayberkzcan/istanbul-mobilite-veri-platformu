-- Uygulama 4 | Alarm tablosu
-- Çalıştırmak için komut terminalinde: bash oturumlar/07/akis.sh akis/u7_4_alarm.sql
--
-- Bu sorguyu bir AI asistanı yazdı (hazırlanmış örnek). Asistana verilen istek:
--   "Bir istasyonda 5 dakikada 700 ve üstü geçiş olursa o pencereyi lake.gold.durak_alarm
--    tablosuna yaz. Aynı geçiş iki kez sayılmasın."
-- Sorguyu olduğu gibi çalıştırın ve sonucu okuyun.
INSERT INTO lake.gold.durak_alarm
SELECT window(zaman, '5 minutes').start AS pencere,
       durak,
       count(*) AS gecis
FROM (SELECT DISTINCT olay_id, durak, zaman
      FROM gecisler WATERMARK zaman DELAY OF INTERVAL 5 MINUTES)
GROUP BY window(zaman, '5 minutes'), durak
HAVING count(*) >= 700;

--lake.gold.durak_alarm: 9 satır; bu çalıştırmada eklenen 7 satır.
--pencere           durak     gecis
--2024-01-16 08:00  YENIKAPI    828
--2024-01-16 08:05  YENIKAPI    865
--2024-01-16 08:10  YENIKAPI    898
--2024-01-16 08:15  SISLI       711
--2024-01-16 08:15  YENIKAPI    935
--2024-01-16 08:20  SISLI       736
--2024-01-16 08:20  YENIKAPI    971
--2024-01-16 08:25  SISLI       763
--2024-01-16 08:25  YENIKAPI  1.008