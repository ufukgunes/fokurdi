# Yayın yol haritası: yalnız senin yapabileceklerin

Kod tarafında MVP tamam: spec §11'deki her özellik var, testler geçiyor.

- Bu belge, yayına kadar **benim yapamayacağım** işleri sırasıyla toplar: hesaplar, para, hukuk, insanlarla
  yapılan işler, cihazlar.
- Her maddenin ayrıntısı başka bir belgede; burada yalnız sıra ve bağlantı var.
- İşaretler:
  - ✅ kod ya da belge hazır
  - ⏳ sende
  - 🔁 sonuca göre bende küçük bir iş çıkar

## 1. Hemen verilebilecek kararlar

- [ ] ⏳ **Yeni paket önerileri**, her biri ayrı bir dalda; ayrı ayrı ya da birlikte onaylanabilir. Onay gelirse
  Okyanus'taki gibi yayına alırım 🔁.
  - Tatlı Mutfağı: `proposal/tatli-mutfagi`, belge `docs/proposals/tatli-mutfagi.md`.
  - Kış Laboratuvarı: `proposal/kis-laboratuvari`, belge `docs/proposals/kis-laboratuvari.md`.
  - Sihirli Orman: `proposal/sihirli-orman`, belge `docs/proposals/sihirli-orman.md`.
  - Fiyat sorusu belgelerde: Sonsuz Kazan dört paketle 5,99, beş paketle 6,99, altı paketle 7,99 USD önerisi.
  - Üçü birlikte de denendi: 3723 test, akış ve maymun testi geçti.
    - Kitap başlığı (yedi laboratuvar) ve dolap (13 şapka) taşıyordu; ana dalda düzeltildi.
    - Harita da dokuzuncu pakete hazır: kapılar sığmazsa küçülür.
    - Emoji yazı tipi üçüyle yaklaşık 1 MB olur (bugün 714 KB).
  - Her öneri dil başına 106 yeni seslendirme kaydı getirir (üçüyle 520'den 838'e).
- [ ] ⏳ **Seslendirme:** kendi kayıt mı, profesyonel mi? Spec §16 açık kararı. Rehber: `docs/RECORDING.md`.
  - Dil başına 520 kayıt; onaylanan her yeni paket 106 kayıt ekler.
  - Öncelik sırası belgede; ilk 100 kayıt bile büyük fark yaratır.
- [ ] ⏳ **Çizim:** kim çizecek (kendin, sipariş, üretken araç + temizlik)?
  - Ölçüler ve stil: `docs/ART_GUIDE.md` ✅
  - Teslim listesi: `docs/ASSET_LIST.md` ✅

## 2. Kapalı test (mağazadan önce, 5–10 çocuk)

- [ ] ⏳ Web deneme sürümünü bir yere koy (itch.io gizli sayfa, Netlify ya da GitHub Pages).
  - Derleme komutu README'de ✅. `build/web/` içindeki dosyalar olduğu gibi yüklenir.
  - Bağlantıyı yalnız tanıdık ailelerle paylaş: barındırma sitesi ziyaretçi kaydı tutabilir.
- [ ] ⏳ Oturumları `docs/PLAYTEST.md`'ye göre yap ✅.
  - Her çocuğa ayrı profil aç.
  - Ebeveyn Alanı'nın altındaki **Deneme ölçümleri** ekranının fotoğrafını çek.
- [ ] ⏳ Sonuçları bana ver 🔁. Bunlar değişebilir:
  - tarif zorluğu
  - ilk sipariş zamanı
  - üç kapıdan (Uzay, Okyanus, Dinozor) hangisinin öne çıkacağı
  - mağaza görsellerinin sırası

## 3. Hesaplar, hukuk, adres

- [ ] ⏳ **Google Play geliştirici hesabı:** bir kerelik ücret var.
  - Kişisel hesaplarda üretim yayınından önce bir **kapalı test** şartı var. Bilinen kural: en az 12 test kullanıcısı,
    14 gün; güncel kuralı konsolda kontrol et.
  - Kuruluş hesabı bu şarttan muaf ama D-U-N-S numarası ister.
  - Kapalı testi 2. adımdaki ailelerle birleştirmek zamanı kısaltır.
- [ ] ⏳ **Apple Developer Program:** yıllık ücretli. iOS derlemesi için bir **Mac** gerekir.
- [ ] ⏳ **Alan adı:** fokurdi.com ya da fokurdi.app (spec §16).
- [ ] ⏳ **Marka:** TÜRKPATENT araştırması ve başvurusu (spec §16).
  - Oyun yazılımı ve eğitim/eğlence hizmetleri sınıfları (Nice 9 ve 41) tipik seçim.
  - Bir marka vekiline danışmak iyi olur.
- [ ] ⏳ **Gizlilik politikası:** `docs/PRIVACY.md` ✅
  - Yer tutucuları doldur: iletişim e-postası, adres, yürürlük tarihi.
  - Kalıcı bir adreste yayımla (alan adı). Bu adres iki mağaza kaydına girer.
  - Oyunun içindeki gizlilik metni ebeveyn kilidinin arkasında, bağlantısız ✅.
- [ ] ⏳ **Ödeme ve vergi:**
  - Play Console'da ödeme profili.
  - App Store Connect'te Paid Apps sözleşmesi, banka ve vergi formları. Bunlar olmadan uygulama içi ürün satılamaz.
  - Türkiye'de mobil uygulama geliştiricileri için GVK 20/B istisnası var (özel banka hesabı, stopaj). Koşulları bir
    mali müşavirle kontrol et.

