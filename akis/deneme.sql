-- Deneme dosyası | İleri görevlerin sorgularını buraya yapıştırıp çalıştırın:

SELECT turnike, olay_id, min(zaman) AS zaman, count(*) AS kac
FROM gecisler
GROUP BY turnike, olay_id
HAVING count(*) > 1;

-- bash oturumlar/07/akis.sh akis/deneme.sql

--SELECT durak, count(*) AS gecis
--FROM gecisler
--GROUP BY durak;

--Sonuç (complete modu): 16 satır
--durak               gecis
--4 LEVENT            1.704
--ATATURK OTO SANAYI    239
--DARUSSAFAKA           251
--GAYRETTEPE          2.026
--HACIOSMAN           1.283
--HALIC                 262
--ITU                   457
--LEVENT              1.158
--OSMANBEY            1.569
--SANAYI MAH.           577
--SEYRANTEPE            403
--SISHANE               625
--SISLI               4.239
--TAKSIM                562
--VEZNECILER            293
--YENIKAPI            5.505