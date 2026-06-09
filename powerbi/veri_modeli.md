# 🔗 İK Power BI - Veri Modeli

## Yıldız Şema

```
┌─────────────────┐
│   Calisanlar    │     ┌─────────────────┐
│ (Fact/Dimension)│────▶│   Performans    │
│                 │     │  (Fact Tablosu)  │
│ *CalisanID (PK)│     │ PerformansID    │
│  Ad, Soyad     │     │ CalisanID (FK)  │
│  Cinsiyet      │     │ Yil             │
│  Departman     │     │ PerformansPuani  │
│  Pozisyon      │     │ HedefGercekleme  │
│  BrutMaas      │     │ YetkinlikPuani   │
│  Durum         │     │ GenelDegerlendirme│
│  MemnuniyetSkoru│     └─────────────────┘
│  BaglilikSkoru │     
│  ...           │     ┌─────────────────┐
│                │────▶│   Egitimler     │
│                │     │  (Fact Tablosu)  │
│                │     │ EgitimID        │
│                │     │ CalisanID (FK)  │
│                │     │ EgitimAdi       │
│                │     │ Maliyet         │
│                │     │ Tamamladi       │
│                │     └─────────────────┘
│                │     
│                │     ┌─────────────────┐
│                │────▶│   Izinler       │
│                │     │  (Fact Tablosu)  │
└─────────────────┘     │ IzinID         │
                        │ CalisanID (FK) │
                        │ IzinTuru       │
                        │ GunSayisi      │
                        └─────────────────┘
```

## Tablo İlişkileri

| Kaynak | Sütun | Hedef | Sütun | Tip | Kardinalite |
|--------|-------|-------|-------|-----|-------------|
| Performans | CalisanID | Calisanlar | CalisanID | Aktif | N:1 |
| Egitimler | CalisanID | Calisanlar | CalisanID | Aktif | N:1 |
| Izinler | CalisanID | Calisanlar | CalisanID | Aktif | N:1 |

## Hesaplanan Sütunlar

### Calisanlar Tablosu
```dax
Ad Soyad = Calisanlar[Ad] & " " & Calisanlar[Soyad]

Yaş Grubu = 
SWITCH(TRUE(),
    Calisanlar[Yas] < 25, "22-24",
    Calisanlar[Yas] < 30, "25-29",
    Calisanlar[Yas] < 35, "30-34",
    Calisanlar[Yas] < 40, "35-39",
    Calisanlar[Yas] < 45, "40-44",
    Calisanlar[Yas] < 50, "45-49",
    "50+"
)

Kıdem Grubu = 
SWITCH(TRUE(),
    Calisanlar[KidemYil] < 1, "0-1 Yıl",
    Calisanlar[KidemYil] < 3, "1-3 Yıl",
    Calisanlar[KidemYil] < 5, "3-5 Yıl",
    Calisanlar[KidemYil] < 10, "5-10 Yıl",
    "10+ Yıl"
)

Maaş Bandı = 
SWITCH(TRUE(),
    Calisanlar[BrutMaas] >= 50000, "50K+ ₺",
    Calisanlar[BrutMaas] >= 35000, "35-50K ₺",
    Calisanlar[BrutMaas] >= 25000, "25-35K ₺",
    Calisanlar[BrutMaas] >= 15000, "15-25K ₺",
    "15K altı ₺"
)

Çalışma Modeli = 
SWITCH(TRUE(),
    Calisanlar[HaftalikUzaktanGun] = 0, "Tam Ofis",
    Calisanlar[HaftalikUzaktanGun] <= 2, "Hibrit (1-2 gün)",
    Calisanlar[HaftalikUzaktanGun] <= 3, "Hibrit (3 gün)",
    "Tam Uzaktan"
)

Fazla Mesai Grubu = 
SWITCH(TRUE(),
    Calisanlar[AylikFazlaMesai] = 0, "Yok",
    Calisanlar[AylikFazlaMesai] <= 5, "1-5 Saat",
    Calisanlar[AylikFazlaMesai] <= 10, "6-10 Saat",
    Calisanlar[AylikFazlaMesai] <= 20, "11-20 Saat",
    "20+ Saat"
)
```
