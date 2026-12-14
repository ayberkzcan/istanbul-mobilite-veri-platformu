-- Uygulama 2 | Taksim'in 5 dakikalık pencereleri
-- Çalıştırmak için komut terminalinde: bash oturumlar/07/akis.sh akis/u7_2_pencere.sql
--
-- gecisler görünümünde her satır bir turnike geçişi. İki zaman kolonu var:
--   zaman         geçişin turnikede olduğu an (olay zamanı)
--   gelis_zamani  olayın Kafka'ya geldiği an
-- ① İki boşluğa da aynı kolon yazılır. Önce zaman yazıp çalıştırın, sonra gelis_zamani yazıp
--   bir kez daha çalıştırın ve iki sonucu karşılaştırın.
SELECT window(gelis_zamani, '5 minutes').start AS pencere,
       durak,
       count(*) AS gecis
FROM gecisler
WHERE durak = 'TAKSIM'
GROUP BY window(gelis_zamani, '5 minutes'), durak;

--Sonuç (complete modu): 6 satır
--pencere           durak   gecis
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  TAKSIM     91
--2024-01-16 08:10  TAKSIM     93
--2024-01-16 08:15  TAKSIM     92
--2024-01-16 08:20  TAKSIM     99
--2024-01-16 08:25  TAKSIM    100

--Sonuç (complete modu): 6 satır
--pencere           durak   gecis
--2024-01-16 08:00  TAKSIM     87
--2024-01-16 08:05  TAKSIM     64
--2024-01-16 08:10  TAKSIM     93
--2024-01-16 08:15  TAKSIM     92
--2024-01-16 08:20  TAKSIM    126
--2024-01-16 08:25  TAKSIM    100
