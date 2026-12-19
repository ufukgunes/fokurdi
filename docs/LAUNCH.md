# Yayın yol haritası

Durum (2026-12-19):
- Oyun, içerik, mağaza metinleri ve görselleri hazır.
- **Google Play:** uygulama kaydı, mağaza sayfası, ürünler ve bütün formlar tamam. Kapalı test (Alpha) incelemeden
  geçti ve yayında (2026-12-18). Eksik: kapalı test için 12 kişi.
- **App Store:** uygulama kaydı, mağaza sayfası, ürünler, yaş derecelendirmesi, gizlilik, fiyat ve ülkeler tamam.
  1.0.0 (derleme 3) yedi ürünle birlikte **incelemede** (2026-12-19 gönderildi). Eksik: AB tüccar beyanı.
- Kalan adımların çoğu senin hesabın, ödemen ya da kimliğinle ilgili (🔑). Her birinin ardından ne yapacağım yazılı.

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
  - Statik sayfalar, TR + EN, dış kaynak yüklemez. Yayında: https://ufukgunes.github.io/fokurdi-site/
- **Yükleme betikleri:** `tools/store_play.py` (Play) ve `tools/store_appstore.py` (App Store Connect).
  - Mağaza metinleri, görseller, ürünler; Play'e AAB, Apple'a yaş derecelendirmesi ve kategori.
  - `--dry-run` ile ağa çıkmadan ne yapacaklarını gösterirler.
  - İki mağazada da gerçek hesapla çalıştırıldı (2026-12-18).

## 2. Google Play

Yapılanlar ✅:
- **Kayıt:** "Fokurdi: Karıştır ve Keşfet", Oyun > Eğitici, ücretsiz, varsayılan dil Türkçe.
- **Yükleme:** hizmet hesabı `%USERPROFILE%\Tools\fokurdi-play-service-account.json`. Mağaza metinleri ve
  görseller (TR + EN) ile yedi ürün `tools/store_play.py` ile yüklendi.
