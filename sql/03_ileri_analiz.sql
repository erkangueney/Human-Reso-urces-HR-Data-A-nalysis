-- ============================================================
-- İK ANALİZİ - İLERİ DÜZEY ANALİZ SORGULARI
-- Microsoft SQL Server
-- ============================================================

USE IKDB;
GO

-- ============================================================
-- A. TURNOVER TAHMİN MODELİ (RISK SKORU)
-- ============================================================

-- Çok faktörlü turnover risk skoru hesaplama
WITH RiskFaktorleri AS (
    SELECT 
        c.CalisanID,
        c.Ad + ' ' + c.Soyad AS AdSoyad,
        c.Departman,
        c.Pozisyon,
        c.BrutMaas,
        c.MemnuniyetSkoru,
        c.BaglilikSkoru,
        c.AylikFazlaMesai,
        c.KidemYil,
        ISNULL(p.PerformansPuani, 3.0) AS SonPerformans,
        -- Risk faktörleri (0-10 arası puan)
        -- 1. Memnuniyet riski
        CASE WHEN c.MemnuniyetSkoru <= 2.0 THEN 10
             WHEN c.MemnuniyetSkoru <= 2.5 THEN 8
             WHEN c.MemnuniyetSkoru <= 3.0 THEN 5
             WHEN c.MemnuniyetSkoru <= 3.5 THEN 3
             ELSE 1 END AS MemnuniyetRisk,
        -- 2. Bağlılık riski
        CASE WHEN c.BaglilikSkoru <= 2.0 THEN 10
             WHEN c.BaglilikSkoru <= 2.5 THEN 8
             WHEN c.BaglilikSkoru <= 3.0 THEN 5
             WHEN c.BaglilikSkoru <= 3.5 THEN 3
             ELSE 1 END AS BaglilikRisk,
        -- 3. Fazla mesai riski (tükenmişlik)
        CASE WHEN c.AylikFazlaMesai >= 25 THEN 10
             WHEN c.AylikFazlaMesai >= 18 THEN 7
             WHEN c.AylikFazlaMesai >= 12 THEN 4
             ELSE 1 END AS FazlaMesaiRisk,
        -- 4. Maaş riski (departman ortalamasına göre)
        CASE WHEN c.BrutMaas < (SELECT AVG(BrutMaas) * 0.7 FROM Calisanlar c2 WHERE c2.Departman = c.Departman AND c2.Durum = 'Aktif') THEN 9
             WHEN c.BrutMaas < (SELECT AVG(BrutMaas) * 0.85 FROM Calisanlar c2 WHERE c2.Departman = c.Departman AND c2.Durum = 'Aktif') THEN 6
             WHEN c.BrutMaas < (SELECT AVG(BrutMaas) FROM Calisanlar c2 WHERE c2.Departman = c.Departman AND c2.Durum = 'Aktif') THEN 3
             ELSE 1 END AS MaasRisk,
        -- 5. Kıdem riski (2-4 yıl en riskli dönem)
        CASE WHEN c.KidemYil BETWEEN 2 AND 4 THEN 8
             WHEN c.KidemYil < 1 THEN 6
             WHEN c.KidemYil BETWEEN 4 AND 6 THEN 4
             ELSE 2 END AS KidemRisk
    FROM Calisanlar c
    LEFT JOIN (
        SELECT CalisanID, PerformansPuani
        FROM Performans WHERE Yil = (SELECT MAX(Yil) FROM Performans)
    ) p ON c.CalisanID = p.CalisanID
    WHERE c.Durum = 'Aktif'
)
SELECT 
    CalisanID,
    AdSoyad,
    Departman,
    Pozisyon,
    FORMAT(BrutMaas, 'N0') AS Maas,
    MemnuniyetSkoru,
    BaglilikSkoru,
    AylikFazlaMesai,
    -- Ağırlıklı risk skoru (100 üzerinden)
    CAST((MemnuniyetRisk * 0.30 + BaglilikRisk * 0.25 + FazlaMesaiRisk * 0.15 + MaasRisk * 0.20 + KidemRisk * 0.10) * 10 AS INT) AS RiskSkoru,
    CASE 
        WHEN (MemnuniyetRisk * 0.30 + BaglilikRisk * 0.25 + FazlaMesaiRisk * 0.15 + MaasRisk * 0.20 + KidemRisk * 0.10) >= 7 THEN '🔴 Kritik Risk'
        WHEN (MemnuniyetRisk * 0.30 + BaglilikRisk * 0.25 + FazlaMesaiRisk * 0.15 + MaasRisk * 0.20 + KidemRisk * 0.10) >= 5 THEN '🟠 Yüksek Risk'
        WHEN (MemnuniyetRisk * 0.30 + BaglilikRisk * 0.25 + FazlaMesaiRisk * 0.15 + MaasRisk * 0.20 + KidemRisk * 0.10) >= 3.5 THEN '🟡 Orta Risk'
        ELSE '🟢 Düşük Risk'
    END AS RiskSeviyesi
