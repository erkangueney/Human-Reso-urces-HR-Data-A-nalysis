-- ============================================================
-- İK ANALİZİ - STORED PROCEDURE'LER
-- Microsoft SQL Server
-- ============================================================

USE IKDB;
GO

-- 1. DEPARTMAN RAPORU
CREATE OR ALTER PROCEDURE sp_DepartmanRaporu
    @Departman NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        Departman,
        COUNT(*) AS ToplamCalisan,
        SUM(CASE WHEN Durum = 'Aktif' THEN 1 ELSE 0 END) AS Aktif,
        FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas,
        FORMAT(AVG(CAST(Yas AS FLOAT)), 'N1') AS OrtYas,
        FORMAT(AVG(KidemYil), 'N1') AS OrtKidem,
        FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS OrtMemnuniyet,
        FORMAT(AVG(CAST(BaglilikSkoru AS FLOAT)), 'N2') AS OrtBaglilik,
        FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) / COUNT(*) * 100, 'N1') + '%' AS Turnover,
        SUM(CASE WHEN Cinsiyet = 'Kadın' THEN 1 ELSE 0 END) AS KadinSayisi,
        SUM(CASE WHEN Cinsiyet = 'Erkek' THEN 1 ELSE 0 END) AS ErkekSayisi
    FROM Calisanlar
    WHERE @Departman IS NULL OR Departman = @Departman
    GROUP BY Departman
    ORDER BY COUNT(*) DESC;
END;
GO

-- 2. ÇALIŞAN KART RAPORU
CREATE OR ALTER PROCEDURE sp_CalisanKarti
    @CalisanID NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Çalışan bilgileri
    SELECT * FROM Calisanlar WHERE CalisanID = @CalisanID;
    
    -- Performans geçmişi
    SELECT Yil, PerformansPuani, HedefGercekleme, YetkinlikPuani, GenelDegerlendirme
    FROM Performans WHERE CalisanID = @CalisanID ORDER BY Yil;
    
    -- Eğitim geçmişi
    SELECT EgitimAdi, EgitimKategorisi, EgitimTarihi, Tamamladi, Sertifika, KatilimciDegerlendirme
    FROM Egitimler WHERE CalisanID = @CalisanID ORDER BY EgitimTarihi DESC;
    
    -- İzin özeti
    SELECT Yil, IzinTuru, SUM(GunSayisi) AS ToplamGun
    FROM Izinler WHERE CalisanID = @CalisanID
    GROUP BY Yil, IzinTuru ORDER BY Yil, IzinTuru;
END;
GO

-- 3. İK KPI DASHBOARD
CREATE OR ALTER PROCEDURE sp_IKDashboard
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Ana KPI'lar
    SELECT 
        COUNT(CASE WHEN Durum = 'Aktif' THEN 1 END) AS AktifCalisan,
        COUNT(*) AS ToplamCalisan,
        FORMAT(AVG(CASE WHEN Durum = 'Aktif' THEN BrutMaas END), 'N0') AS OrtMaas,
        FORMAT(AVG(CASE WHEN Durum = 'Aktif' THEN CAST(MemnuniyetSkoru AS FLOAT) END), 'N2') AS OrtMemnuniyet,
        FORMAT(SUM(CASE WHEN Durum = 'Ayrıldı' THEN 1.0 ELSE 0 END) / COUNT(*) * 100, 'N1') + '%' AS TurnoverOrani,
        FORMAT(AVG(CASE WHEN Durum = 'Aktif' THEN KidemYil END), 'N1') AS OrtKidem,
        FORMAT(SUM(CASE WHEN Durum = 'Aktif' THEN BrutMaas ELSE 0 END), 'N0') AS AylikBordro,
        COUNT(CASE WHEN Durum = 'Aktif' AND Cinsiyet = 'Kadın' THEN 1 END) AS KadinCalisan,
        COUNT(CASE WHEN Durum = 'Aktif' AND Cinsiyet = 'Erkek' THEN 1 END) AS ErkekCalisan
    FROM Calisanlar;
    
    -- Departman özeti
    SELECT Departman,
        COUNT(CASE WHEN Durum = 'Aktif' THEN 1 END) AS Aktif,
        FORMAT(AVG(BrutMaas), 'N0') AS OrtMaas,
        FORMAT(AVG(CAST(MemnuniyetSkoru AS FLOAT)), 'N2') AS Memnuniyet
    FROM Calisanlar GROUP BY Departman;
    
    -- Son 30 günde ayrılanlar
    SELECT CalisanID, Ad + ' ' + Soyad AS AdSoyad, Departman, AyrilmaTarihi, AyrilmaNedeni
    FROM Calisanlar
    WHERE Durum = 'Ayrıldı' AND AyrilmaTarihi >= DATEADD(DAY, -30, GETDATE())
    ORDER BY AyrilmaTarihi DESC;
END;
GO

-- 4. MAAŞ ARTIŞI SİMÜLASYONU
CREATE OR ALTER PROCEDURE sp_MaasArtisiSimulasyonu
    @ArtisOrani DECIMAL(5,2) = 10.0,
    @Departman NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        Departman,
        COUNT(*) AS CalisanSayisi,
        FORMAT(SUM(BrutMaas), 'N0') AS MevcutBordro,
        FORMAT(SUM(BrutMaas * (1 + @ArtisOrani / 100)), 'N0') AS YeniBordro,
        FORMAT(SUM(BrutMaas * @ArtisOrani / 100), 'N0') AS AylikEkMaliyet,
        FORMAT(SUM(BrutMaas * @ArtisOrani / 100) * 12, 'N0') AS YillikEkMaliyet
    FROM Calisanlar
    WHERE Durum = 'Aktif' AND (@Departman IS NULL OR Departman = @Departman)
    GROUP BY Departman
    ORDER BY SUM(BrutMaas) DESC;
    
    -- Toplam
    SELECT 
        'TOPLAM' AS Departman,
        COUNT(*) AS CalisanSayisi,
        FORMAT(SUM(BrutMaas), 'N0') AS MevcutAylikBordro,
        FORMAT(SUM(BrutMaas * (1 + @ArtisOrani / 100)), 'N0') AS YeniAylikBordro,
        FORMAT(SUM(BrutMaas * @ArtisOrani / 100) * 12, 'N0') AS YillikEkMaliyet
    FROM Calisanlar
    WHERE Durum = 'Aktif' AND (@Departman IS NULL OR Departman = @Departman);
END;
GO

-- Kullanım:
-- EXEC sp_DepartmanRaporu 'Bilgi Teknolojileri'
-- EXEC sp_CalisanKarti 'C0001'
-- EXEC sp_IKDashboard
-- EXEC sp_MaasArtisiSimulasyonu 15.0, 'Satış'

PRINT '✅ İK stored procedure''leri oluşturuldu.';
GO
