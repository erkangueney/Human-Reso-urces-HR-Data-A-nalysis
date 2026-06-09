import csv
import random
from datetime import datetime, timedelta

random.seed(123)

# Departmanlar ve pozisyonlar
departmanlar = {
    "Bilgi Teknolojileri": {
        "pozisyonlar": ["Yazılım Geliştirici", "Sistem Yöneticisi", "Veri Analisti", "QA Mühendisi", "IT Destek Uzmanı", "Proje Yöneticisi", "DevOps Mühendisi", "Takım Lideri"],
        "maas_aralik": (18000, 65000),
        "calisan_sayisi": 80
    },
    "Pazarlama": {
        "pozisyonlar": ["Dijital Pazarlama Uzmanı", "İçerik Yöneticisi", "SEO Uzmanı", "Marka Yöneticisi", "Sosyal Medya Uzmanı", "Pazarlama Müdürü"],
        "maas_aralik": (15000, 50000),
        "calisan_sayisi": 55
    },
    "Satış": {
        "pozisyonlar": ["Satış Temsilcisi", "Bölge Müdürü", "Satış Müdürü", "Anahtar Müşteri Yöneticisi", "İç Satış Uzmanı", "Satış Direktörü"],
        "maas_aralik": (14000, 55000),
        "calisan_sayisi": 70
    },
    "Finans": {
        "pozisyonlar": ["Muhasebeci", "Finansal Analist", "Bütçe Uzmanı", "İç Denetçi", "Finans Müdürü", "Hazine Uzmanı"],
        "maas_aralik": (16000, 55000),
        "calisan_sayisi": 50
    },
    "İnsan Kaynakları": {
        "pozisyonlar": ["İK Uzmanı", "İşe Alım Uzmanı", "Eğitim ve Gelişim Uzmanı", "Bordro Uzmanı", "İK Müdürü", "Organizasyon Geliştirme Uzmanı"],
        "maas_aralik": (15000, 48000),
        "calisan_sayisi": 35
    },
    "Üretim": {
        "pozisyonlar": ["Üretim Operatörü", "Kalite Kontrol Uzmanı", "Üretim Planlama Uzmanı", "Bakım Teknisyeni", "Üretim Müdürü", "Vardiya Amiri"],
        "maas_aralik": (12000, 42000),
        "calisan_sayisi": 90
    },
    "Lojistik": {
        "pozisyonlar": ["Depo Sorumlusu", "Lojistik Uzmanı", "Tedarik Zinciri Analisti", "Gümrük Uzmanı", "Lojistik Müdürü", "Sevkiyat Koordinatörü"],
        "maas_aralik": (13000, 45000),
        "calisan_sayisi": 60
    },
    "Ar-Ge": {
        "pozisyonlar": ["Araştırma Mühendisi", "Ürün Geliştirme Uzmanı", "Tasarım Mühendisi", "Patent Uzmanı", "Ar-Ge Müdürü", "Kıdemli Araştırmacı"],
        "maas_aralik": (20000, 60000),
        "calisan_sayisi": 60
    }
}

sehirler = ["İstanbul", "İstanbul", "İstanbul", "Ankara", "Ankara", "İzmir", "İzmir", "Bursa", "Kocaeli", "Antalya"]
egitim_seviyeleri = ["Lise", "Ön Lisans", "Lisans", "Yüksek Lisans", "Doktora"]
egitim_agirliklari = [0.10, 0.15, 0.45, 0.25, 0.05]
cinsiyetler = ["Erkek", "Kadın"]
medeni_durumlar = ["Evli", "Bekâr"]
ise_alim_kaynaklari = ["Kariyer Sitesi", "LinkedIn", "Referans", "Üniversite", "İK Ajansı", "Şirket Web Sitesi"]
ayrilma_nedenleri = ["", "Maaş Yetersizliği", "Kariyer Gelişimi", "İş-Yaşam Dengesi", "Yönetim", "Şirket Kültürü", "Taşınma", "Emeklilik", "Kendi İşi"]

rows = []
calisan_id = 1

