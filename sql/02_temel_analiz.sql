-- ============================================================
-- İK ANALİZİ - TEMEL ANALİZ SORGULARI
-- Microsoft SQL Server
-- ============================================================

USE IKDB;
GO

-- ============================================================
-- A. ÇALIŞAN DEMOGRAFİSİ
-- ============================================================

-- 1. Genel Özet
SELECT 
    COUNT(*) AS ToplamCalisan,
    SUM(CASE WHEN Durum = 'Aktif' THEN 1 ELSE 0 END) AS AktifCalisan,
    SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1 ELSE 0 END) AS AyrilanCalisan,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtalamaMaas,
    FORMAT(AVG(CAST(Yas AS FLOAT)), 'N1') AS OrtalamaYas,
    FORMAT(AVG(KidemYil), 'N1') AS OrtalamaKidem
FROM Calisanlar;

-- 2. Departman Bazlı Dağılım
SELECT 
    Departman,
    COUNT(*) AS ToplamCalisan,
    SUM(CASE WHEN Durum = 'Aktif' THEN 1 ELSE 0 END) AS AktifCalisan,
    SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1 ELSE 0 END) AS AyrilanCalisan,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtalamaMaas,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
    FORMAT(AVG(CAST(BaglilikSkoru AS FLOAT)), 'N2') AS OrtBaglilik
FROM Calisanlar
GROUP BY Departman
ORDER BY COUNT(*) DESC;

-- 3. Cinsiyet Dağılımı
SELECT 
    Cinsiyet,
    COUNT(*) AS Sayi,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Calisanlar), 'N1') + '%' AS Oran,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtalamaMaas,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet
FROM Calisanlar
GROUP BY Cinsiyet;

-- 4. Eğitim Seviyesi Dağılımı
SELECT 
    EgitimSeviyesi,
    COUNT(*) AS Sayi,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtalamaMaas,
    FORMAT(AVG(CAST(Yas AS FLOAT)), 'N1') AS OrtYas,
    SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1 ELSE 0 END) AS Ayrilan,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani
FROM Calisanlar
GROUP BY EgitimSeviyesi
ORDER BY AVG(BrutMaas) DESC;

-- 5. Yaş Grubu Dağılımı
SELECT 
    CASE 
        WHEN Yas < 25 THEN '22-24'
        WHEN Yas < 30 THEN '25-29'
        WHEN Yas < 35 THEN '30-34'
        WHEN Yas < 40 THEN '35-39'
        WHEN Yas < 45 THEN '40-44'
        WHEN Yas < 50 THEN '45-49'
        ELSE '50+'
    END AS YasGrubu,
    COUNT(*) AS Sayi,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtalamaMaas,
    FORMAT(AVG(KidemYil), 'N1') AS OrtKidem
FROM Calisanlar
WHERE Durum = 'Aktif'
GROUP BY CASE 
    WHEN Yas < 25 THEN '22-24'
    WHEN Yas < 30 THEN '25-29'
    WHEN Yas < 35 THEN '30-34'
    WHEN Yas < 40 THEN '35-39'
    WHEN Yas < 45 THEN '40-44'
    WHEN Yas < 50 THEN '45-49'
    ELSE '50+'
END
ORDER BY YasGrubu;

-- ============================================================
-- B. MAAŞ ANALİZİ
-- ============================================================

-- 6. Departman Bazlı Maaş İstatistikleri
SELECT 
    Departman,
    COUNT(*) AS CalisanSayisi,
    FORMAT(MIN(BrutMaas), 'N0') AS MinMaas,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas,
    FORMAT(MAX(BrutMaas), 'N0') AS MaxMaas,
    FORMAT(STDEV(BrutMaas), 'N0') AS StdSapma,
    FORMAT(SUM(BrutMaas), 'N0') AS ToplamBordro
FROM Calisanlar
WHERE Durum = 'Aktif'
GROUP BY Departman
ORDER BY AVG(BrutMaas) DESC;

-- 7. Cinsiyet Bazlı Maaş Eşitliği (Gender Pay Gap)
SELECT 
    Departman,
    FORMAT(AVG(CASE WHEN Cinsiyet = 'Erkek' THEN BrutMaas END), 'N0') AS ErkekOrtMaas,
    FORMAT(AVG(CASE WHEN Cinsiyet = 'Kadın' THEN BrutMaas END), 'N0') AS KadinOrtMaas,
    FORMAT(
        (AVG(CASE WHEN Cinsiyet = 'Erkek' THEN BrutMaas END) - 
         AVG(CASE WHEN Cinsiyet = 'Kadın' THEN BrutMaas END)) * 100.0 /
        AVG(CASE WHEN Cinsiyet = 'Erkek' THEN BrutMaas END), 'N1'
    ) + '%' AS MaasFarki