- **Formlar:**
  - Uygulama erişimi: inceleme ekibi için promosyon kodu (Sonsuz Kazan). Kodlar
    `%USERPROFILE%\Tools\fokurdi-play-review-promo-codes.csv`, 2027-12-17'ye kadar geçerli.
  - İçerik derecelendirmesi: PEGI 3, ESRB Everyone, USK 0, IARC 3+. Brezilya (ClassInd) yalnız uygulama içi satın
    alma yüzünden 14+ verdi; bırakıldı (karar #79).
  - Hedef kitle "5 ve altı" + "6–8", Öğretmen Onaylı başvurusu açık.
  - Veri güvenliği: veri toplanmıyor. Reklam kimliği, devlet, finans ve sağlık: yok. Tüccar: evet.
- **Dahili test:** liste "Fokurdi geliştirici" (genel adres).
- **Kapalı test (Alpha):** 178 ülke. Sürüm 1 (1.0.0) incelemeden geçti, **yayında** (2026-12-18).
- Play "Google Play Games on PC" form faktörünü kendisi açtı; açık bırakıldı.

Kalanlar:
1. 🔑 **Kapalı test için 12 kişi:** e-posta adreslerini ver, listeye ben eklerim 🔁. 14 gün dolunca üretime
   başvuru 🔁.
2. 🔑 Satın alma denemesi: 5. bölüm.

Not: açıklamadaki satır kaydırmalarını birleştiren metin 2026-12-18'de yeniden yüklendi (kısa inceleme).

## 3. Apple

Yapılanlar ✅:
- **Sözleşmeler:** Paid Apps, banka hesabı, vergi formları etkin.
- **Kayıt:** Bundle ID `com.guneslabs.fokurdi` (In-App Purchase açık), uygulama kaydı, SKU `fokurdi`, birincil dil
  Türkçe.
- **API anahtarı:** "Fokurdi CI", Admin rolü (bulut dağıtım sertifikası için gerekli), dosya
  `%USERPROFILE%\Tools\AuthKey_<Key ID>.p8`. Issuer ID ve Team ID depoda değil.
- **`tools/store_appstore.py` ile:**
  - mağaza metinleri (TR + EN; açıklamadaki emojiler Apple için atılır), gizlilik ve destek adresleri;
  - 36 ekran görüntüsü;
  - yaş derecelendirmesi: 4+, Kids 6–8;
  - yedi ürün (Non-Consumable; 1,99 / Sonsuz Kazan 7,99 USD).
- **Web arayüzünde:**
  - App Privacy: "Data Not Collected", yayımlandı;
  - fiyat 0 USD;
  - 174 ülke: Çin hariç (ICP kaydı ve ek beyanlar istiyor; karar #79);
  - içerik hakları: açık lisanslı üçüncü taraf içerik var, haklar tamam (yazı tipleri, emoji).
- **iOS derleme iş akışı:** `.github/workflows/ios.yml` (depo 2026-12-19'dan beri açık, macOS dakikaları ücretsiz; karar #80).
  - Godot 4.7.2 + iOS şablonu, imzasız Xcode arşivi, dışa aktarımda bulut imzası, TestFlight'a yükleme.
  - Derleme numarası iş akışının çalışma sayısı. Derleme 3 yüklendi ve işlendi (VALID, şifreleme muaf).
  - Yeni derleme: `gh workflow run ios.yml -R ufukgunes/fokurdi -f upload=true`.
  - Gizli değerler depo ayarlarında: `ASC_KEY_P8`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `APPLE_TEAM_ID`.

Kalanlar:
1. ✅ **Derleme:** depo açıldı, derleme 3 TestFlight'ta.
2. ✅ **İnceleme iletişim bilgileri:** ad, telefon, e-posta ve inceleme notu App Store'a yazıldı.
3. 🔑 **AB tüccar beyanı (DSA), ertelendi:** Business sayfasında "Complete Compliance Requirements" → "I'm a
   trader". Form dolu gönderiliyor; guneslabs.dev@gmail.com'a gelen e-posta kodu iki kez Apple'ın genel hatasıyla
   reddedildi. Kodu Edge'deki kutulara elle yazmak gerekiyor (ardından büyük olasılıkla SMS kodu). Uygulama içi
   satış olduğu için tüccar sayılırsın; beyan yoksa uygulama AB'de satışa çıkmaz, diğer ülkeleri engellemez.
4. ✅ **İncelemeye gönderildi (2026-12-19):** 1.0.0 (derleme 3) ve yedi ürün aynı gönderimde, durum "Waiting for
   Review" (Apple 48 saate kadar diyor). Yayın türü "elle": iOS sürümü henüz gerçek iPhone'da açılmadı, onaydan
   sonra yayın anı senin. Not: ilk ürünler API'yle sürüme eklenemiyor (`FIRST_NON_CONSUMABLE_MUST_BE_SUBMITTED_ON_VERSION`);
   her ürünün sayfasında "Add for Review" > mevcut taslak seçilir, sürüm taslağa en son eklenir.
5. 🔁 Onay gelince: istersen önce TestFlight'tan iPhone'unda dene, sonra yayına alırım (sürüm sayfasında
   "Release This Version" ya da API). Ret gelirse nedenini düzeltip yeni derlemeyle yeniden gönderirim.

## 4. Açık kalan kararlar ⏳

- **İletişim adresi:** guneslabs.dev@gmail.com ✅. Site: https://ufukgunes.github.io/fokurdi-site/ ✅
  (gizlilik + destek, TR + EN).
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
gh workflow run ios.yml                                                  # iOS derlemesi ve TestFlight (GitHub Actions)
python tools/make_site.py --email=<adres> --date=<YYYY-AA-GG>           # gizlilik ve destek sayfaları (build/site/)
godot --headless --path . res://tools/AssetList.tscn                     # varlık ve kayıt listeleri
godot --path . res://tools/Screenshots.tscn -- --out=build/store/raw     # ekran görüntüleri (--size, --lang)
python tools/make_store_art.py                                           # öne çıkan görseller
python tools/make_printables.py                                          # basılabilir deney kâğıtları
godot --headless --path . --export-release "Web (deneme)" build/web/index.html
```