for dept, info in departmanlar.items():
    for _ in range(info["calisan_sayisi"]):
        # İşe giriş tarihi (2015-2025 arası)
        gun_offset = random.randint(0, 3650)
        ise_giris = datetime(2015, 1, 1) + timedelta(days=gun_offset)
        
        # Doğum tarihi (22-58 yaş arası)
        yas = random.randint(22, 58)
        dogum = ise_giris - timedelta(days=yas*365)
        
        cinsiyet = random.choice(cinsiyetler)
        medeni = random.choices(medeni_durumlar, weights=[0.55, 0.45], k=1)[0]
        egitim = random.choices(egitim_seviyeleri, weights=egitim_agirliklari, k=1)[0]
        
        # Maaş (eğitim ve kıdem etkili)
        min_maas, max_maas = info["maas_aralik"]
        kidem_yil = (datetime(2025, 12, 31) - ise_giris).days / 365
        egitim_carpan = {"Lise": 0.7, "Ön Lisans": 0.85, "Lisans": 1.0, "Yüksek Lisans": 1.2, "Doktora": 1.4}
        
        base_maas = random.uniform(min_maas, max_maas)
        maas = round(base_maas * egitim_carpan[egitim] * (1 + kidem_yil * 0.03), 0)
        maas = min(maas, max_maas * 1.5)
        
        pozisyon = random.choice(info["pozisyonlar"])
        sehir = random.choice(sehirler)
        kaynak = random.choice(ise_alim_kaynaklari)
        
        # İşten ayrılma (toplam %20 turnover)
        aktif = random.choices(["Aktif", "Ayrıldı"], weights=[0.80, 0.20], k=1)[0]
        ayrilma_tarihi = ""
        ayrilma_nedeni = ""
        if aktif == "Ayrıldı":
            gun_sonra = random.randint(180, (datetime(2025, 12, 31) - ise_giris).days)
            ayrilma_tarihi = (ise_giris + timedelta(days=gun_sonra)).strftime("%Y-%m-%d")
            ayrilma_nedeni = random.choice(ayrilma_nedenleri[1:])
        
        # Memnuniyet ve bağlılık skorları
        memnuniyet = round(random.gauss(3.5, 0.8), 1)
        memnuniyet = max(1.0, min(5.0, memnuniyet))
        baglilik = round(random.gauss(3.3, 0.9), 1)
        baglilik = max(1.0, min(5.0, baglilik))
        
        # Ayrılanların memnuniyeti daha düşük
        if aktif == "Ayrıldı":
            memnuniyet = round(max(1.0, memnuniyet - random.uniform(0.3, 1.0)), 1)
            baglilik = round(max(1.0, baglilik - random.uniform(0.5, 1.2)), 1)
        
        # Fazla mesai saatleri (aylık)
        fazla_mesai = random.choices([0, 2, 5, 8, 12, 18, 25], 
                                     weights=[0.20, 0.20, 0.20, 0.15, 0.12, 0.08, 0.05], k=1)[0]
        
        # Uzaktan çalışma günleri (haftalık)
        uzaktan = random.choices([0, 1, 2, 3, 5], weights=[0.30, 0.15, 0.25, 0.20, 0.10], k=1)[0]
        
        # Yönetici mi?
        yonetici = "Evet" if "Müdür" in pozisyon or "Direktör" in pozisyon or "Lider" in pozisyon or "Amiri" in pozisyon else "Hayır"
        
        rows.append([
            f"C{str(calisan_id).zfill(4)}",
            f"Ad_{calisan_id}",
            f"Soyad_{calisan_id}",
            cinsiyet,
            dogum.strftime("%Y-%m-%d"),
            yas,
            medeni,
            egitim,
            dept,
            pozisyon,
            yonetici,
            sehir,
            ise_giris.strftime("%Y-%m-%d"),
            round(kidem_yil, 1),
            maas,
            kaynak,
            aktif,
            ayrilma_tarihi,
            ayrilma_nedeni,
            memnuniyet,
            baglilik,
            fazla_mesai,
            uzaktan
        ])
        
        calisan_id += 1

random.shuffle(rows)

