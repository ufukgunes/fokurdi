# Yayın yol haritası

Durum (2026-12-18):
- Oyun, içerik, mağaza metinleri ve görselleri hazır.
- İmzalı Android paketi ve yükleme betikleri hazır.
- Kalan işlerin hemen hepsi mağaza hesabına giriş, ödeme ya da kimlik istiyor. Bunlar yalnız senin yapabileceğin
  adımlar; her birinin ardından ne yapacağımı da yazdım.

İşaretler:
- ✅ hazır
- 🔑 senin girişin, ödemen ya da kimliğin gerekiyor
- 🔁 erişim gelince ben yaparım
- ⏳ senin kararın

## 1. Hazır olanlar ✅

- **Oyun 1.0.0:**
  - yedi laboratuvar, yedi uygulama içi ürün (karar #70);
  - açık kaynak lisansları ekranı (karar #72);
  - bütün testler geçiyor.
- **Görsel ve ses:** 1.0 bugünkü haliyle çıkar (karar #71).
  - Emoji ve kodla çizilen Fokurdi, sentez müzik, cihazın metin okuma sesi.
  - Çizim ve kayıtlar güncellemeyle girer.
- **Android paketi:** imzalı AAB `build/android/fokurdi.aab` (~55 MB, arm64 + armv7).
  - `tools/release_android.ps1` yeniden üretir.
  - Yükleme anahtarı depoda değil: `%USERPROFILE%\Tools\fokurdi-upload.jks`, parolası yanındaki
    `fokurdi-upload-password.txt`.
  - 🔑 **İkisinin yedeğini al** (şifre yöneticisi + çevrimdışı bir kopya).
  - Play App Signing açılacağı için anahtar kaybolursa konsoldan sıfırlatılabilir, ama günler sürer.
  - Play'in güncel şartları: hedef SDK 36, arm64 kütüphaneleri 16 KB sayfa hizalı.
  - Android 16 uyumlu: geri hareketi Godot'nun `OnBackPressedCallback`'iyle gelir. Büyük ekranda yön kilidi korunur,
    çünkü uygulama oyun kategorisinde.
- **Emülatör denemesi** (Android 15, x86_64, imzalı release; telefon ve tablet profili; ayrıntı `docs/DEVICE_TEST.md` başında):
  - açılış, laboratuvar, karıştırma, uzun süre müzik, ebeveyn kilidi, Ebeveyn Alanı, lisanslar, geri tuşu, kayıt;
  - Türkçe ilk açılış, arka plana gidip dönme, yedekten geri yükleme, Android maymun testi (4000 olay);
  - mağazasız cihazda satın alma: anlaşılır hata yazısı, çökme yok;
  - dört sorun bulundu ve düzeltildi: müzik döngüsünde çökme (karar #73), parmakla kaydırma (karar #74), telefon ters
    çevrilince çentik boşluğu (karar #75), tablette emoji önbelleklerinin belleği iki katına çıkarması (karar #77).
- **Mağaza metinleri ve görselleri:**
  - `docs/STORE_LISTING.md` (TR + EN);
  - ekran görüntüsü takımları `build/store/`, öne çıkan görseller `docs/store/`;
  - `python tools/store_content.py` sınırları ve ölçüleri denetler.
- **Konsol formlarına hazır yanıtlar:** `docs/CONSOLE_FORMS.md` (ürün adları ve fiyatları, veri güvenliği, yaş,
  inceleme notu).
- **Gizlilik ve destek sayfaları:** `python tools/make_site.py --email=<adres> --date=<YYYY-AA-GG>` →
  `build/site/`.
  - Statik sayfalar, TR + EN, dış kaynak yüklemez; barındırma yeri bekliyor.
- **Yükleme betikleri:** `tools/store_play.py` (Play) ve `tools/store_appstore.py` (App Store Connect).
  - Mağaza metinleri, görseller, ürünler; Play'e AAB, Apple'a yaş derecelendirmesi ve kategori.
  - `--dry-run` ile ağa çıkmadan ne yapacaklarını gösterirler.
  - Mağazaya henüz bağlanmadılar: ilk gerçek çalıştırmada küçük düzeltmeler çıkabilir, onları ben yaparım.

## 2. Google Play 🔑

1. **Geliştirici hesabı:** bir kerelik ücret ve kimlik doğrulama.
   - Kişisel hesap 13 Kasım 2023'ten sonra açıldıysa üretimden önce **kapalı test** şartı var.
   - Bilinen kural: en az 12 test kullanıcısı, 14 gün. Güncel kuralı konsolda kontrol et.
   - Kuruluş hesabı bu şarttan muaf, ama D-U-N-S numarası ister.
2. **Uygulamayı oluştur** (API ile açılamıyor):
   - ad "Fokurdi", varsayılan dil Türkçe;
   - Oyun, Ücretsiz.
3. **İlk AAB'yi konsoldan elle yükle:**
   - *Test > Dahili test > Yeni sürüm*, dosya `build/android/fokurdi.aab`.
   - Play App Signing'i kabul et.
   - Paket adı (`com.guneslabs.fokurdi`) ilk yüklemeyle uygulamaya bağlanır; API ancak ondan sonra çalışır.
4. **Hizmet hesabı:**
   - Google Cloud'da bir hizmet hesabı aç, JSON anahtarını indir.
   - Play Console > *Kullanıcılar ve izinler*'de bu hesabı davet et. Uygulama için şu izinleri ver: sürümler, mağaza
     girişi, uygulama içi ürünler.
   - JSON dosyasını `%USERPROFILE%\Tools\` altına koy, bana adını söyle.
   - 🔁 Ben yüklerim:
     - mağaza metinleri ve görseller (TR + EN);
     - yedi ürün (ad, açıklama, fiyat; Türkiye'de mağazanın yerel kademesi);
     - dahili test sürümü.
5. **Konsol formları** (API'de yok, web arayüzünde doldurulur). Yanıtlar `docs/CONSOLE_FORMS.md`'de ✅:
   - Veri güvenliği;
   - İçerik derecelendirmesi (IARC);
   - Hedef kitle ve içerik: Aileler programı, "5 ve altı" + "6–8" (karar #49);
   - Reklam beyanı (yok) ve Uygulama erişimi.
6. **Ödeme profili:** satış için gerekli.
7. **Test kullanıcıları:**
   - Satın almayı denemek için lisans test kullanıcısı olarak kendi Google hesabın.
   - Kapalı test için 12 kişi. 7. bölümdeki ailelerle birleştirmek zamanı kısaltır.
8. **Üretime başvuru:** kapalı test şartı dolunca. 🔁 Sürüm notları ve sürüm kodu bende.

## 3. Apple 🔑

1. **Apple Developer Program:** yıllık ücretli.
2. **Uygulama kaydı** App Store Connect'te (API ile açılamıyor):
   - Bundle ID `com.guneslabs.fokurdi`;
   - birincil dil Türkçe;
   - SKU `fokurdi`.
3. **API anahtarı:**
   - Bilgisayardaki App Store Connect anahtarı (`.p8`) öteki projenin; iznin olmadan kullanmıyorum.
   - Ekip anahtarıysa bu uygulamaya da erişir: izin ver ve **Issuer ID**'yi söyle. Ya da App Manager rolüyle yeni bir
     anahtar aç.
   - 🔁 Ben yaparım:
     - yedi uygulama içi ürün (ad, açıklama, fiyat, inceleme görüntüsü);
     - mağaza metinleri ve ekran görüntüleri;
     - yaş derecelendirmesi.
4. **Paid Apps sözleşmesi**, banka ve vergi formları. Bunlar olmadan uygulama içi ürün satılamaz.
5. **App Privacy** (web arayüzünde): "Veri toplanmaz" (`docs/CONSOLE_FORMS.md` ✅).
   - Derlemedeki gizlilik bildirimi (PrivacyInfo.xcprivacy) ve mağazadaki dil listesi (Türkçe, İngilizce) hazır ✅ (karar #78).
6. **iOS derlemesi** için bir Mac gerekir.
   - Mac yoksa: GitHub Actions'ın macOS makinesi. Bunun için kodun özel bir GitHub deposuna gitmesi gerekir; ⏳ onayın.
   - Satın alma eklentisi kurulu ✅ (StoreKit 2, Godot 4.7 için hazır derlenmiş; karar #76). Mac yalnız son Xcode
     derlemesi ve imza için gerekiyor.
   - 🔁 Ben yaparım:
     - derleme ve TestFlight;
     - Team ID derleme sırasında verilir, depoya girmez.
7. **İnceleme:** not `docs/CONSOLE_FORMS.md`'de ✅. Kids kategorisi incelemesi daha sıkıdır.
   - Ebeveyn kapısı, dış bağlantı yokluğu ve veri toplamama hazır ✅.

## 4. İki mağazada da sorulanlar ⏳

- **İletişim e-postası:** gizlilik politikasına ve iki mağaza kaydına girer.
  - Kişisel adresin yerine ayrı bir adres öneririm.
  - Gelince sayfaları üretirim 🔁.
- **Gizlilik ve destek sayfalarının adresi:** kalıcı olmalı, iki mağaza kaydına girer.
  - Seçenekler: GitHub Pages (onayınla ben kurarım 🔁) ya da kendi alan adın.
- **AB tüccar beyanı (DSA):** iki mağaza da soruyor. Tüccar isen adresin ve telefonun mağazada herkese açık görünür.
- **Vergi:** Türkiye'de mobil uygulama geliştiricileri için GVK 20/B istisnası var (özel banka hesabı, stopaj).
  Koşulları bir mali müşavirle kontrol et.
- **Alan adı:** fokurdi.com ya da fokurdi.app (spec §16).
- **Marka:** TÜRKPATENT araştırması ve başvurusu (spec §16).
  - Tipik sınıflar Nice 9 (oyun yazılımı) ve 41 (eğitim/eğlence hizmetleri).
  - Bir marka vekiline danışmak iyi olur.

## 5. Satın alma denemesi (dahili test kanalı açılınca)

- 🔑 Telefonuna dahili test sürümünü Play'den kur (lisans test hesabıyla).
- Rehber: `docs/DEVICE_TEST.md` ✅. En riskli bölüm satın alma: test hesabıyla satın alma, iade, geri yükleme.
- İki gerçek mağaza arka ucu şimdiye kadar yalnız sahte istemciyle ve mağazasız emülatörde denendi.

## 6. Yayından sonra

- **Çizim, müzik, seslendirme** (karar #71): güncellemeyle girer.
  - Rehberler: `docs/ART_GUIDE.md`, `docs/RECORDING.md`, `docs/ASSET_LIST.md` ✅.
  - Dosyalar gelince 🔁: içe aktarma, `AssetList`, testler, mağaza görüntüleri.
  - ⏳ Seslendirme: kendi kayıt mı, profesyonel mi (spec §16)? Dil başına 838 kayıt; ilk 100 kayıt bile büyük fark
    yaratır.
- **Ölçüm** (spec §12): mağaza konsolları (indirme, dönüşüm, iade, puan). Oyunda analiz yok, olmayacak.
- **Pazarlama** (spec §13):
  - öğretmen ve kreş gruplarına basılabilir deney kâğıtları `docs/printables/` (TR + EN, 15 deney ✅);
  - kısa videolar (her keşif bir video);
  - ebeveyn toplulukları.
- **Yeni paketler:** önce bir `proposal/*` dalında gelir, onayınla yayına girer. Harita dokuzuncu pakete de hazır.

## 7. Ailelerle deneme (kapalı testle birleşebilir)

- Web deneme sürümü: `build/web/`. ⏳ Yayın yeri senin onayınla (itch.io gizli sayfa, Netlify ya da GitHub Pages).
  - Bağlantıyı yalnız tanıdık ailelerle paylaş: barındırma sitesi ziyaretçi kaydı tutabilir.
- Oturumlar `docs/PLAYTEST.md`'ye göre ✅. Her çocuğa ayrı profil; Ebeveyn Alanı'nın altındaki **Deneme ölçümleri**
  ekranının fotoğrafını çek.
- Sonuçları bana ver 🔁. Tarif zorluğu, ilk sipariş zamanı, öne çıkan laboratuvar ve görsel sırası değişebilir.

## Komutlar (hatırlatma)

```
./run_tests.ps1                                                          # bütün testler
./tools/release_android.ps1 -Keystore <jks> -PasswordFile <txt>          # imzalı AAB (-Apk: APK, -Emulator: + x86_64)
python tools/store_content.py                                            # mağaza metni ve görsellerinin denetimi
python tools/store_play.py --dry-run --listing --images --products       # Play'e yüklenecekleri göster (--key=<json> ile yükler)
python tools/store_appstore.py --dry-run                                 # App Store'a yüklenecekleri göster (--key=<p8> --issuer=<id>)
python tools/make_site.py --email=<adres> --date=<YYYY-AA-GG>           # gizlilik ve destek sayfaları (build/site/)
godot --headless --path . res://tools/AssetList.tscn                     # varlık ve kayıt listeleri
godot --path . res://tools/Screenshots.tscn -- --out=build/store/raw     # ekran görüntüleri (--size, --lang)
python tools/make_store_art.py                                           # öne çıkan görseller
python tools/make_printables.py                                          # basılabilir deney kâğıtları
godot --headless --path . --export-release "Web (deneme)" build/web/index.html
```
