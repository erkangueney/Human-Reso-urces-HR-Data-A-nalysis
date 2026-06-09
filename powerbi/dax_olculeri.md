# 📊 İK Power BI - DAX Ölçü Formülleri

## 1. Temel İK Metrikleri

### Toplam Çalışan
```dax
Toplam Çalışan = COUNTROWS(Calisanlar)
```

### Aktif Çalışan
```dax
Aktif Çalışan = 
CALCULATE(
    COUNTROWS(Calisanlar),
    Calisanlar[Durum] = "Aktif"
)
```

### Ayrılan Çalışan
```dax
Ayrılan Çalışan = 
CALCULATE(
    COUNTROWS(Calisanlar),
    Calisanlar[Durum] = "Ayrıldı"
)
```

### Turnover Oranı
```dax
Turnover Oranı = 
DIVIDE(
    [Ayrılan Çalışan],
    [Toplam Çalışan],
    0
)
```

### Ortalama Maaş
```dax
Ortalama Maaş = 
CALCULATE(
    AVERAGE(Calisanlar[BrutMaas]),
    Calisanlar[Durum] = "Aktif"
)
```

### Aylık Toplam Bordro
```dax
Aylık Bordro = 
CALCULATE(
    SUM(Calisanlar[BrutMaas]),
    Calisanlar[Durum] = "Aktif"
)
```

### Yıllık Bordro Maliyeti
```dax
Yıllık Bordro = [Aylık Bordro] * 12
```

---

## 2. Memnuniyet ve Bağlılık

### Ortalama Memnuniyet Skoru
```dax
Ort. Memnuniyet = 
CALCULATE(
    AVERAGE(Calisanlar[MemnuniyetSkoru]),
    Calisanlar[Durum] = "Aktif"
)
```

### Ortalama Bağlılık Skoru
```dax
Ort. Bağlılık = 
CALCULATE(
    AVERAGE(Calisanlar[BaglilikSkoru]),
    Calisanlar[Durum] = "Aktif"
)
```

### Memnun Çalışan Oranı (4+)
```dax
Memnun Çalışan Oranı = 
DIVIDE(
    CALCULATE(
        COUNTROWS(Calisanlar),
        Calisanlar[MemnuniyetSkoru] >= 4,
        Calisanlar[Durum] = "Aktif"
    ),
    [Aktif Çalışan],
    0
)
```

### eNPS (Employee Net Promoter Score)
```dax
eNPS = 
VAR _Promoters = CALCULATE(COUNTROWS(Calisanlar), Calisanlar[BaglilikSkoru] >= 4.5, Calisanlar[Durum] = "Aktif")
VAR _Detractors = CALCULATE(COUNTROWS(Calisanlar), Calisanlar[BaglilikSkoru] <= 2.5, Calisanlar[Durum] = "Aktif")
VAR _Total = [Aktif Çalışan]
RETURN
DIVIDE(_Promoters - _Detractors, _Total, 0) * 100
```

---

## 3. Performans Metrikleri

### Ortalama Performans Puanı
```dax
Ort. Performans = AVERAGE(Performans[PerformansPuani])
```

### Yüksek Performanslı Çalışan Sayısı
```dax
Yüksek Performanslı = 
CALCULATE(
    COUNTROWS(Performans),
    Performans[GenelDegerlendirme] IN {"Mükemmel", "Beklentinin Üstünde"}
)
```

### Düşük Performanslı Çalışan Sayısı
```dax
Düşük Performanslı = 
CALCULATE(
    COUNTROWS(Performans),
    Performans[GenelDegerlendirme] IN {"Yetersiz", "Geliştirilmeli"}
)
```

### Hedef Gerçekleşme Oranı
```dax
Ort. Hedef Gerçekleşme = AVERAGE(Performans[HedefGercekleme])
```

### Performans Trendi (YoY)
```dax
Performans Değişimi YoY = 
VAR _BuYil = CALCULATE(AVERAGE(Performans[PerformansPuani]), Performans[Yil] = MAX(Performans[Yil]))
VAR _GecenYil = CALCULATE(AVERAGE(Performans[PerformansPuani]), Performans[Yil] = MAX(Performans[Yil]) - 1)
RETURN _BuYil - _GecenYil
```

---

## 4. Turnover Risk Skoru

### Turnover Risk Skoru
```dax
Turnover Risk Skoru = 
VAR _MemnuniyetRisk = 
    SWITCH(TRUE(),
        Calisanlar[MemnuniyetSkoru] <= 2.0, 10,
        Calisanlar[MemnuniyetSkoru] <= 2.5, 8,
        Calisanlar[MemnuniyetSkoru] <= 3.0, 5,
        Calisanlar[MemnuniyetSkoru] <= 3.5, 3,
        1
    )
VAR _BaglilikRisk = 
    SWITCH(TRUE(),
        Calisanlar[BaglilikSkoru] <= 2.0, 10,
        Calisanlar[BaglilikSkoru] <= 2.5, 8,
        Calisanlar[BaglilikSkoru] <= 3.0, 5,
        Calisanlar[BaglilikSkoru] <= 3.5, 3,
        1
    )
VAR _FazlaMesaiRisk = 
    SWITCH(TRUE(),
        Calisanlar[AylikFazlaMesai] >= 25, 10,
        Calisanlar[AylikFazlaMesai] >= 18, 7,
        Calisanlar[AylikFazlaMesai] >= 12, 4,
        1
    )
RETURN
ROUND((_MemnuniyetRisk * 0.35 + _BaglilikRisk * 0.30 + _FazlaMesaiRisk * 0.15) * 10, 0)
```