FROM RiskFaktorleri
ORDER BY (MemnuniyetRisk * 0.30 + BaglilikRisk * 0.25 + FazlaMesaiRisk * 0.15 + MaasRisk * 0.20 + KidemRisk * 0.10) DESC;

-- ============================================================
-- B. MAAŞ EŞİTLİĞİ ANALİZİ (COMPA-RATIO)
-- ============================================================

-- Compa-Ratio: Çalışan maaşı / Pozisyon orta noktası
WITH PozisyonOrtaNoktasi AS (
    SELECT 
        Departman,
        Pozisyon,
        AVG(BrutMaas) AS OrtaNoktaMaas,
        MIN(BrutMaas) AS MinMaas,
        MAX(BrutMaas) AS MaxMaas
    FROM Calisanlar
    WHERE Durum = 'Aktif'
    GROUP BY Departman, Pozisyon
)
SELECT 
    c.CalisanID,
    c.Ad + ' ' + c.Soyad AS AdSoyad,
    c.Departman,
    c.Pozisyon,
    c.Cinsiyet,
    FORMAT(c.BrutMaas, 'N0') AS Maas,
    FORMAT(p.OrtaNoktaMaas, 'N0') AS PozisyonOrtaMaas,
    FORMAT(c.BrutMaas / p.OrtaNoktaMaas, 'N2') AS CompaRatio,
    CASE 
        WHEN c.BrutMaas / p.OrtaNoktaMaas < 0.80 THEN '⬇️ Düşük Ücretli'
        WHEN c.BrutMaas / p.OrtaNoktaMaas BETWEEN 0.80 AND 1.20 THEN '✅ Normal Aralık'
        ELSE '⬆️ Yüksek Ücretli'
    END AS MaasDurumu
FROM Calisanlar c
INNER JOIN PozisyonOrtaNoktasi p ON c.Departman = p.Departman AND c.Pozisyon = p.Pozisyon
WHERE c.Durum = 'Aktif'
ORDER BY c.BrutMaas / p.OrtaNoktaMaas ASC;

-- ============================================================
-- C. EĞİTİM ETKİ ANALİZİ
-- ============================================================