FROM Calisanlar
WHERE Durum = 'Aktif'
GROUP BY Departman
ORDER BY Departman;

-- 8. Kıdem Bazlı Maaş Dağılımı
SELECT 
    CASE 
        WHEN KidemYil < 1 THEN '0-1 Yıl'
        WHEN KidemYil < 3 THEN '1-3 Yıl'
        WHEN KidemYil < 5 THEN '3-5 Yıl'
        WHEN KidemYil < 10 THEN '5-10 Yıl'
        ELSE '10+ Yıl'
    END AS KidemGrubu,
    COUNT(*) AS CalisanSayisi,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet
FROM Calisanlar
WHERE Durum = 'Aktif'
GROUP BY CASE 
    WHEN KidemYil < 1 THEN '0-1 Yıl'
    WHEN KidemYil < 3 THEN '1-3 Yıl'
    WHEN KidemYil < 5 THEN '3-5 Yıl'
    WHEN KidemYil < 10 THEN '5-10 Yıl'
    ELSE '10+ Yıl'
END
ORDER BY AVG(BrutMaas);

-- ============================================================
-- C. İŞTEN AYRILMA (TURNOVER) ANALİZİ
-- ============================================================

-- 9. Genel Turnover Oranı
SELECT 
    COUNT(*) AS ToplamCalisan,
    SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1 ELSE 0 END) AS AyrilanSayi,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN BrutMaas * 12 * 0.5 ELSE 0 END), 'N0') AS TahminiTurnoverMaliyeti
FROM Calisanlar;

-- 10. Ayrılma Nedenleri
SELECT 
    AyrilmaNedeni,
    COUNT(*) AS Sayi,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Calisanlar WHERE Durum = 'Ayrıldı'), 'N1') + '%' AS Oran,
    FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas,
    FORMAT(AVG(KidemYil), 'N1') AS OrtKidem,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet
FROM Calisanlar
WHERE Durum = 'Ayrıldı' AND AyrilmaNedeni IS NOT NULL
GROUP BY AyrilmaNedeni
ORDER BY COUNT(*) DESC;

-- 11. Departman Bazlı Turnover
SELECT 
    Departman,
    COUNT(*) AS ToplamCalisan,
    SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1 ELSE 0 END) AS Ayrilan,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani,
    FORMAT(AVG(CASE WHEN Durum = 'Ayrıldı' THEN CAST(MemnuniyetSkoru AS FLOAT) END), 'N2') AS AyrilanOrtMemnuniyet,
    FORMAT(AVG(CASE WHEN Durum = 'Aktif' THEN CAST(MemnuniyetSkoru AS FLOAT) END), 'N2') AS AktifOrtMemnuniyet
FROM Calisanlar
GROUP BY Departman
ORDER BY SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) / COUNT(*) DESC;

-- 12. Turnover Risk Analizi
SELECT 
    CalisanID,
    Ad + ' ' + Soyad AS AdSoyad,
    Departman,
    Pozisyon,
    FORMAT(BrutMaas, 'N0') AS Maas,
    MemnuniyetSkoru,
    BaglilikSkoru,
    AylikFazlaMesai,
    KidemYil,
    CASE 
        WHEN MemnuniyetSkoru <= 2.5 AND BaglilikSkoru <= 2.5 THEN '🔴 Yüksek Risk'
        WHEN MemnuniyetSkoru <= 3.0 OR BaglilikSkoru <= 3.0 THEN '🟡 Orta Risk'
        WHEN AylikFazlaMesai >= 20 THEN '🟡 Orta Risk (Tükenmişlik)'
        ELSE '🟢 Düşük Risk'
    END AS TurnoverRiski
FROM Calisanlar
WHERE Durum = 'Aktif'
ORDER BY MemnuniyetSkoru ASC, BaglilikSkoru ASC;

-- ============================================================
-- D. PERFORMANS ANALİZİ
-- ============================================================

-- 13. Genel Performans Dağılımı
SELECT 
    GenelDegerlendirme,
    COUNT(*) AS Sayi,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Performans WHERE Yil = 2025), 'N1') + '%' AS Oran,
    FORMAT(AVG(PerformansPuani), 'N2') AS OrtPuan,
    FORMAT(AVG(HedefGercekleme), 'N1') + '%' AS OrtHedefGercekleme
FROM Performans
WHERE Yil = 2025
GROUP BY GenelDegerlendirme
ORDER BY AVG(PerformansPuani) DESC;

