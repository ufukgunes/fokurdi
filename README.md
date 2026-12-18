# Fokurdi

Konuşan kazan Fokurdi ile keşif oyunu (5–8 yaş, karar #49). Godot 4.7, 2D, tamamen çevrimdışı, reklamsız.
Ürün tasarımı: [Fokurdi_Spec_v0.1.md](Fokurdi_Spec_v0.1.md) · Spec'ten sapmalar ve açık sorular: [docs/DECISIONS.md](docs/DECISIONS.md)
Yayına kadar senin yapacakların, sırasıyla: [docs/LAUNCH.md](docs/LAUNCH.md) · Çizim: [docs/ART_GUIDE.md](docs/ART_GUIDE.md) (stil ve ölçüler)
Mağaza: [docs/STORE_LISTING.md](docs/STORE_LISTING.md) (metinler, görseller) · [docs/CONSOLE_FORMS.md](docs/CONSOLE_FORMS.md) (konsol formlarına hazır yanıtlar) · [docs/DEVICE_TEST.md](docs/DEVICE_TEST.md) (cihaz testi)

## Çalıştırma

Godot 4.7 ile projeyi aç ve F5'e bas. Komut satırından:

```sh
godot --path .                                   # oyunu başlat
godot --headless --path . res://tests/TestRunner.tscn   # birim testleri + içerik doğrulama
godot --headless --path . res://tests/FlowTest.tscn     # uçtan uca akış testi (oyunu otomatik oynar)
godot --headless --path . res://tests/MonkeyTest.tscn -- --seconds=60 --seed=7   # rastgele dokunuş/sürükleme; betik hatası ve tutarsızlık arar (--fresh: yeni çocuk, --owned: paketler alınmış, --lang=en, --pack=ocean: o laboratuvarda başlar ve sık döner)
godot --path . res://tools/Screenshots.tscn -- [--size=1024x768] --out=C:/klasor [--lang=en]   # tüm ekranların görüntüsü
godot --headless --path . res://tools/AssetList.tscn     # docs/ASSET_LIST.md + seslendirme metinleri (docs/voice_*.tsv)
godot --path . res://tools/Perf.tscn                     # ekran kurulum süreleri (değişiklik öncesi/sonrası karşılaştırma)
godot --headless --path . res://tools/MemProbe.tscn -- [--size=2560x1600 --no-warmer --all]   # ekran ekran bellek ve yazı tipi önbellekleri (karar #77)
godot --headless --path . res://tools/Balance.tscn [-- --pack=space --focus --shelf=10]  # tempo eğrisi: keşif başına deneme sayısı (--shelf: yalnız rafın ilk N öğesi)
godot --headless --path . -s res://tools/MakeIcons.gd   # art/icon/icon_square.svg -> alfasız iOS simgesi PNG (simge değişince)
python tools/make_store_art.py [--raw=<Screenshots çıktısı> --out=<klasör> --lang=en]   # Play öne çıkan görseli (docs/store/) ya da yazılı/rozetli mağaza görüntüleri (bkz. docs/STORE_LISTING.md)
python tools/make_printables.py   # docs/printables/: öğretmen/kreş için basılabilir etkinlik kâğıtları (TR+EN PDF, deney kartları + renk sayfası; Edge/Chrome ile)
python tools/subset_emoji.py   # yeni emoji eklenince: art/fonts/emoji.ttf yalnız oyunda geçen emojilerle yeniden üretilir (fontTools gerekir)
python tools/make_site.py --email=<adres> [--address=<adres> --date=YYYY-AA-GG | --draft]   # build/site/: gizlilik ve destek sayfaları (docs/PRIVACY.md'den, TR+EN)
python tools/store_content.py   # mağaza metinleri (STORE_LISTING.md), ürünler (CONSOLE_FORMS.md) ve görseller yüklenmeye hazır mı: sınırlar, ölçüler, sayılar
python tools/store_play.py --dry-run [--listing --images --products --bundle=build/android/fokurdi.aab]   # Play'e yükleme (--key=<hizmet hesabı JSON> ile gerçekten yükler; cryptography + requests gerekir)
python tools/store_appstore.py --dry-run [--listing --site=https://... --screenshots --age-rating --products]   # App Store Connect'e yükleme (--key=<AuthKey_XXXX.p8> --issuer=<Issuer ID> ile)
./tools/release_android.ps1 -Keystore <jks> -PasswordFile <txt> [-Apk [-Emulator]]   # imzalı AAB (Play) ya da APK (-Emulator: + x86_64)
./run_tests.ps1                                           # üç testi birden çalıştırır (maymun 30 sn, rastgele tohum; $env:MONKEY_SEED ile sabitlenir)
```

Testlerin çıkış kodu 0 ise her şey geçti. Kayıt dosyası: `user://save.json`
(Windows: `%APPDATA%\Godot\app_userdata\Fokurdi\save.json`). Testler kendi geçici kayıtlarını kullanır.

İçerik doğrulayıcı editörde de çalışır: `tools/validate_content.gd` dosyasını aç → **Dosya > Çalıştır** (Ctrl+Shift+X).

## Proje yapısı

```
data/                 İçerik tabloları (CSV) — yeni paket = yeni satırlar, kod değişmez
  items.csv           id, pack, category, icon, is_big, is_base, trial, concept
  recipes.csv         a, b, result   (sırasız eşleşme)
  orders.csv          müşteri siparişleri (min_discoveries eşiği)
  color_orders.csv    Renk Kazanı siparişleri (R2Y1 gibi damla tarifleri)
  customers.csv, packs.csv, wardrobe.csv
  translations.csv    key, tr, en — öğe adları, bilgi kartları, tüm arayüz metinleri
scripts/autoload/     GameData (CSV yükleyici), Loc, SaveManager, Settings, Store (IAP), Audio
scripts/core/         Saf oyun mantığı — UI'sız test edilebilir
  RecipeResolver      tarif çözümleme, kilit/deneme kontrolü, ulaşılabilirlik
  OrderManager        "o an yapılabilir" sipariş seçimi
  HintManager         3 kademeli ipucu
  ColorMixer          RYB boya karışımı
  ContentValidator    yayın öncesi içerik denetimi (BFS, yetim öğe, çeviri, ikon tekrarı)
scripts/ui/           Ekranlar ve bileşenler (Main yönlendirici, LabScreen, Fokurdi, Shelf, ...)
scenes/Main.tscn      Giriş sahnesi
tests/                TestRunner (birim), FlowTest (uçtan uca)
tools/                Screenshots, AssetList, Balance, Perf, MemProbe, validate_content (editör aracı); yayın betikleri:
                      release_android.ps1, make_store_art.py, make_site.py, store_content.py, store_play.py, store_appstore.py
art/, audio/          Son varlıklar buraya (aşağıya bak)
```

## Varlık (art/audio) hattı

Kod, dosya varsa onu kullanır, yoksa yer tutucuya düşer; yani varlıklar parça parça eklenebilir:

| Dosya | Ne olur |
|---|---|
| `art/items/<id>.png` (256×256) | Öğe ikonu olarak emoji yerine kullanılır |
| `art/customers/<id>.png` (512×512), `art/hats/<id>.png` (256×256) | Müşteri ve şapka emojisinin yerine geçer (id'ler `customers.csv`, `wardrobe.csv`) |
| `art/backgrounds/<tema>.png` (2560×1440) | Kodla çizilen arka planın yerine geçer, ekranı doldurur (kenarlar kırpılır). Temalar ve stil: `docs/ART_GUIDE.md` |
| `audio/sfx/<ad>.ogg` | Sentez efektin yerine geçer (`blup, mix, ding, discover, big_discover, sneeze, known, star, wrong, drop, pop, whoosh, snore, tap`) |
| `audio/music/<parça>.ogg` (.wav da olur) | `lab_home`, `lab_space`, `lab_ocean`, `lab_dino`, `lab_bakery`, `lab_winter`, `lab_forest`, `color` |
| `art/fonts/emoji.ttf` | Gömülü emoji yazı tipi: Noto Color Emoji’nin oyunda geçen emojilere indirilmiş alt kümesi (~1 MB; kaynak `art/fonts/source/`, pakete girmez; `python tools/subset_emoji.py`) (SIL OFL 1.1, lisans `art/fonts/OFL.txt`). Silinirse cihazın sistem emojisi kullanılır. Bkz. `docs/DECISIONS.md` #50, #56 |
| `audio/voice/<tr\|en>/<anahtar>.ogg` | Seslendirme (.wav da olur). Anahtar = öğe id'si (`rainbow`), bilgi kartı (`fact.rainbow`), replik (`ui.hungry`) veya sipariş (`order.o_rabbit_rain`). Kayıt rehberi ve öncelik sırası: `docs/RECORDING.md` |

## Yeni içerik ekleme

1. `items.csv`'ye satır ekle (benzersiz id ve ikon).
2. `recipes.csv`'ye en az bir tarif ekle.
3. `translations.csv`'ye `item.<id>` ve `fact.<id>` (tr + en) ekle.
4. `TestRunner`'ı çalıştır: doğrulayıcı ulaşılamayan öğe, eksik çeviri, ikon tekrarı gibi hataları yakalar.

## Dışa aktarma ve satın alma

`export_presets.cfg` dört ön ayar içerir: **Android** (hızlı cihaz denemesi için APK, Gradle'sız; Play eklentisinin yerel kütüphanesi girmez, hata ayıklama derlemesi sahte mağazayı kullanır), **Android (Play)** (mağazaya yüklenecek AAB, Gradle derlemesi, Play Billing dahil; bir kez *Proje > Android Derleme Şablonunu Yükle* gerekir), **iOS** ve **Web (deneme)** (aşağıda). `data/*.csv` dosyaları "keep" içe aktarıcısıyla
pakete ham olarak girer (`include_filter`), `tests/` ve `tools/` dışarıda kalır.

Play'e yüklenecek imzalı AAB (JDK 17 ve Android SDK yolları Editör Ayarları'nda olmalı; Android derleme şablonu kurulu):

```
./tools/release_android.ps1 -Keystore C:/yol/fokurdi-upload.jks -PasswordFile C:/yol/fokurdi-upload-password.txt
./tools/release_android.ps1 ... -Apk -Emulator     # aynı imzalı derleme APK olarak, x86_64 dahil: emülatörde çevirisiz çalışır
```

Betik anahtarı ve parolayı Godot'ya ortam değişkenleriyle verir: `export_presets.cfg`'ye ve `.godot/export_credentials.cfg`'ye
bir şey yazılmaz, anahtar dosyası da depoya girmez (yedeği ayrıca saklanır; `docs/LAUNCH.md`). Gradle daemon'suz çalışır
(daemon açık kalınca Godot derlemeden sonra kapanmıyordu). Release AAB (2026-12-17): ~55 MB, arm64 + armv7; Play Billing eklentisi,
`BILLING` izni ve faturalandırma etkinlikleri içinde. Her Play yüklemesinden önce `version/code` artırılır.

Emülatör denemesi için Play mağazasız bir x86_64 sistem görüntüsü yeterli (satın alma "mağaza kullanılamıyor" der).
`-gpu host` ile açılmalı: yazılım GPU'su (SwiftShader) Godot'nun gölgelendiricilerini çizemiyor, ekran gri kalıyor. Emülatör
`emu kill` ile değil, `adb shell reboot -p` ile kapatılmalı: sert kapanışta son yazılan kayıt dosyaları boş kalabiliyor.

iOS: Xcode projesi Windows'ta da dışa aktarılabilir, `.ipa` yalnız Mac'te derlenir; dışa aktarma için **App Store Team ID** girilmeli
(ön ayarda boş). Geçici bir kimlikle denendi (2026-12-15): `PrivacyInfo.xcprivacy` izleme yok / veri toplanmaz, yön yalnız yatay,
görünen ad "Fokurdi". Godot Info.plist'e kamera/mikrofon/fotoğraf açıklama anahtarlarını hep koyar; boş kalmasın diye ön ayarda
"kullanılmaz" cümleleri var (`test_version_in_sync` denetler). Satın alma eklentisi `ios/plugins/ios-in-app-purchase/`
altında kurulu ve ön ayarda etkin (*Plugins > IOSInAppPurchase*); dışa aktarılan Xcode projesi eklentiyi, StoreKit'i ve
Swift bağlayıcı bayraklarını içeriyor (Windows'ta denendi, 2026-12-18; karar #76).
Oyun metinleri Godot çeviri kaynağı değil (kendi tablosu), bu yüzden Godot yalnız `en.lproj` üretir; App Store'un "Diller"
satırı Türkçeyi de göstersin diye ön ayar Info.plist'e `CFBundleLocalizations = [tr, en]` ekler (*Application > Additional Plist
Content*). Yeni dil eklenirse oraya da yazılmalı (`test_version_in_sync` denetler). Gizlilik bildiriminde dosya zamanı için
yalnız C617.1, disk alanı için yalnız E174.1 seçili (karar #78).

**Web (deneme)**: mağaza kurulmadan önce oyunu tanıdık ailelere bir bağlantıyla denetmek için (karar #58). Tarayıcıda, tablette de
çalışır; ana ekrana eklenince tam ekran ve yatay açılır (PWA). Satın alma yoktur, satıştaki paketler açıktır (`playtest` özellik
etiketi; mobil ön ayarlarda olmadığını `test_playtest_build` denetler). Kayıt tarayıcıda (IndexedDB) kalır. İş parçacıksız
derleme olduğu için özel sunucu başlığı gerekmez; dosyalar her statik barındırmaya (itch.io, GitHub Pages, Netlify) olduğu gibi
yüklenebilir. Yerelde denemek için (`file://` çalışmaz):

```
godot --headless --path . --export-release "Web (deneme)" build/web/index.html
cd build/web && python -m http.server 8000      # http://localhost:8000
```

`index.wasm` 39 MB'tır, sunucu sıkıştırınca (gzip) ~10 MB iner. Dil, tarayıcının diline göre seçilir (Ebeveyn Alanı'ndan değişir).
Metin okuma (TTS) tarayıcının seslerini kullanır (Edge'de tr ve en sesleri bulundu; sesin çıktığı bir cihazda dinlenmedi). Oyun kodu ağa istek atmaz; ama barındırma sitesi ziyaretçi kaydı (IP) tutabilir,
`docs/PRIVACY.md` mağaza sürümü için yazıldı — bağlantı yalnız tanıdık ailelerle paylaşılmalı.

Kapalı test gözlemi: web deneme sürümünde (ve hata ayıklama APK'sında) Ebeveyn Alanı'nın en altında **Deneme ölçümleri** vardır
(ilk keşfe kadar süre, ilk 10 dakikadaki keşif, hapşırık, ipucu; karar #59). Her çocuk için ayrı profil açılırsa sonuçlar karışmaz;
oturum sonunda ekranın fotoğrafını çekmek yeterli. Oturum akışı, gözlem formu ve veli soruları: `docs/PLAYTEST.md`.

Sürüm numarası `project.godot` içindeki `config/version` alanındadır (Ebeveyn Alanı bunu gösterir). Yeni sürümde
`export_presets.cfg` içindeki `version/name` ve `application/short_version` da aynı yapılmalı; `test_version_in_sync`
farkı yakalar. `version/code` (Android) ve `application/version` (iOS) her yüklemede artırılır.

Satın alma `Store.gd` üzerinden, platforma göre seçilen arka uçla çalışır (`scripts/store/`):

| Ortam | Arka uç | Gereken |
|---|---|---|
| Android | `PlayBillingBackend` | [godot-google-play-billing](https://github.com/godot-sdk-integrations/godot-google-play-billing) 3.3.0 (MIT) `addons/GodotGooglePlayBilling/` altında kurulu ve etkin; yalnız **Android (Play)** ön ayarıyla (Gradle) pakete girer |
| iOS | `AppStoreBackend` | [godot_ios_plugin_iap](https://github.com/hrk4649/godot_ios_plugin_iap) 0.4.0 (MIT, StoreKit 2, Godot 4.7 için derlenmiş) `ios/plugins/ios-in-app-purchase/` altında kurulu ve iOS ön ayarında etkin; Godot sürümü değişince eklentinin o sürüme uygun yayını konur (karar #76) |
| Editör / debug | `MockBackend` | — (gerçek ödeme yok) |
| Eklentisiz release | yok | Satın alma butonları kapalı, "mağaza kullanılamıyor" yazar |

Ürün kimlikleri `data/packs.csv` içindeki `product_id` + `pack_all`. Mağaza konsollarında aynı kimliklerle
**tek seferlik (non-consumable)** ürün olarak tanımlanmalı. Play'de açılışta satın alımlar sorgulanır ve
iade edilen ürünler kapanır; onaylanmamış satın alımlar otomatik onaylanır (3 gün kuralı).
iOS'ta açılışta StoreKit 2 hakları okunur (internet gerekmez); boş liste önbelleği silmez (Apple kimliği yokken de boş gelir),
iade bildirimi ya da geri yükleme sonrası liste ise tam sayılır. Geri yükleme `AppStore.sync()` ile yapılır, yalnız düğmeyle.
Arka uçların yanıt anahtarları eklentilerin kaynağıyla (Play 3.3.0 `Utils.kt`, iOS 0.4.0 `SwiftClass.swift`) karşılaştırıldı
ve testlerde bu biçimler kullanılıyor.
⚠️ İki gerçek arka uç da sahte istemciyle test edildi, ancak gerçek cihazda test hesabıyla henüz denenmedi.