-- Eğitim alan vs almayan performans karşılaştırması
WITH EgitimDurumu AS (
    SELECT 
        c.CalisanID,
        c.Departman,
        CASE WHEN COUNT(e.EgitimID) > 0 THEN 'Eğitim Aldı' ELSE 'Eğitim Almadı' END AS EgitimAldiMi,
        COUNT(e.EgitimID) AS EgitimSayisi,
        ISNULL(SUM(e.SureSaat), 0) AS ToplamEgitimSaat,
        ISNULL(SUM(e.Maliyet), 0) AS ToplamEgitimMaliyet
    FROM Calisanlar c
    LEFT JOIN Egitimler e ON c.CalisanID = e.CalisanID AND e.Tamamladi = 'Evet'
    WHERE c.Durum = 'Aktif'
    GROUP BY c.CalisanID, c.Departman
)
SELECT 
    ed.EgitimAldiMi,
    COUNT(*) AS CalisanSayisi,
    FORMAT(AVG(CAST(p.PerformansPuani AS FLOAT)), 'N2') AS OrtPerformans,
    FORMAT(AVG(p.HedefGercekleme), 'N1') + '%' AS OrtHedefGercekleme,
    FORMAT(AVG(CAST(c.MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
    FORMAT(SUM(CASE WHEN c.Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani
FROM EgitimDurumu ed
INNER JOIN Calisanlar c ON ed.CalisanID = c.CalisanID
LEFT JOIN Performans p ON ed.CalisanID = p.CalisanID AND p.Yil = 2025
GROUP BY ed.EgitimAldiMi;

-- Eğitim kategorisi bazlı analiz
SELECT 
    e.EgitimKategorisi,
    COUNT(*) AS KatilimSayisi,
    COUNT(DISTINCT e.CalisanID) AS BenzersizKatilimci,
    FORMAT(SUM(e.Maliyet), 'N0') AS ToplamMaliyet,
    FORMAT(AVG(e.KatilimciDegerlendirme), 'N2') AS OrtDegerlendirme,
    FORMAT(SUM(CASE WHEN e.Tamamladi = 'Evet' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TamamlamaOrani,
    FORMAT(SUM(CASE WHEN e.Sertifika = 'Evet' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS SertifikaOrani
FROM Egitimler e
GROUP BY e.EgitimKategorisi
ORDER BY COUNT(*) DESC;

-- Eğitim ROI analizi
SELECT 
    e.EgitimKategorisi,
    FORMAT(SUM(e.Maliyet), 'N0') AS ToplamMaliyet,
    FORMAT(AVG(e.KatilimciDegerlendirme), 'N2') AS OrtKatilimciMemnuniyeti,
    FORMAT(SUM(CASE WHEN e.Tamamladi = 'Evet' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TamamlamaOrani,
    FORMAT(SUM(e.Maliyet) / COUNT(DISTINCT e.CalisanID), 'N0') AS KisiBasiMaliyet
FROM Egitimler e
GROUP BY e.EgitimKategorisi
ORDER BY SUM(e.Maliyet) DESC;

-- ============================================================
-- D. İZİN KULLANIM ANALİZİ
-- ============================================================

-- Departman bazlı izin kullanımı
SELECT 
    c.Departman,
    i.Yil,
    SUM(CASE WHEN i.IzinTuru = 'Yıllık İzin' THEN i.GunSayisi ELSE 0 END) AS YillikIzinKullanimi,
    SUM(CASE WHEN i.IzinTuru = 'Hastalık İzni' THEN i.GunSayisi ELSE 0 END) AS HastalikIzni,
    FORMAT(
        SUM(CASE WHEN i.IzinTuru = 'Yıllık İzin' THEN i.GunSayisi ELSE 0 END) * 1.0 / 
        COUNT(DISTINCT c.CalisanID), 'N1'
    ) AS KisiBasiYillikIzin,
    FORMAT(
        SUM(CASE WHEN i.IzinTuru = 'Hastalık İzni' THEN i.GunSayisi ELSE 0 END) * 1.0 / 
        COUNT(DISTINCT c.CalisanID), 'N1'
    ) AS KisiBasiHastalikIzni
FROM Izinler i
INNER JOIN Calisanlar c ON i.CalisanID = c.CalisanID
GROUP BY c.Departman, i.Yil
ORDER BY c.Departman, i.Yil;

-- Aylık izin dağılımı (mevsimsellik)
SELECT 
    MONTH(i.BaslangicTarihi) AS Ay,
    DATENAME(MONTH, i.BaslangicTarihi) AS AyAdi,
    COUNT(*) AS IzinSayisi,
    SUM(i.GunSayisi) AS ToplamGun,
    i.IzinTuru
FROM Izinler i
WHERE i.Yil = 2025
GROUP BY MONTH(i.BaslangicTarihi), DATENAME(MONTH, i.BaslangicTarihi), i.IzinTuru
ORDER BY MONTH(i.BaslangicTarihi);

-- ============================================================
-- E. UZAKTAN ÇALIŞMA ANALİZİ
-- ============================================================

-- Uzaktan çalışma ve performans/memnuniyet ilişkisi
SELECT 
    CASE 
        WHEN HaftalikUzaktanGun = 0 THEN 'Tam Ofis'
        WHEN HaftalikUzaktanGun <= 2 THEN 'Hibrit (1-2 gün)'
        WHEN HaftalikUzaktanGun <= 3 THEN 'Hibrit (3 gün)'
        ELSE 'Tam Uzaktan'
    END AS CalismaModeli,
    COUNT(*) AS CalisanSayisi,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
    FORMAT(AVG(CAST(BaglilikSkoru AS FLOAT)), 'N2') AS OrtBaglilik,
    FORMAT(AVG(CAST(AylikFazlaMesai AS FLOAT)), 'N1') AS OrtFazlaMesai,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani
FROM Calisanlar
GROUP BY CASE 
    WHEN HaftalikUzaktanGun = 0 THEN 'Tam Ofis'
    WHEN HaftalikUzaktanGun <= 2 THEN 'Hibrit (1-2 gün)'
    WHEN HaftalikUzaktanGun <= 3 THEN 'Hibrit (3 gün)'
    ELSE 'Tam Uzaktan'
END
ORDER BY AVG(MemnuniyetSkoru) DESC;

-- ============================================================
-- F. İŞE ALIM KAYNAK ANALİZİ
-- ============================================================

-- İşe alım kaynağı etkinliği
SELECT 
    IseAlimKaynagi,
    COUNT(*) AS ToplamIseAlim,
    SUM(CASE WHEN Durum = 'Aktif' THEN 1 ELSE 0 END) AS AktifCalisan,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani,
    FORMAT(AVG(KidemYil), 'N1') AS OrtKidem,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas
FROM Calisanlar
GROUP BY IseAlimKaynagi
ORDER BY SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) / COUNT(*) ASC;

-- ============================================================
-- G. HEADCOUNT TRENDİ
-- ============================================================

-- Yıllık headcount değişimi
SELECT 
    YEAR(IseGirisTarihi) AS Yil,
    COUNT(*) AS YeniIseAlim,
    (SELECT COUNT(*) FROM Calisanlar c2 WHERE YEAR(c2.AyrilmaTarihi) = YEAR(c1.IseGirisTarihi)) AS Ayrilan,
    COUNT(*) - (SELECT COUNT(*) FROM Calisanlar c2 WHERE YEAR(c2.AyrilmaTarihi) = YEAR(c1.IseGirisTarihi)) AS NetDegisim
FROM Calisanlar c1
GROUP BY YEAR(IseGirisTarihi)
ORDER BY YEAR(IseGirisTarihi);

PRINT '✅ İleri düzey İK analiz sorguları tamamlandı.';
GO
