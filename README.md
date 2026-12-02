# Seyyah – Bilet Satın Alma Uygulaması

**YAZ012 – Mobil Programlama** dersi için Flutter ile geliştirilmiş otobüs, uçak, tren ve feribot bileti satın alma uygulaması.
Uygulamadaki tüm seferler, firmalar, fiyatlar ve ödeme işlemleri **örnek (mock) veridir**; herhangi bir sunucuya bağlanmaz ve gerçek ödeme almaz.

<p align="center">
  <img src="docs/screenshots/01_ana_sayfa.png" width="200" alt="Ana sayfa" />
  <img src="docs/screenshots/02_seferler.png" width="200" alt="Sefer listesi" />
  <img src="docs/screenshots/03_koltuk.png" width="200" alt="Koltuk seçimi" />
  <img src="docs/screenshots/04_bilet.png" width="200" alt="Bilet detayı" />
</p>

🎬 **Demo videosu (74 sn):** [docs/demo.mp4](docs/demo.mp4)

## Özellikler

- **4 ulaşım türü:** Otobüs, Uçak, Tren, Feribot – her biri kendi durakları (otogar, havalimanı, gar, iskele), firmaları ve koltuk düzeniyle.
- **Sefer arama:** Nereden / nereye seçimi (Türkçe karakter duyarsız arama), yer değiştirme, tarih seçimi (Bugün / Yarın / takvim), yolcu sayısı (1–5).
- **Sefer listesi:** Gün şeridiyle tarih değiştirme, sıralama (Önerilen, En ucuz, En erken, En kısa), "En ucuz" / "En hızlı" etiketleri, kalan koltuk uyarısı, yükleme animasyonu.
- **Koltuk seçimi:**
  - Otobüs 2+1, uçak 3+3 (sıra + harf), tren 2+2 / Business 2+1, feribot 2+2+2 düzeni.
  - Otobüste **yan koltuk kuralı:** yanında karşı cinsten yolcu olan koltuk seçilemez.
- **Yolcu bilgileri:** Ad soyad, e-posta ve telefon doğrulaması; tek dokunuşla demo verisi doldurma.
- **Ödeme:** Canlı güncellenen kart önizlemesi, kart no / SKT / CVV biçimlendirme ve doğrulama, indirim kodları (`SEYYAH10`, `UCUS15`, `RAYLI20`).
- **Biletlerim:** Yaklaşan / Geçmiş / İptal sekmeleri, QR kodlu bilet detayı, PNR kopyalama, bilet iptali.
- **Profil:** İstatistikler, karanlık mod, SSS ve uygulama hakkında.

## Mock veri nasıl çalışıyor?

`lib/data/trip_repository.dart`, seferleri rota + tarih + ulaşım türünden türetilen sabit bir tohum (seed) ile üretir. Bu sayede aynı arama her seferinde aynı sonuçları verir; uygulama gerçek bir API'ye bağlıymış gibi tutarlı davranır. Süreler şehirler arası kuş uçuşu mesafeden, fiyatlar ise mesafe ve ulaşım türüne göre hesaplanır. Ağ gecikmesi `Future.delayed` ile taklit edilir.

Şehirler, duraklar, firmalar ve kampanyalar `lib/data/mock_data.dart` dosyasındadır. **Tüm firmalar hayalidir.**

## Proje yapısı

```
lib/
├── main.dart                 # Uygulama girişi, tema ve yerelleştirme
├── data/                     # Mock veri ve sefer üretici
├── models/                   # Sefer, bilet, koltuk düzeni, kampanya...
├── state/app_state.dart      # Biletler, tema ve sekme durumu (Provider)
├── screens/
│   ├── search/               # Ana sayfa ve şehir seçici
│   ├── results/              # Sefer listesi
│   ├── seats/                # Koltuk planı ve seçimi
│   ├── booking/              # Yolcu, ödeme ve başarı ekranları
│   ├── tickets/              # Biletlerim ve bilet detayı
│   └── profile/              # Profil
├── theme/                    # Material 3 tema (açık / koyu)
├── utils/                    # Biçimlendiriciler
└── widgets/                  # Ortak bileşenler
test/                         # Birim ve widget testleri
```

## Kullanılan teknolojiler

| | |
|---|---|
| Flutter | 3.50 (Dart 3.14), Material 3 (`material_ui`) |
| Durum yönetimi | `provider` |
| Tarih / para biçimi | `intl` (tr_TR) |
| QR kod | `qr_flutter` |

## Çalıştırma

Gereksinimler: Flutter SDK, iOS için Xcode, Android için Android Studio.

```bash
flutter pub get
flutter run            # bağlı cihaz / açık simülatör üzerinde çalıştırır
```

- **iOS (Xcode):** `ios/Runner.xcworkspace` dosyasını Xcode ile açıp bir iPhone simülatörü seçerek ▶︎ ile çalıştırın.
- **Android (Android Studio):** Projeyi Android Studio ile açın, bir emülatör seçip ▶︎ ile çalıştırın.

## Testler

```bash
flutter test
```

Sefer üretiminin tutarlılığı, koltuk düzenleri, otobüs yan koltuk kuralı, indirim kodları, biçimlendiriciler ve temel ekran akışları test edilmektedir.

## Uygulama ikonu

İkon, `tool/app_icon_test.dart` içinde kodla çizilir (`flutter test tool/app_icon_test.dart` → `assets/icon/app_icon.png`).
