# 📊 İnsan Kaynakları (İK) Veri Analizi

## Proje Hakkında
Bu proje, bir şirketin insan kaynakları verilerini uçtan uca Microsoft araçları kullanarak analiz etmektedir. Çalışan memnuniyeti, işten ayrılma (turnover), performans değerlendirmesi, maaş analizi ve departman karşılaştırması gibi temel İK metriklerini kapsamaktadır.

## 📁 Proje Yapısı

```
Proje2-IK-Analizi/
├── data/                              # Veri dosyaları
│   ├── calisanlar.csv                 # Ana çalışan verileri (500 kayıt)
│   ├── performans.csv                 # Performans değerlendirmeleri
│   ├── egitimler.csv                  # Eğitim kayıtları
│   ├── izinler.csv                    # İzin kullanım verileri
│   └── generate_hr_data.py           # Veri oluşturma scripti
├── sql/                              # SQL Server sorguları
│   ├── 01_veritabani_olusturma.sql   # Tablo oluşturma
│   ├── 02_temel_analiz.sql           # Temel İK analizi
│   ├── 03_ileri_analiz.sql           # İleri düzey analiz
│   └── 04_stored_procedures.sql      # SP'ler
├── excel/                            # Excel analiz dosyaları
│   ├── pivot_tablo_rehberi.md        # Pivot tablo rehberi
│   └── excel_formulleri.md           # Excel formülleri
├── powerbi/                          # Power BI dosyaları
│   ├── veri_modeli.md                # Veri modeli
│   ├── dax_olculeri.md               # DAX formülleri
│   ├── dashboard_tasarimi.md         # Dashboard tasarımı
│   └── powerquery_m_kodlari.md       # M kodları
├── docs/                             # Dokümantasyon
│   ├── proje_raporu.md               # Analiz raporu
│   └── bulgular_ve_oneriler.md       # Bulgular ve öneriler
└── README.md                         # Bu dosya
```

## 🛠️ Kullanılan Microsoft Araçları

| Araç | Kullanım Amacı |
|------|----------------|
| **SQL Server** | Veritabanı, veri sorgulama, analiz |
| **Excel** | Pivot tablolar, HR dashboard, formüller |
| **Power BI** | İnteraktif İK dashboard'u |
| **Power Query** | Veri temizleme ve birleştirme |

## 📈 Analiz Kapsamı

- **Çalışan Demografisi**: Yaş, cinsiyet, eğitim seviyesi dağılımı
- **İşten Ayrılma Analizi**: Turnover oranı, ayrılma nedenleri, risk tahmini
- **Maaş Analizi**: Departman/pozisyon bazlı maaş dağılımı, eşitlik analizi
- **Performans Değerlendirme**: Performans dağılımı, departman karşılaştırma
- **Eğitim Analizi**: Eğitim katılımı, etkisi, bütçe analizi
- **İzin Analizi**: İzin kullanım oranları, mevsimsel trendler
- **Çalışan Memnuniyeti**: Memnuniyet skorları, etkileyen faktörler
- **İşe Alım**: Kaynak analizi, time-to-hire, maliyet

## 📅 Veri Bilgileri
- **Çalışan Sayısı**: 500 çalışan
- **Departman Sayısı**: 8 departman
- **Veri Dönemi**: 2020 – 2025
- **Performans Kaydı**: 2.000+ değerlendirme
- **Eğitim Kaydı**: 1.500+ katılım