output = "/Users/haticeerkanguney/Desktop/BI/Proje2-IK-Analizi/data/calisanlar.csv"
with open(output, 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    writer.writerow([
        "CalisanID", "Ad", "Soyad", "Cinsiyet", "DogumTarihi", "Yas",
        "MedeniDurum", "EgitimSeviyesi", "Departman", "Pozisyon", "Yonetici",
        "Sehir", "IseGirisTarihi", "KidemYil", "BrutMaas", "IseAlimKaynagi",
        "Durum", "AyrilmaTarihi", "AyrilmaNedeni",
        "MemnuniyetSkoru", "BaglilikSkoru", "AylikFazlaMesai", "HaftalikUzaktanGun"
    ])
    writer.writerows(rows)

print(f"✅ {len(rows)} çalışan kaydı oluşturuldu: {output}")

# Performans verileri
perf_rows = []
perf_id = 1
for row in rows:
    calisan_id_val = row[0]
    ise_giris = datetime.strptime(row[12], "%Y-%m-%d")
    durum = row[16]
    ayrilma = row[17]
    
    for yil in range(2020, 2026):
        degerlendirme_tarihi = datetime(yil, 12, 15)
        if ise_giris < datetime(yil, 1, 1):
            if durum == "Aktif" or (ayrilma and datetime.strptime(ayrilma, "%Y-%m-%d") > degerlendirme_tarihi):
                puan = round(random.gauss(3.5, 0.7), 1)
                puan = max(1.0, min(5.0, puan))
                
                hedef_gercekleme = round(random.gauss(85, 15), 1)
                hedef_gercekleme = max(30, min(120, hedef_gercekleme))
                
                yetkinlik = round(random.gauss(3.5, 0.6), 1)
                yetkinlik = max(1.0, min(5.0, yetkinlik))
                
                genel_degerlendirme = ["Yetersiz", "Geliştirilmeli", "Beklentiyi Karşılıyor", "Beklentinin Üstünde", "Mükemmel"]
                if puan >= 4.5: deg = "Mükemmel"
                elif puan >= 3.5: deg = "Beklentinin Üstünde"
                elif puan >= 2.5: deg = "Beklentiyi Karşılıyor"
                elif puan >= 1.5: deg = "Geliştirilmeli"
                else: deg = "Yetersiz"
                
                perf_rows.append([
                    f"P{str(perf_id).zfill(5)}",
                    calisan_id_val,
                    yil,
                    degerlendirme_tarihi.strftime("%Y-%m-%d"),
                    puan,
                    hedef_gercekleme,
                    yetkinlik,
                    deg
                ])
                perf_id += 1

output2 = "/Users/haticeerkanguney/Desktop/BI/Proje2-IK-Analizi/data/performans.csv"
with open(output2, 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    writer.writerow(["PerformansID", "CalisanID", "Yil", "DegerlendirmeTarihi", 
                     "PerformansPuani", "HedefGercekleme", "YetkinlikPuani", "GenelDegerlendirme"])
    writer.writerows(perf_rows)

print(f"✅ {len(perf_rows)} performans kaydı oluşturuldu: {output2}")

# Eğitim verileri
egitim_adlari = [
    ("Liderlik Geliştirme Programı", "Yönetim", 3, 5000),
    ("İletişim Becerileri", "Kişisel Gelişim", 2, 2000),
    ("Proje Yönetimi (PMP)", "Teknik", 5, 8000),
    ("Excel İleri Seviye", "Teknik", 2, 1500),
    ("Power BI Eğitimi", "Teknik", 3, 3000),
    ("Python Programlama", "Teknik", 4, 4000),
    ("İş Sağlığı ve Güvenliği", "Zorunlu", 1, 500),
    ("KVKK Farkındalık", "Zorunlu", 0.5, 300),
    ("Satış Teknikleri", "Satış", 2, 2500),
    ("Müşteri İlişkileri Yönetimi", "Satış", 2, 2000),
    ("Agile/Scrum Master", "Teknik", 3, 4500),
    ("Takım Çalışması", "Kişisel Gelişim", 1, 1000),
    ("Finansal Okuryazarlık", "Finans", 2, 1800),
    ("Kalite Yönetim Sistemleri", "Kalite", 2, 2500),
    ("Yabancı Dil (İngilizce)", "Kişisel Gelişim", 40, 6000),
    ("Stres Yönetimi", "Kişisel Gelişim", 1, 800),
    ("Dijital Pazarlama", "Pazarlama", 3, 3500),
    ("Siber Güvenlik Farkındalık", "Teknik", 1, 1000),
    ("Mentorluk Programı", "Yönetim", 12, 0),
    ("Six Sigma Green Belt", "Kalite", 5, 7000)
]

egitim_rows = []
egitim_id = 1
for row in rows:
    calisan_id_val = row[0]
    dept = row[8]
    durum = row[16]
    
    if durum == "Aktif":
        egitim_sayisi = random.choices([1, 2, 3, 4, 5], weights=[0.20, 0.30, 0.25, 0.15, 0.10], k=1)[0]
    else:
        egitim_sayisi = random.choices([0, 1, 2], weights=[0.30, 0.40, 0.30], k=1)[0]
    
    secilen = random.sample(egitim_adlari, min(egitim_sayisi, len(egitim_adlari)))
    
    for egitim_adi, kategori, sure, maliyet in secilen:
        yil = random.randint(2021, 2025)
        ay = random.randint(1, 12)
        tarih = datetime(yil, ay, random.randint(1, 28))
        
        tamamladi = random.choices(["Evet", "Hayır"], weights=[0.85, 0.15], k=1)[0]
        sertifika = "Evet" if tamamladi == "Evet" and random.random() > 0.3 else "Hayır"
        
        degerlendirme = round(random.gauss(4.0, 0.6), 1) if tamamladi == "Evet" else 0
        degerlendirme = max(1.0, min(5.0, degerlendirme)) if degerlendirme > 0 else 0
        
        egitim_rows.append([
            f"E{str(egitim_id).zfill(5)}",
            calisan_id_val,
            egitim_adi,
            kategori,
            tarih.strftime("%Y-%m-%d"),
            sure,
            maliyet,
            tamamladi,
            sertifika,
            degerlendirme
        ])
        egitim_id += 1

output3 = "/Users/haticeerkanguney/Desktop/BI/Proje2-IK-Analizi/data/egitimler.csv"
with open(output3, 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    writer.writerow(["EgitimID", "CalisanID", "EgitimAdi", "EgitimKategorisi", 
                     "EgitimTarihi", "SureSaat", "Maliyet", "Tamamladi", "Sertifika", "KatilimciDegerlendirme"])
    writer.writerows(egitim_rows)

print(f"✅ {len(egitim_rows)} eğitim kaydı oluşturuldu: {output3}")

# İzin verileri
izin_turleri = ["Yıllık İzin", "Hastalık İzni", "Mazeret İzni", "Evlilik İzni", "Doğum İzni", "Ölüm İzni", "Ücretsiz İzin"]
izin_rows = []
izin_id = 1

for row in rows:
    calisan_id_val = row[0]
    durum = row[16]
    
    for yil in [2024, 2025]:
        if durum == "Aktif" or (row[17] and datetime.strptime(row[17], "%Y-%m-%d").year >= yil):
            # Yıllık izin hakkı (kıdeme göre)
            kidem = float(row[13])
            yillik_hak = 14 if kidem < 5 else (20 if kidem < 10 else 26)
            
            # Yıllık izin kullanımı
            kullanilan_yillik = random.randint(int(yillik_hak * 0.4), yillik_hak)
            
            # 2-4 parçada yıllık izin
            parca_sayisi = random.randint(2, 5)
            kalan = kullanilan_yillik
            
            for j in range(parca_sayisi):
                if kalan <= 0:
                    break
                gun = min(random.randint(1, 10), kalan)
                kalan -= gun
                ay = random.randint(1, 12)
                baslangic = datetime(yil, ay, random.randint(1, 20))
                bitis = baslangic + timedelta(days=gun - 1)
                
                izin_rows.append([
                    f"I{str(izin_id).zfill(5)}",
                    calisan_id_val,
                    yil,
                    "Yıllık İzin",
                    baslangic.strftime("%Y-%m-%d"),
                    bitis.strftime("%Y-%m-%d"),
                    gun,
                    yillik_hak,
                    "Onaylandı"
                ])
                izin_id += 1
            
            # Hastalık izni (%60 olasılık)
            if random.random() < 0.60:
                gun = random.choices([1, 2, 3, 5, 10], weights=[0.35, 0.25, 0.20, 0.12, 0.08], k=1)[0]
                ay = random.randint(1, 12)
                baslangic = datetime(yil, ay, random.randint(1, 20))
                bitis = baslangic + timedelta(days=gun - 1)
                
                izin_rows.append([
                    f"I{str(izin_id).zfill(5)}",
                    calisan_id_val,
                    yil,
                    "Hastalık İzni",
                    baslangic.strftime("%Y-%m-%d"),
                    bitis.strftime("%Y-%m-%d"),
                    gun,
                    0,
                    "Onaylandı"
                ])
                izin_id += 1

output4 = "/Users/haticeerkanguney/Desktop/BI/Proje2-IK-Analizi/data/izinler.csv"
with open(output4, 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    writer.writerow(["IzinID", "CalisanID", "Yil", "IzinTuru", "BaslangicTarihi", 
                     "BitisTarihi", "GunSayisi", "YillikHak", "Durum"])
    writer.writerows(izin_rows)

print(f"✅ {len(izin_rows)} izin kaydı oluşturuldu: {output4}")
