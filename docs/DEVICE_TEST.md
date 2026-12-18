# Gerçek Cihaz Test Listesi

Bilgisayarda (`./run_tests.ps1`) doğrulanamayan, yalnız telefonda/tablette görülebilecek maddeler.
Her yayın adayında en az **bir Android telefon (çentikli)**, **bir Android tablet** ve **bir iPhone** ile geçilmeli.

**Emülatörde denenenler** (2026-12-17; Android 15, x86_64, Pixel 7 profili, Play Store'suz, imzalı release 1.0.0,
`tools/release_android.ps1 -Apk -Emulator`):
- açılış ve uyuyan kazan, laboratuvarda karıştırma, müzik döngüsü (90+ sn, karar #73);
- ebeveyn kilidi (2 sn + yazıyla toplama), Ebeveyn Alanı'nın bütün bölümleri, lisans metni;
- mağazasız cihazda "Satın al" → "Mağazaya ulaşılamadı" yazısı (çökme yok);
- geri tuşu (Ebeveyn Alanı ve Kitap → laboratuvar, uygulama kapanmaz), ekranın kararmaması (`KEEP_SCREEN_ON`);
- Türkçe ilk açılış (uygulama dili tr-TR);
- ana ekrana çıkıp dönme (kaldığı yerden sürer), arka planda kapatılan süreçle ve zorla kapatıp yeniden açılış (keşif kayıtlı);
- Android yedeğinden geri yükleme (yerel yedek taşıyıcısı; sil ve kur → keşifler, ipuçları ve dil geri gelir, karar #51);
- Android maymun testi (`adb shell monkey`, 4000 dokunuş ve sürükleme): çökme ve donma yok;
- izinler (`AD_ID` yok), hedef SDK 36, arm64 kütüphaneleri 16 KB sayfa hizalı.
- tablet profili (2026-12-18; Pixel Tablet, 2560×1600, 16:10): laboratuvar düzeni, dokunarak ve sürükleyerek karıştırma,
  kitap, ebeveyn kilidi ve tuş takımı, Ebeveyn Alanı'nda parmakla kaydırma, harita, gardırop.

Burada bulunup düzeltilenler, düzeltmeden sonra yeniden denendi:
- **Parmakla kaydırma (karar #74):** kitap ve Ebeveyn Alanı kartların ve düğmelerin üstünden kayar; düğmeden başlayan kaydırma
  düğmeye basmaz, dokunuş basar; lisans metni iki yöne kayar, seçilmez.
- **Çentik (karar #75):** Pixel 7'nin kamera deliği ve "tall" çentik taklidiyle iki yatay yönde denendi. Telefon ters
  çevrilince boşluk öbür kenara geçer, kilit düğmesi deliğin altında kalmaz.
- **Bellek (karar #77):** tablette bellek birkaç ekrandan sonra ~335 MB'ta duruyordu (emoji yazı tipinin önbellekleri).
  Düzeltmeden sonra aynı adımlarda ~163 MB, harita ve gardırop da açılınca ~171 MB; artık büyümüyor.

Aşağıdaki maddeler yine gerçek cihazda geçilmeli. Emülatör satın almayı, titreşimi ve sesi denetleyemez; çentik taklidi de
gerçek telefonun yerini tutmaz.

## Hazırlık

- [ ] Android: Play Billing eklentisi (`addons/GodotGooglePlayBilling`, 3.3.0) kurulu ve etkin. Mağaza denemesi **Android (Play)** ön ayarıyla
      (Gradle, AAB); bunun için bir kez *Proje > Android Derleme Şablonunu Yükle*. Hızlı "Android" APK ön ayarında eklenti yoktur.
- [ ] `package/unique_name` (`com.guneslabs.fokurdi`) son hâline getirildi — mağazaya yüklendikten sonra değişmez.
- [ ] Play Console'da `pack_space`, `pack_ocean`, `pack_dino`, `pack_bakery`, `pack_winter`, `pack_forest` ve `pack_all` **tek seferlik (non-consumable)** ürün olarak tanımlı; test hesabı "lisans testçisi".
- [ ] iOS: satın alma eklentisi (`ios/plugins/ios-in-app-purchase/`, StoreKit 2, karar #76) kurulu ve ön ayarda etkin ✅;
      App Store Connect'te aynı ürün kimlikleri **tek seferlik (non-consumable)**. Xcode'un konsolunda açılışta
      `requestProducts:products:` satırı ürünleri listeler (liste boşsa ürünler ya da Paid Apps sözleşmesi hazır değil).
- [ ] **Release** derlemesi (hata ayıklama derlemesi sahte mağazayı kullanır, gerçek ödeme akışını test etmez).

## Satın alma (en riskli bölüm)

- [ ] Ebeveyn Alanı > Laboratuvarlar: fiyatlar mağazadan geliyor (yerel para birimiyle). (Play: `one_time_purchase_offer_details_list[0].formatted_price`, eklenti kaynağıyla doğrulandı)
- [ ] Uzay satın al → ödeme sayfası → onay → Uzay hemen açılır, 🛸 şapka verilir.
- [ ] Ödeme sayfasında **vazgeç** → hata yazısı yok, kilit açılmaz (iOS'ta da: StoreKit 2 vazgeçmeyi ayrı bildirir).
- [ ] iOS "Satın Almak İçin Sor" (Ask to Buy, çocuk hesabı): "Ödeme onay bekliyor" yazısı çıkar, paket açılmaz;
      ebeveyn onaylayınca paket uygulama açıkken kendiliğinden açılır. Sandbox'ta zor; Xcode'daki StoreKit yapılandırma
      dosyasında *Enable Ask To Buy* ile denenebilir. Aynı dosyayla iade (*Refund*) de denenir: paket kapanır.
- [ ] "Bekleyen" ödeme (Play test kartı: *yavaş onaylanan*) → içerik açılmaz, mesaj "bekliyor"; onaylanınca uygulamaya **arka plandan dönüşte** (yeniden başlatmadan) açılır.
- [ ] Uygulamayı 10+ dakika arka planda bırak, dön → satın al düğmesi hâlâ çalışıyor (Play bağlantısı koptuysa kendiliğinden yeniden kurulur).
- [ ] Zaten sahip olunan paketle uygulamaya dönüşte harita/raf yeniden kurulmuyor (titreme, kaydırma sıfırlanması yok).
- [ ] Uygulamayı silip yeniden kur → **Satın alımları geri yükle** → Uzay geri gelir.
- [ ] Play: satın almadan 3 gün sonra iade edilmediğini kontrol et (onaylama/acknowledge çalışıyor demektir).
- [ ] İnternet kapalıyken Ebeveyn Alanı açılır, çökmez; satın al düğmesi anlaşılır bir hata verir.
- [ ] Paket satın alındıktan sonra **ikinci çocuk profilinde** de açık.
- [ ] iOS: *Ayarlar > Ekran Süresi > İçerik ve Gizlilik Sınırlamaları*'nda uygulama içi satın almayı kapat → Satın al →
      "Satın alınamadı. İnterneti ve Ekran Süresi ayarını kontrol edin." yazısı çıkar (sessiz kalmaz; StoreKit 2 hatanın
      nedenini eklentiye vermediği için iki olası neden birlikte söylenir).
- [ ] iOS: **Satın alımları geri yükle** → Apple kimliği sorulabilir → bitince "Satın alımlar kontrol edildi" yazısı çıkar.
      Soruda vazgeçince de aynı yazı çıkar, satın alınmış paketler açık kalır.
- [ ] iOS: uygulamayı silip yeniden kur, **geri yüklemeye basmadan** aç → satın alınmış paketler kendiliğinden açık
      (StoreKit 2 hakları açılışta okunur).
- [ ] iOS: uygulama açılırken krem zemin üstünde kazan görünür (Godot logosu değil); ana ekran simgesi keskin.

## Android'e özgü

- [ ] **Simge:** ana ekranda kazanın kulpları ve kabarcıkları kesilmiyor (yuvarlak ve yuvarlak-kare simge şekillerinde).
      Android 13+: *Duvar kağıdı ve stil > Temalı simgeler* açıkken Fokurdi kazan silueti görünüyor (Godot logosu değil).
- [ ] **Yedekleme:** *Ayarlar > Sistem > Yedekleme*'den yedek al → uygulamayı sil → yeniden kur (ya da yeni telefona geç) →
      keşifler ve profiller geri geliyor. (Test: `adb shell bmgr backupnow com.guneslabs.fokurdi`, sonra kaldır/kur.)

- [ ] **Geri tuşu / geri hareketi:** kitap, harita, gardırop, renk kazanı, Ebeveyn Alanı'ndan geri → laboratuvar; uygulama **kapanmaz**.
      Açık bir pencerede (keşif kartı, ipucu, ebeveyn kilidi) geri → yalnız pencere kapanır.
- [ ] Uzay Laboratuvarı'ndan kitaba git → geri → yine Uzay.
- [ ] **Çentik / kamera deliği:** telefonu iki yöne de yatay çevir; sol/sağ üst düğmeler (Harita, Gardırop, kilit) tamamen görünür ve dokunulabilir.
- [ ] Titreşim: malzeme kazana düşünce kısa, keşifte biraz uzun titreşim (Ebeveyn Alanı'nda kapatılabiliyorsa kapalıyken hiç).
- [ ] Ekran zaman aşımı: oyun açıkken ekran kararmıyor.

## iOS'a özgü

- [ ] Ana ekran çubuğu (home indicator) ve çentik rafın/düğmelerin üstünü örtmüyor.
- [ ] Sessiz anahtarı açıkken efektler susuyor mu? (Beklenen davranışı seç ve kaydet.)

## Yaşam döngüsü

- [ ] Oyunu arka plana al, 10 dk bekle, dön → Ebeveyn Alanı'ndaki "bugün oynanan" süre bu 10 dakikayı **içermez**.
- [ ] Keşif yaptıktan hemen sonra uygulamayı görev yöneticisinden kapat → yeniden aç → keşif kayıtlı.
- [ ] Gece yarısını geçen oturum: ertesi gün süre sıfırdan başlar, grafik iki güne bölünür.
- [ ] Telefon araması / bildirim gelince müzik durur, dönünce devam eder.

## Süre sınırı ve ebeveyn kilidi

- [ ] 15 dk sınır → Fokurdi uyur; uyurken hiçbir düğme oyunu açmaz; ebeveyn kilidiyle +15 dk verilebilir.
- [ ] Uyku ekranında uygulamayı arka plana alıp ertesi sabah açın → Fokurdi kendiliğinden uyanır, oyun açılır.
- [ ] Ebeveyn kilidi: 2 sn basılı tut + yazıyla sorulan toplama; 4–5 yaşındaki bir çocuk rastgele dokunarak geçememeli.

## Oyun akışı (yeni çocukla, laboratuvar başına bir kez görülür)

- [ ] Uzay'ı satın aldıktan sonra laboratuvara ilk giriş: Fokurdi "Yeni bir malzeme!" der, 🌌 ve bir Ev malzemesi rafta parlar; ikinci girişte tekrarlamaz.
- [ ] Uzay'da yeni bir keşif rafın **başındaki** Uzay öğelerinin yanına girer (en sona değil); raf oraya kayar.
- [ ] Rafın kategori düğmelerine art arda dokun: düğmeler yerinde kalır, üstteki Harita düğmesinin üstüne kaymaz.
- [ ] Uzay'ı almamış profilde kitapta Uzay sayfasına geç → geri: kilitli Uzay'a değil Ev'e döner.
- [ ] Kitapta ve Ebeveyn Alanı'nda parmakla kaydır, bir hücrenin ya da kartın üstünden başlayarak: sayfa kayar, kaydırma hücreyi
      açmaz ya da düğmeye basmaz; tek dokunuş hücreyi açar. Lisans metni de parmakla kayar, metin seçilmez (karar #74).
- [ ] Renk Kazanı'nda şişelere çok hızlı art arda dokun: kazanda en çok 9 damla olur, sipariş tutunca yıldız bir kez gelir, sonraki sipariş atlanmaz.
- [ ] Müşterinin istediği öğeyi sürükleyip hemen tekrar sürükle: yıldız ve ipucu bir kez verilir.

## Ses ve görüntü

- [ ] Müzik ilk açılışta takılma yapmıyor (kodla üretilen müzik arka planda hazırlanır); düşük segment telefonda da.
- [ ] Emoji ikonları gömülü Noto yazı tipiyle her cihazda aynı görünüyor (kutu □ yok). Eski bir tablette (Android 8–10) kitapta özellikle şunlara bak:
      🪺 Yuva ve 🫙 Şişe (sistem yazı tipinde Android 13 ister), 🦣 🦤 🛖 🫕 🪥 🪨 🪵 🪶 (Android 11 ister).
- [ ] Tablet (4:3) ve uzun telefon (20:9) düzeni: raf, kazan ve müşteri kapısı üst üste binmiyor.
- [ ] Okyanus Laboratuvarı'nın hareketli arka planı (ışık huzmeleri, sallanan yosunlar, kabarcıklar) en zayıf test cihazında da akıcı; sürüklerken takılma yok.
- [ ] Tatlı Mutfağı (fırın buharı), Kış (yağan kar) ve Sihirli Orman (ateş böcekleri) arka planları da akıcı.
- [ ] Kaydırma ve sürükleme 60 karede akıcı (karar #55); 90/120 Hz ekranlı bir cihazda da bakın. Uzun oyunda cihaz ısınmıyor; 30 dakikada pil düşüşünü not edin.
- [ ] Eski bir tablette (OpenGL ES 3, Android 8–10) görüntü bozulması yok, açılış makul sürede.
- [ ] **Bellek (karar #77):** 2–3 GB RAM'li ucuz bir tablette 10 dakika oynayın (kitap, harita, gardırop, Ebeveyn Alanı arasında
      gidip gelin), sonra başka bir uygulamaya geçip dönün: oyun baştan açılmıyor. Bilgisayara bağlıyken
      `adb shell dumpsys meminfo com.guneslabs.fokurdi` → *TOTAL PSS* sürekli büyümüyor (2560×1600 tablet emülatöründe ~170 MB).
- [ ] iOS: açılış ve görüntü normal (OpenGL ES ile çalışır, karar #55). Sorun olursa `project.godot` içinde `renderer/rendering_method.mobile="mobile"` yapıp Metal’e dönün.
- [ ] Ses seviyeleri: müzik, efektlerin ve seslendirmenin altında kalıyor.
- [ ] **Gerçek varlıklar geldikten sonra:** gerçek müzik dosyasıyla laboratuvarda 2–3 dakika bekleyin: parça bitince baştan
      çalıyor, araya uzun sessizlik girmiyor (karar #63). Seslendirme kayıtları (.ogg ya da .wav) okunuyor; kaydı olmayan söz
      cihaz sesiyle okunuyor. Çizimi olan ve olmayan öğeler kitapta ve rafta yan yana düzgün.

## Mağaza uyumu (yayından önce)

- [ ] Ağ isteği yok: `permissions/internet=false` (yalnız `vibrate` açık). AAB'deki diğer izinler yalnız Play Billing kütüphanesinden gelir:
      `com.android.vending.BILLING`, `android.permission.INTERNET` ve `ACCESS_NETWORK_STATE` (ödeme Play ile konuşur; oyun kodu ağa
      çıkmaz). **Reklam kimliği (`AD_ID`) izni yok** — Play Console'daki "Reklam kimliği" beyanında "Hayır" (2026-12-15 AAB'si incelendi). Play Console
      "Veri güvenliği" formunda: veri toplanmıyor, paylaşılmıyor; satın alma Google Play tarafından işlenir.
- [ ] Gizlilik politikası bağlantısı Ebeveyn Alanı'nda (ebeveyn kilidi arkasında) — **adres henüz yok**.
- [ ] Apple Kids kategorisi ve Google Play Aileler politikası güncel hâlleriyle tekrar okundu.
- [ ] Konsol formları (Veri güvenliği, Hedef kitle, IARC, App Privacy, yaş derecelendirmesi, inceleme notu): `docs/CONSOLE_FORMS.md`.