## 4. Varlıklar

- [ ] ⏳ **Çizimler:** `docs/ART_GUIDE.md` ✅
  - Dosyalar `art/items/`, `art/customers/`, `art/hats/`, `art/backgrounds/` klasörlerine konunca oyun onları
    kullanır ✅.
  - Fokurdi'nin son çizimi gelince onu bağlarım 🔁.
- [ ] ⏳ **Seslendirme:** `docs/RECORDING.md`, kayıt listeleri `docs/voice_tr.tsv` ve `docs/voice_en.tsv` ✅.
  - Dosyalar `audio/voice/<dil>/` altına konur.
- [ ] ⏳ **Müzik ve efektler:** şimdi oyun içinde sentezleniyor (yer tutucu).
  - Dosya adları README'deki "Varlık hattı" tablosunda ✅.
  - Lisans: ticari kullanım ve çocuk uygulaması izni olmalı.
- [ ] Her teslimden sonra 🔁: içe aktarma, `AssetList`, testler, görüntüler (ART_GUIDE.md "Teslimden sonra").

## 5. Mağaza kurulumu

- [ ] ⏳ **Ürünler:** iki mağazada da aynı kimliklerle **tek seferlik (non-consumable)** ürün olarak açılır.
  - `pack_space`, `pack_ocean`, `pack_dino`, `pack_all` (Sonsuz Kazan).
  - Fiyatlar karar #49'da: paket 1,99 USD kademesi, Sonsuz Kazan 4,99 USD.
  - Türkiye'de mağazanın önerdiği yerel kademe kullanılır.
- [ ] ⏳ **Mağaza metinleri:** `docs/STORE_LISTING.md` ✅ (TR + EN, karakter sınırları denetlendi).
- [ ] ⏳ **Görseller:**
  - Öne çıkan görsel: `docs/store/feature_graphic_{tr,en}.png` ✅
  - Ekran görüntüsü takımları: `build/store/` ✅ (aşağıdaki komutla yeniden üretilir).
  - Son çizimler gelince ikisi de yeniden üretilir 🔁.
- [ ] ⏳ **Konsol formları:** Veri güvenliği, Hedef kitle, IARC, App Privacy, yaş derecelendirmesi, inceleme notu.
  Hazır yanıtlar: `docs/CONSOLE_FORMS.md` ✅.
- [ ] ⏳ **Kategori:** Play'de Aileler programı ("5 ve altı" + "6–8"), App Store'da Kids 6–8 (karar #49).

## 6. Derleme ve gerçek cihaz testi

- [ ] ⏳ **Sürüm numarası:** yayından önce `1.0.0`.
  - `project.godot` ve `export_presets.cfg`'de aynı olmalı; test farkı yakalar ✅. İstersen ben yaparım 🔁.
- [ ] ⏳ **Android:**
  - Yükleme anahtarı (keystore) oluştur; yedeğini ayrı bir yerde sakla.
  - **Android (Play)** ön ayarıyla AAB derle (komut README'de ✅).
  - Play Console'da önce dahili test kanalına yükle.
- [ ] ⏳ **iOS** (Mac'te):
  - `godot-ios-plugins` içindeki `inappstore` eklentisini Godot 4.7'ye göre derleyip kur.
  - Dışa aktarma penceresinde App Store Team ID'yi gir; depoya girmemeli.
  - Xcode ile TestFlight'a yükle.
- [ ] ⏳ **Cihaz testi:** `docs/DEVICE_TEST.md` ✅.
  - En riskli bölüm satın alma: test hesabıyla satın alma, iade, geri yükleme.
  - İki gerçek mağaza arka ucu yalnız sahte istemciyle test edildi.

## 7. Yayın

- [ ] ⏳ Play: kapalı test şartı (3. adım) dolunca üretime başvuru.
- [ ] ⏳ App Store: inceleme notu `CONSOLE_FORMS.md`'de ✅. Kids kategorisi incelemesi daha sıkıdır.
  - Ebeveyn kapısı, dış bağlantı yokluğu ve veri toplamama hazır ✅.
- [ ] ⏳ Fiyatları ve ülkeleri son kez kontrol et.

## 8. Yayından sonra

- [ ] ⏳ **Ölçüm** (spec §12): mağaza konsolları (indirme, dönüşüm, iade, puan). Oyunda analiz yok, olmayacak.
- [ ] ⏳ **Pazarlama** (spec §13):
  - Öğretmen ve kreş gruplarına basılabilir deney kâğıtları: `docs/printables/`, TR + EN, 12 deney ✅.
  - Kısa videolar: her keşif bir video.
  - Ebeveyn toplulukları.
- [ ] ⏳ **Yeni paketler:** Tatlı Mutfağı, Kış ve Sihirli Orman (öneriler hazır, 1. adım).
  - Her biri önce bir `proposal/*` dalında gelir, onayınla yayına girer.

## Komutlar (hatırlatma)

```
./run_tests.ps1                                                          # bütün testler
godot --headless --path . res://tools/AssetList.tscn                     # varlık ve kayıt listeleri
godot --path . res://tools/Screenshots.tscn -- --out=build/store/raw     # ekran görüntüleri (--size, --lang)
python tools/make_store_art.py                                           # öne çıkan görseller
python tools/make_printables.py                                          # basılabilir deney kâğıtları
godot --headless --path . --export-release "Web (deneme)" build/web/index.html
```
