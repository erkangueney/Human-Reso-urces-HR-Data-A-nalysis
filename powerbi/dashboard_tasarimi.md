# 🎨 İK Power BI - Dashboard Tasarım Rehberi

## Dashboard Sayfa Yapısı

### Sayfa 1: İK Yönetici Özeti
### Sayfa 2: İşten Ayrılma (Turnover) Analizi
### Sayfa 3: Maaş ve Ücretlendirme Analizi
### Sayfa 4: Performans Değerlendirme
### Sayfa 5: Eğitim ve Gelişim
### Sayfa 6: Çalışan Profili (Drill-through)

---

## 🎨 Renk Paleti

| Kullanım | Renk | Hex |
|----------|------|-----|
| Ana Renk | İndigo | #4A148C |
| İkincil | Teal | #00897B |
| Pozitif | Yeşil | #43A047 |
| Negatif | Kırmızı | #E53935 |
| Uyarı | Amber | #FFB300 |
| Arka Plan | Açık Mor | #F3E5F5 |
| Kart | Beyaz | #FFFFFF |
| Metin | Koyu | #212121 |

---

## 📄 Sayfa 1: İK Yönetici Özeti

```
┌─────────────────────────────────────────────────────────────────┐
│ İK Analytics Dashboard            [Departman] [Şehir] [Yıl]   │
├─────────┬──────────┬──────────┬──────────┬─────────────────────┤
│ 👥      │ 📉       │ 💰       │ 😊       │ 📊                  │
│ Aktif   │ Turnover │ Ortalama │ Memnuniyet│ eNPS               │
│ Çalışan │ Oranı    │ Maaş     │ Skoru    │                     │
│ 400     │ %20      │ 28.5K ₺  │ 3.5/5    │ +15                │
├─────────┴──────────┴──────────┴──────────┴─────────────────────┤
│                                         │                      │
│  📊 Departman Bazlı Headcount          │  🥧 Cinsiyet         │
│  (Yatay Çubuk Grafik)                  │  Dağılımı            │
│  Her departman: Aktif | Ayrılan        │  (Halka Grafik)      │
│                                         │                      │
├─────────────────────────────────────────┤──────────────────────┤
│                                         │                      │
│  📈 Headcount Trendi                   │  🎓 Eğitim           │
│  (Alan Grafik)                          │  Seviyesi            │
│  Yıllık işe alım / ayrılma             │  (Pasta Grafik)      │
│                                         │                      │
└─────────────────────────────────────────┴──────────────────────┘
```

### KPI Kartları (5 adet):
1. **Aktif Çalışan**: Sayı + önceki dönem karşılaştırma
2. **Turnover Oranı**: % + trend oku
3. **Ortalama Maaş**: ₺ formatı
4. **Memnuniyet Skoru**: /5.0 + yıldız
5. **eNPS**: Skor + pozitif/negatif renk

---

## 📄 Sayfa 2: Turnover Analizi

```
┌─────────────────────────────────────────────────────────────────┐
│ İşten Ayrılma Analizi          [Dönem] [Departman]             │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│ Ayrılan  │ Turnover │ Tahmini  │ Risk Altındaki                 │
│ Sayısı   │ Oranı    │ Maliyet  │ Çalışan Sayısı                │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                               │                                 │
│  Ayrılma Nedenleri            │  Dept. Bazlı Turnover          │
│  (Yatay Çubuk + Veri Etiketi) │  (Kümelenmiş Sütun)           │
│                               │  Beklenen vs Gerçekleşen       │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Turnover Risk Haritası       │  Kıdem vs Turnover             │
│  (Scatter Plot)               │  (Çizgi Grafik)                │
│  X: Memnuniyet                │  Hangi kıdem aralığında        │
│  Y: Bağlılık                  │  daha çok ayrılma var          │
│  Renk: Risk seviyesi          │                                 │
│  Boyut: Maaş                  │                                 │
│                               │                                 │
├───────────────────────────────┴─────────────────────────────────┤
│  🔴 Risk Altındaki Çalışanlar Tablosu (Drill-through link)    │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sayfa 3: Maaş Analizi

```
┌─────────────────────────────────────────────────────────────────┐
│ Ücretlendirme Analizi          [Departman] [Pozisyon]          │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│ Ort. Maaş│ Aylık    │ Gender   │ Medyan                         │
│          │ Bordro   │ Pay Gap  │ Maaş                           │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                                                                 │
│  Departman Bazlı Maaş Dağılımı (Box Plot / Violin)            │
│  Min, Q1, Medyan, Q3, Max gösterimi                            │
│                                                                 │
├───────────────────────────────┬─────────────────────────────────┤
│                               │                                 │
│  Cinsiyet Bazlı Maaş         │  Eğitim Seviyesi vs Maaş       │
│  (Kümelenmiş Sütun)          │  (Çubuk Grafik)                │
│  Erkek vs Kadın per dept      │                                 │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Compa-Ratio Dağılımı        │  Kıdem vs Maaş                 │
│  (Histogram)                  │  (Scatter Plot)                │
│  Düşük/Normal/Yüksek ücretli │  Trend çizgisi ile             │
│                               │                                 │
└───────────────────────────────┴─────────────────────────────────┘
```

---

## 📄 Sayfa 4: Performans Değerlendirme

```
┌─────────────────────────────────────────────────────────────────┐
│ Performans Analizi             [Yıl] [Departman]               │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│ Ort.     │ Hedef    │ Yüksek   │ Düşük                          │
│ Performans│ Gerçekleşme│Performanslı│ Performanslı              │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                               │                                 │
│  Performans Dağılımı          │  Departman Karşılaştırma       │
│  (Histogram / Gauge)          │  (Radar Chart)                 │
│  Mükemmel-Yetersiz dağılımı   │  Performans, Yetkinlik,       │
│                               │  Hedef Gerçekleşme             │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Yıllık Performans Trendi    │  Performans vs Maaş            │
│  (Çizgi Grafik)               │  (Scatter Plot)                │
│  Yıl bazlı ortalama           │  Korelasyon analizi            │
│                               │                                 │
├───────────────────────────────┴─────────────────────────────────┤
│  9-Box Grid (Performans vs Potansiyel Matrisi)                 │
│  Yüksek Performans + Yüksek Potansiyel = Yıldız Çalışan       │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sayfa 5: Eğitim ve Gelişim