-- 14. Departman Bazlı Performans
SELECT 
    c.Departman,
    FORMAT(AVG(p.PerformansPuani), 'N2') AS OrtPerformans,
    FORMAT(AVG(p.HedefGercekleme), 'N1') + '%' AS OrtHedefGercekleme,
    FORMAT(AVG(p.YetkinlikPuani), 'N2') AS OrtYetkinlik,
    COUNT(CASE WHEN p.GenelDegerlendirme IN ('Mükemmel', 'Beklentinin Üstünde') THEN 1 END) AS YuksekPerformansli,
    COUNT(CASE WHEN p.GenelDegerlendirme IN ('Yetersiz', 'Geliştirilmeli') THEN 1 END) AS DusukPerformansli
FROM Performans p
INNER JOIN Calisanlar c ON p.CalisanID = c.CalisanID
WHERE p.Yil = 2025
GROUP BY c.Departman
ORDER BY AVG(p.PerformansPuani) DESC;

-- 15. Performans Trendi (Yıllık)
SELECT 
    Yil,
    COUNT(*) AS DegerlendirmeSayisi,
    FORMAT(AVG(PerformansPuani), 'N2') AS OrtPerformans,
    FORMAT(AVG(HedefGercekleme), 'N1') + '%' AS OrtHedefGercekleme,
    COUNT(CASE WHEN GenelDegerlendirme = 'Mükemmel' THEN 1 END) AS Mukemmel,
    COUNT(CASE WHEN GenelDegerlendirme = 'Yetersiz' THEN 1 END) AS Yetersiz
FROM Performans
GROUP BY Yil
ORDER BY Yil;

-- ============================================================
-- E. MEMNUNİYET ANALİZİ
-- ============================================================

-- 16. Memnuniyet Dağılımı
SELECT 
    CASE 
        WHEN MemnuniyetSkoru >= 4.5 THEN 'Çok Memnun (4.5-5.0)'
        WHEN MemnuniyetSkoru >= 3.5 THEN 'Memnun (3.5-4.4)'
        WHEN MemnuniyetSkoru >= 2.5 THEN 'Nötr (2.5-3.4)'
        WHEN MemnuniyetSkoru >= 1.5 THEN 'Memnuniyetsiz (1.5-2.4)'
        ELSE 'Çok Memnuniyetsiz (1.0-1.4)'
    END AS MemnuniyetGrubu,
    COUNT(*) AS Sayi,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Calisanlar WHERE Durum = 'Aktif'), 'N1') + '%' AS Oran
FROM Calisanlar
WHERE Durum = 'Aktif'
GROUP BY CASE 
    WHEN MemnuniyetSkoru >= 4.5 THEN 'Çok Memnun (4.5-5.0)'
    WHEN MemnuniyetSkoru >= 3.5 THEN 'Memnun (3.5-4.4)'
    WHEN MemnuniyetSkoru >= 2.5 THEN 'Nötr (2.5-3.4)'
    WHEN MemnuniyetSkoru >= 1.5 THEN 'Memnuniyetsiz (1.5-2.4)'
    ELSE 'Çok Memnuniyetsiz (1.0-1.4)'
END
ORDER BY MIN(MemnuniyetSkoru) DESC;

-- 17. Fazla Mesai ve Memnuniyet İlişkisi
SELECT 
    CASE 
        WHEN AylikFazlaMesai = 0 THEN 'Fazla Mesai Yok'
        WHEN AylikFazlaMesai <= 5 THEN '1-5 Saat'
        WHEN AylikFazlaMesai <= 10 THEN '6-10 Saat'
        WHEN AylikFazlaMesai <= 20 THEN '11-20 Saat'
        ELSE '20+ Saat'
    END AS FazlaMesaiGrubu,
    COUNT(*) AS CalisanSayisi,
    FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
    FORMAT(AVG(CAST(BaglilikSkoru AS FLOAT)), 'N2') AS OrtBaglilik,
    FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS TurnoverOrani
FROM Calisanlar
GROUP BY CASE 
    WHEN AylikFazlaMesai = 0 THEN 'Fazla Mesai Yok'
    WHEN AylikFazlaMesai <= 5 THEN '1-5 Saat'
    WHEN AylikFazlaMesai <= 10 THEN '6-10 Saat'
    WHEN AylikFazlaMesai <= 20 THEN '11-20 Saat'
    ELSE '20+ Saat'
END
ORDER BY AVG(AylikFazlaMesai);

PRINT '✅ Temel İK analiz sorguları tamamlandı.';
GO
