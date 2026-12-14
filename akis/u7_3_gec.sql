-- Uygulama 3 | Geç gelen ve iki kez gelen geçişler
-- Çalıştırmak için komut terminalinde: bash oturumlar/07/akis.sh akis/u7_3_gec.sql
--
-- TAKSIM-2 turnikesinin bağlantısı 08.06-08.09 arasında koptu; bu geçişler Kafka'ya 08.24'te geldi.
-- SISLI-3 turnikesi aynı dakikalardaki geçişleri ağ hatası yüzünden iki kez gönderdi.
-- ① Aynı olay_id bir kez sayılsın: SELECT'ten sonra tek kelime.
-- ② Bekleme süresi, dakika: önce 5, sonra 15 yazıp iki kez çalıştırın.
-- ③ Son çalıştırma: ①'e yazdığınız kelimeyi silin, bekleme 15 dakika kalsın.
SELECT window(zaman, '5 minutes').start AS pencere,
       durak,
       count(*) AS gecis
FROM (SELECT olay_id, durak, zaman
      FROM gecisler WATERMARK zaman DELAY OF INTERVAL 15 MINUTES)
WHERE durak IN ('TAKSIM', 'SISLI')
GROUP BY window(zaman, '5 minutes'), durak;


--Sonuç (append modu): 8 satır
--pencere           durak   gecis
--2024-01-16 08:00  SISLI     636
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  SISLI     661
--2024-01-16 08:05  TAKSIM     64
--2024-01-16 08:10  SISLI     686
--2024-01-16 08:10  TAKSIM     93
--2024-01-16 08:15  SISLI     711
--2024-01-16 08:15  TAKSIM     92

--Sonuç (append modu): 4 satır
--pencere           durak   gecis
--2024-01-16 08:00  SISLI     636
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  SISLI     661
--2024-01-16 08:05  TAKSIM     91

--Sonuç (append modu): 8 satır
--pencere           durak   gecis
--2024-01-16 08:00  SISLI     636
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  SISLI     707
--2024-01-16 08:05  TAKSIM     64
--2024-01-16 08:10  SISLI     686
--2024-01-16 08:10  TAKSIM     93
--2024-01-16 08:15  SISLI     711
--2024-01-16 08:15  TAKSIM     92

--Sonuç (append modu): 4 satır
--pencere           durak   gecis
--2024-01-16 08:00  SISLI     636
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  SISLI     707
--2024-01-16 08:05  TAKSIM     91
