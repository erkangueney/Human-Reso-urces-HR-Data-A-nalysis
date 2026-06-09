-- ============================================================
-- İNSAN KAYNAKLARI ANALİZİ - VERİTABANI OLUŞTURMA
-- Microsoft SQL Server
-- ============================================================

CREATE DATABASE IKDB;
GO

USE IKDB;
GO

-- ============================================================
-- TABLO OLUŞTURMA
-- ============================================================

-- 1. Çalışanlar Tablosu
CREATE TABLE Calisanlar (
    CalisanID NVARCHAR(10) PRIMARY KEY,
    Ad NVARCHAR(50),
    Soyad NVARCHAR(50),
    Cinsiyet NVARCHAR(10),
    DogumTarihi DATE,
    Yas INT,
    MedeniDurum NVARCHAR(10),
    EgitimSeviyesi NVARCHAR(20),
    Departman NVARCHAR(50),
    Pozisyon NVARCHAR(80),
    Yonetici NVARCHAR(5),
    Sehir NVARCHAR(30),
    IseGirisTarihi DATE,
    KidemYil DECIMAL(4,1),
    BrutMaas DECIMAL(10,2),
    IseAlimKaynagi NVARCHAR(30),
    Durum NVARCHAR(10),
    AyrilmaTarihi DATE NULL,
    AyrilmaNedeni NVARCHAR(30) NULL,
    MemnuniyetSkoru DECIMAL(3,1),
    BaglilikSkoru DECIMAL(3,1),
    AylikFazlaMesai INT,
    HaftalikUzaktanGun INT,
    -- Hesaplanan sütunlar
    AdSoyad AS (Ad + ' ' + Soyad),
    YillikMaas AS (BrutMaas * 12)
);
GO

-- 2. Performans Tablosu
CREATE TABLE Performans (
    PerformansID NVARCHAR(10) PRIMARY KEY,
    CalisanID NVARCHAR(10) NOT NULL,
    Yil INT,
    DegerlendirmeTarihi DATE,
    PerformansPuani DECIMAL(3,1),
    HedefGercekleme DECIMAL(5,1),
    YetkinlikPuani DECIMAL(3,1),
    GenelDegerlendirme NVARCHAR(30),
    FOREIGN KEY (CalisanID) REFERENCES Calisanlar(CalisanID)
);
GO

-- 3. Eğitimler Tablosu
CREATE TABLE Egitimler (
    EgitimID NVARCHAR(10) PRIMARY KEY,
    CalisanID NVARCHAR(10) NOT NULL,
    EgitimAdi NVARCHAR(100),
    EgitimKategorisi NVARCHAR(30),
    EgitimTarihi DATE,
    SureSaat DECIMAL(5,1),
    Maliyet DECIMAL(10,2),
    Tamamladi NVARCHAR(5),
    Sertifika NVARCHAR(5),
    KatilimciDegerlendirme DECIMAL(3,1),
    FOREIGN KEY (CalisanID) REFERENCES Calisanlar(CalisanID)
);
GO

-- 4. İzinler Tablosu
CREATE TABLE Izinler (
    IzinID NVARCHAR(10) PRIMARY KEY,
    CalisanID NVARCHAR(10) NOT NULL,
    Yil INT,
    IzinTuru NVARCHAR(20),
    BaslangicTarihi DATE,
    BitisTarihi DATE,
    GunSayisi INT,
    YillikHak INT,
    Durum NVARCHAR(15),
    FOREIGN KEY (CalisanID) REFERENCES Calisanlar(CalisanID)
);
GO

-- ============================================================
-- İNDEXLER
-- ============================================================

CREATE INDEX IX_Calisanlar_Dept ON Calisanlar(Departman);
CREATE INDEX IX_Calisanlar_Durum ON Calisanlar(Durum);
CREATE INDEX IX_Calisanlar_Sehir ON Calisanlar(Sehir);
CREATE INDEX IX_Performans_Calisan ON Performans(CalisanID);
CREATE INDEX IX_Performans_Yil ON Performans(Yil);
CREATE INDEX IX_Egitimler_Calisan ON Egitimler(CalisanID);
CREATE INDEX IX_Izinler_Calisan ON Izinler(CalisanID);
GO

-- ============================================================
-- VIEW'LAR
-- ============================================================

-- Çalışan Detay View'ı
CREATE VIEW vw_CalisanDetay AS
SELECT 
    c.*,
    ISNULL(p.SonPerformansPuani, 0) AS SonPerformansPuani,
    ISNULL(p.SonGenelDegerlendirme, 'Değerlendirilmedi') AS SonGenelDegerlendirme,
    ISNULL(e.ToplamEgitimSaati, 0) AS ToplamEgitimSaati,
    ISNULL(e.EgitimSayisi, 0) AS EgitimSayisi,
    ISNULL(iz.KullanilanIzin2025, 0) AS KullanilanIzin2025
FROM Calisanlar c
LEFT JOIN (
    SELECT CalisanID, PerformansPuani AS SonPerformansPuani, GenelDegerlendirme AS SonGenelDegerlendirme
    FROM Performans WHERE Yil = (SELECT MAX(Yil) FROM Performans)
) p ON c.CalisanID = p.CalisanID
LEFT JOIN (
    SELECT CalisanID, SUM(SureSaat) AS ToplamEgitimSaati, COUNT(*) AS EgitimSayisi
    FROM Egitimler WHERE Tamamladi = 'Evet' GROUP BY CalisanID
) e ON c.CalisanID = e.CalisanID
LEFT JOIN (
    SELECT CalisanID, SUM(GunSayisi) AS KullanilanIzin2025
    FROM Izinler WHERE Yil = 2025 AND IzinTuru = 'Yıllık İzin' GROUP BY CalisanID
) iz ON c.CalisanID = iz.CalisanID;
GO

PRINT '✅ İK veritabanı ve tablolar oluşturuldu.';
GO