```
┌─────────────────────────────────────────────────────────────────┐
│ Eğitim Analizi                 [Kategori] [Departman]          │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│ Toplam   │ Kişi Başı│ Eğitim   │ Tamamlama                      │
│ Eğitim   │ Eğitim   │ Bütçesi  │ Oranı                          │
│ Saati    │ Saati    │          │                                │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                               │                                 │
│  Eğitim Kategorisi Dağılımı  │  Departman Bazlı Katılım       │
│  (Treemap)                    │  (Yatay Çubuk)                 │
│  Teknik, Yönetim, Zorunlu...  │                                 │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Eğitim Memnuniyet Skoru     │  Eğitim ROI Analizi            │
│  (Gauge Chart)                │  (Bubble Chart)                │
│  Katılımcı değerlendirmesi    │  X: Maliyet, Y: Etki          │
│                               │  Boyut: Katılımcı sayısı       │
│                               │                                 │
└───────────────────────────────┴─────────────────────────────────┘
```

---

## 📄 Sayfa 6: Çalışan Profili (Drill-through)

```
┌─────────────────────────────────────────────────────────────────┐
│ ← Geri    Çalışan Profil Kartı                                 │
├─────────────────────────┬───────────────────────────────────────┤
│  👤 Ad Soyad            │  📊 Performans Geçmişi              │
│  📧 Departman           │  (Çizgi Grafik - Yıl bazlı)         │
│  💼 Pozisyon            │                                       │
│  📅 İşe Giriş          │                                       │
│  💰 Maaş               │                                       │
│  ⏰ Kıdem              │                                       │
│  😊 Memnuniyet: 4.2    │                                       │
│  📈 Son Performans: 4.1│                                       │
├─────────────────────────┼───────────────────────────────────────┤
│  🎓 Eğitim Geçmişi     │  📅 İzin Kullanımı                  │
│  (Tablo)                │  (Stacked Bar)                       │
│  Eğitim adı, tarih,     │  Yıllık, Hastalık, Mazeret          │
│  sertifika durumu       │                                       │
└─────────────────────────┴───────────────────────────────────────┘
```

---

## 🔧 Tasarım Kuralları

### Tema
- **Ana Tema**: Profesyonel mor/teal gradyan
- **Arka Plan**: `#F3E5F5` (açık lavanta)
- **Kart**: Beyaz, `border-radius: 12px`, hafif gölge
- **Header**: `#4A148C` üzerine beyaz yazı

### Yazı Tipleri
- Başlık: **Segoe UI Semibold**, 20px
- KPI Değeri: **Segoe UI Bold**, 32px
- Gövde: **Segoe UI**, 11px

### İnteraktif Özellikler
- **Dilimleyiciler**: Departman, Şehir, Cinsiyet, Eğitim Seviyesi
- **Drill-through**: Çalışan profil sayfasına
- **Tooltip**: Özel tooltip sayfaları
- **Yer İşaretleri**: Aktif/Tüm çalışan görünümleri
- **Butonlar**: Sayfalar arası navigasyon

### Koşullu Biçimlendirme
- Turnover: >%15 kırmızı, %10-15 sarı, <%10 yeşil
- Memnuniyet: <3.0 kırmızı, 3.0-4.0 sarı, >4.0 yeşil
- Performans: Mükemmel yeşil, Yetersiz kırmızı
- Maaş: Compa-ratio <0.8 kırmızı, >1.2 mavi