### Risk Seviyesi
```dax
Risk Seviyesi = 
SWITCH(TRUE(),
    [Turnover Risk Skoru] >= 70, "🔴 Kritik",
    [Turnover Risk Skoru] >= 50, "🟠 Yüksek",
    [Turnover Risk Skoru] >= 35, "🟡 Orta",
    "🟢 Düşük"
)
```

---

## 5. Eğitim Metrikleri

### Toplam Eğitim Saati
```dax
Toplam Eğitim Saati = 
CALCULATE(
    SUM(Egitimler[SureSaat]),
    Egitimler[Tamamladi] = "Evet"
)
```

### Eğitim Bütçesi
```dax
Eğitim Bütçesi = SUM(Egitimler[Maliyet])
```

### Kişi Başı Eğitim Saati
```dax
Kişi Başı Eğitim Saati = 
DIVIDE(
    [Toplam Eğitim Saati],
    [Aktif Çalışan],
    0
)
```

### Eğitim Tamamlama Oranı
```dax
Eğitim Tamamlama Oranı = 
DIVIDE(
    CALCULATE(COUNTROWS(Egitimler), Egitimler[Tamamladi] = "Evet"),
    COUNTROWS(Egitimler),
    0
)
```

### Sertifika Oranı
```dax
Sertifika Oranı = 
DIVIDE(
    CALCULATE(COUNTROWS(Egitimler), Egitimler[Sertifika] = "Evet"),
    COUNTROWS(Egitimler),
    0
)
```

---

## 6. İzin Metrikleri

### Toplam İzin Günü
```dax
Toplam İzin Günü = SUM(Izinler[GunSayisi])
```

### Kişi Başı İzin Kullanımı
```dax
Kişi Başı İzin = 
DIVIDE(
    [Toplam İzin Günü],
    DISTINCTCOUNT(Izinler[CalisanID]),
    0
)
```

### İzin Kullanım Oranı
```dax
İzin Kullanım Oranı = 
VAR _Kullanilan = CALCULATE(SUM(Izinler[GunSayisi]), Izinler[IzinTuru] = "Yıllık İzin")
VAR _Hak = CALCULATE(SUM(Izinler[YillikHak]), Izinler[IzinTuru] = "Yıllık İzin")
RETURN DIVIDE(_Kullanilan, _Hak, 0)
```

---

## 7. Cinsiyet Eşitliği Metrikleri

### Kadın Çalışan Oranı
```dax
Kadın Oranı = 
DIVIDE(
    CALCULATE(COUNTROWS(Calisanlar), Calisanlar[Cinsiyet] = "Kadın", Calisanlar[Durum] = "Aktif"),
    [Aktif Çalışan],
    0
)
```

### Gender Pay Gap
```dax
Gender Pay Gap = 
VAR _ErkekOrt = CALCULATE(AVERAGE(Calisanlar[BrutMaas]), Calisanlar[Cinsiyet] = "Erkek", Calisanlar[Durum] = "Aktif")
VAR _KadinOrt = CALCULATE(AVERAGE(Calisanlar[BrutMaas]), Calisanlar[Cinsiyet] = "Kadın", Calisanlar[Durum] = "Aktif")
RETURN
DIVIDE(_ErkekOrt - _KadinOrt, _ErkekOrt, 0)
```

### Kadın Yönetici Oranı
```dax
Kadın Yönetici Oranı = 
DIVIDE(
    CALCULATE(COUNTROWS(Calisanlar), Calisanlar[Cinsiyet] = "Kadın", Calisanlar[Yonetici] = "Evet", Calisanlar[Durum] = "Aktif"),
    CALCULATE(COUNTROWS(Calisanlar), Calisanlar[Yonetici] = "Evet", Calisanlar[Durum] = "Aktif"),
    0
)
```

---

## 8. Dinamik KPI Kartları

### Turnover Gösterimi
```dax
Turnover Gösterim = 
FORMAT([Turnover Oranı], "0.0%") & 
IF([Turnover Oranı] > 0.15, " ⚠️", " ✅")
```

### Bordro Formatı
```dax
Bordro Gösterim = 
VAR _Bordro = [Aylık Bordro]
RETURN
IF(
    _Bordro >= 1000000,
    FORMAT(_Bordro / 1000000, "0.0") & "M ₺",
    FORMAT(_Bordro / 1000, "0") & "K ₺"
)
```

### Memnuniyet Gösterimi
```dax
Memnuniyet Gösterim = 
VAR _Skor = [Ort. Memnuniyet]
RETURN
FORMAT(_Skor, "0.0") & "/5.0 " &
SWITCH(TRUE(),
    _Skor >= 4.0, "⭐⭐⭐⭐⭐",
    _Skor >= 3.5, "⭐⭐⭐⭐",
    _Skor >= 3.0, "⭐⭐⭐",
    _Skor >= 2.0, "⭐⭐",
    "⭐"
)
```
