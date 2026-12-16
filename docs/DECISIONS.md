# Kararlar ve spec'ten sapmalar (v0.1 prototip)

Bu prototip spec v0.1 temel alınarak, onay beklemeden yapıldı. Aşağıdaki kararların hepsi geri alınabilir;
çoğu yalnızca `data/*.csv` düzenlemesi gerektirir.

## Alınan kararlar

| # | Konu | Karar | Neden |
|---|---|---|---|
| 1 | Ekran yönü | **Yatay** (sensörlü yatay) | Spec'in önerisi; kazan + raf + müşteri kapısı yan yana sığıyor |
| 2 | İkon tekrarları | Lav 🟠 / Volkan 🌋, Toz Bulutu 🌪️, Kum 🟨, Kum Saati ⌛ | Spec'te 🌋, 🧱, 💨 ikişer kez geçiyordu; okuma bilmeyen çocuk için ikon tek ayırt edici |
| 3 | Duvar | Kaldırıldı: **Tuğla + Tuğla = Ev** | Duvar ile Tuğla aynı ikonu paylaşıyordu, ara adım gereksizdi |
| 4 | Hayat | Tek id: `life` = "Hayat Kıvılcımı" | Spec'te iki farklı adla geçiyordu |
| 5 | Kar / Buz | Yeni öğe **Soğuk** 🥶 (Rüzgâr + Rüzgâr). Su + Soğuk = Buz, Yağmur + Soğuk = Kar, Buz + Ateş = Su | "Yağmur + Rüzgâr = Kar" bilimsel olarak yanlıştı; bilgi kartı "su donunca buz olur" ile tutarlı |
| 6 | Kum | **Taş + Rüzgâr** = Kum | Bilgi kartı "rüzgâr taşları ufalar" diyordu |
| 7 | Uzay tarifleri | Roket = Metal + Yıldız, Göktaşı = Taş + Yıldız, Galaksi = Yıldız + Uzay | "(uzayda)" bağlama bağlı tarif ve 3 malzemeli tarif çözümleyicide ifade edilemiyordu |
| 8 | Deneme tarifleri | Yıldız, Roket, Göktaşı (ücretsiz malzemelerle yapılabiliyor) | Spec 6.3; Göktaşı için "Uzay" malzemesi gerekmesin diye tarifi değişti |
| 9 | Ev Laboratuvarı | **68 keşif / 69 tarif** (spec'teki 50 + Çay, Ekmek, Kurbağa, Örümcek Ağı, Kale, Uçurtma, Ada, Dağ, Çöl, Kaktüs, Deve, Civciv, Ampul, Ayna, Karlı Dağ, Minik Kazan) | Spec "60'a tamamlanacak" diyordu |
| 10 | Uzay Laboratuvarı | **45 keşif**, 2 yeni müşteri (Kâşif Köpek 🐶, Ay Tavşanı 🐇), 13 yeni sipariş + Baykuş'un 4 uzay siparişi | Spec hedefi |
| 11 | Metinler | Öğe adları ve bilgi kartları `translations.csv`'de (`item.<id>`, `fact.<id>`) | Spec'teki `fact_key` fikrinin genellemesi; yeni dil = yeni sütun |
| 12 | Sipariş "yapılabilirlik" | İstenen öğe ya biliniyor ya da bilinenlerden **en çok 2 adımda** yapılabiliyor | İlk sipariş (Yağmur) Buhar → Bulut → Yağmur yolunu gerektiriyor (spec 5.3) |
| 13 | Ödüller | Her sipariş: yıldız + **1 ipucu hakkı**. Günün ilk girişi: +1 ipucu. Başlangıç: 3 ipucu | Spec 3.4; ipucu asla satılmıyor |
| 14 | Dokunma | Raftaki öğeye **kısa dokunuş = kazana atar**; sürüklemek de çalışır | 4 yaş için sürüklemekten kolay; neredeyse yatay hareket (±14°) = rafı kaydır, daha dik hareket = sürükle; kaydırırken parmak raftan yukarı çıkarsa sürüklemeye döner |
| 15 | Sipariş teslimi | İstenen öğe kazanda yapılınca **otomatik teslim**; raftan müşteriye sürüklemek de çalışır | Küçük çocuklar "sürükleyip teslim et" adımını kaçırabiliyor |
| 16 | Renk siparişleri | Hedef renk `R2Y1` gibi damla tarifinden hesaplanıyor (spec'teki `target_rgb` yerine) | Her sipariş garanti yapılabilir; test, farklı renklerin birbirine karışmadığını kontrol ediyor |
| 17 | Renk karışımı | RYB küpü ara değerleme + beyaz/siyah oranı | Okul öncesi renk kuralları (K+S=Turuncu, S+M=Yeşil) doğru çıkıyor |
| 18 | Süre sınırı | **Günlük** toplam süre (oturum değil); ebeveyn kilidiyle +15 dk | Uygulamayı kapatıp açmak sınırı sıfırlamasın |
| 19 | Harita önizlemesi | Uzay kapısı, Ev %60'a ulaşınca "büyüğünü çağır" kartını açıyor | Spec 5.4 |
| 20 | Ebeveyn kilidi sorusu | İki sayı (3–9) toplama, sayılar yazıyla | Spec 9.1 |
| 21 | Gardırop | 8 şapka; Taç = Ev Laboratuvarı tamamlama ödülü (satılmaz), Uzay Şapkası = paket kostümü | Spec 4 / 5.2 |
| 22 | Sahne yapısı | Ekranlar `.tscn` yerine kodla kuruluyor (`scripts/ui/*Screen.gd`), giriş `scenes/Main.tscn` | Yer tutucu aşamasında hızlı yineleme; son sanatta sahnelere taşınabilir |
| 23 | Seslendirme / efekt | Efektler kodla sentezleniyor; ses dosyası eklenince otomatik onu kullanıyor | Varlık yokken de oyun sesli |
| 24 | Fiyatlar | Mock mağazada ₺49,99 / ₺149,99 **örnek** metin | Gerçek fiyatlar mağaza kademelerinden gelecek |
| 25 | Paket kimliği | `com.guneslabs.fokurdi` (yer tutucu) | `export_presets.cfg` |
| 26 | Takılma yardımı | ~50 sn hareketsizlikte Fokurdi yapılabilecek yeni bir tarifin **bir** malzemesini parlatır; bir sonrakinde ikisini. Aktif siparişe giden yol önceliklidir | Spec 14: \"küçük çocuk takılıp bırakır\" riski; ipucu hakkı harcatmaz |
| 27 | Hapşırık | Malzemeler rafa geri uçar + kısa titreşim (Ebeveyn Alanı'ndan kapatılabilir) | Spec 3.1 |
| 28 | Kayıt | Her kayıtta önceki sağlam kayıt \save.json.bak\ olur; bozuk kayıtta yedekten dönülür | Çocuğun keşifleri kaybolmasın |
| 29 | Laboratuvar bitişi | Taç + Fokurdi "Yeni bir yere gidebilir miyiz?" der ve sahip olunmayan ilk ücretli paketin "büyüğünü çağır" kartını açar | Spec 6.3 |
| 30 | Raf filtresi | Rafta 16+ öğe olunca solda yazısız kategori düğmeleri çıkar (kitaptaki ikonlar) | Ev + Uzay ~118 öğe: uzun kaydırma küçük çocuk için zor |
| 31 | Çocuk profilleri | En çok 3 profil, hayvan avatarı (isim yok: veri toplamama ilkesi). İlerleme, yıldız, ayarlar ve süre sınırı çocuğa özel; satın alımlar cihazda ortak (`device.json`). İlk profil eski `save.json` dosyasını kullanır. Yönetim Ebeveyn Alanı'nda; çocuk avatar butonuyla kendi profilini seçebilir | Spec 9.2 (v1.1) |
| 32 | Dinozor Laboratuvarı | 45 keşif (spec hedefi), 2 müşteri (Kazıcı Hamster 🐹, Meraklı Kirpi 🦔), 14 sipariş; Buzul Çağı ve "kuşlar dinozordur" bağlantıları dahil; durum `paid` (#48) | Spec 16: ilk ücretli paket Uzay mı Dinozor mu? İkisi de hazır olsun, kapalı testte karar verilsin |
| 33 | Yayında olmayan içerik | `soon` paketlerin öğe/tarif/siparişleri oyuna yüklenmez (doğrulayıcı ve varlık listesi ayrıca kapsar) | Çocuk satılmayan bir paket için "büyüğünü çağır" görmesin |
| 34 | Müzik | Gerçek müzik gelene kadar laboratuvar başına kodla üretilen sakin pentatonik döngü | Spec 8: her laboratuvara 1 döngü |
| 35 | Ebeveyn raporu | Son 7 günün keşif ve oyun süresi için iki ayrı küçük çubuk grafik | Spec 9.2 |
| 36 | Küçük cilalar | Fokurdi konuşurken ağzı oynar (müşteri replikleri hariç); Renk Kazanı'nda hedefin yanında "senin rengin" dairesi; renk şişesine dokununca renk adı seslendirilir | Okuma bilmeyen çocuk için karşılaştırma ve ses ipucu |
| 37 | Kitapta "yeni" | Keşfedilip kitapta açılmamış öğelerde parlayan 🌟; Lab'daki kitap sayacında da 🌟. Renk Kazanı'na ilk girişte el, sıradaki gereken şişeyi gösterir | Bilgi kartlarını okumaya teşvik; ilk renk siparişinde takılmasın |
| 38 | Evde Deneyin (spec 15 backlog) | Ebeveyn Alanı'nda 11 güvenli mini deney kartı (`data/experiments.csv`); çocuk ilgili öğeyi keşfedince açılır (ör. Buz → Buz Yarışı). Ateş, sıcak su, kesici alet yok; hepsi "yetişkin eşliğinde". Seslendirme gerekmez (ebeveyn okur) | Oyundaki keşfi gerçek hayata taşır; ebeveyne değer gösterir, veri toplamadan |
| 39 | Laboratuvara göre sipariş | Siparişler o an bulunulan laboratuvarın öğelerini isteyenlerden seçilir (Uzay'da Ay Tavşanı/Baykuş, Dinozor'da Hamster/Kirpi); uygun yoksa diğerleri gelir | Sahne tutarlılığı; raf zaten ortak olduğu için her sipariş her yerde yapılabilir |
| 40 | Paket laboratuvarında raf sırası | Önce paketin öğeleri, sonra o paketin tariflerinde malzeme olan Ev öğeleri (Uzay'da 18 tane: Toprak, Taş, Metal, Canlılık, Güneş...), sonra diğerleri. Hiçbir şey gizlenmez | `tools/Balance.tscn` ölçümü: rastgele deneyen çocukta Ev'in ilk 10 keşfi ~4, 10–20 arası ~25, 50+ ~360 denemede bir; Uzay'a girişte rafta 70+ Ev öğesi olduğundan ilk keşifler ~33 denemede bir (odaklı; Yıldız/Roket/Meteor Ev'de bulunmuş sayılır). Yalnız ekrandaki ilk 10 öğeyle oynayan çocukta ~14 (`-- --pack=space --shelf=10`); Ev'in başı ~4. **Tempo tasarımı için bakılmalı:** Uzay'ın başına 2–3 kolay tarif daha eklemek düşünülebilir; yeni öğesiz öneri `proposal/uzay-baslangic` onaylandı ve 2026-12-15'te main'e alındı (`docs/proposals/uzay-baslangic.md`, 33 → 27 deneme). Yeni keşfedilen paket öğesi rafın sonuna değil, paket öğelerinin hemen arkasına girer |
| 41 | Kilitli tarifte satış kartı sıklığı | Laboratuvarda kilitli bir tarife denk gelince tam ekran "büyüğünü çağır" kartı paket başına **oturumda bir kez**; sonrakilerde yalnız balon + gölge + "Bu tarif başka bir laboratuvarda!" sesi. Harita kapısına dokununca kart her zaman açılır | Spec 6.3 "ekranı kaplayan satış pop-up'ı yok". Dinozor taslağında 6 deneme-dışı tarif yalnız Ev öğesinden yapılıyor (Canlılık+Taş→Kaplumbağa, Canlılık+Çamur→Timsah, Canlılık+Kum→Kertenkele, Çamur+Göl→Bataklık, Ağaç+Rüzgâr→Yapraklar, Canlılık+Kar→Mamut): yayına girince bunlar Ev'de sık denenir |
| 42 | Aktif ama takılan çocuğa yardım | Art arda 6 hapşırıkta (yeni keşif olmadan) rafta bir malzeme parlar, 12'de iki malzeme. Önceden yardım yalnız 25 sn hiç dokunmayınca geliyordu | `tools/Balance`: Ev'de 10–20. keşifler arası ~25 deneme; durmadan deneyen çocuk hiç beklemediği için yardım almıyordu. Eşik `LabScreen.FAIL_NUDGE` |
| 43 | Paket laboratuvarına ilk giriş | Çocuk başına paket başına bir kez Fokurdi "Yeni bir malzeme! Bunu neyle karıştıralım?" der (yeni seslendirme repliği `ui.lab_intro`) ve paketin temel öğesini (🌌, 🦴) onunla yeni bir şey yapan raftaki bir malzemeyle birlikte parlatır (Uzay + Toprak, Fosil + Taş). Sipariş bu yüzden 5,5 sn sonra gelir | #40 ölçümü: çocuklar en çok yeni laboratuvarın başında takılıyor |
| 44 | Takılma yardımı ve kitap geri düğmesi | Yardım önce bulunulan laboratuvarın paketinden tarif önerir (önceden Uzay'da da Ev tarifi gösteriyordu); aynı paket içinde CSV sırası. Kitabın geri düğmesi her zaman gelinen laboratuvara döner (alınmamış paketin kitap sayfasından kilitli laboratuvara giriliyordu) | Hata düzeltmesi |
| 45 | Öğretici her ilk keşifte ilerler | Öğretici su + ateşi gösterir, ama eli izlemeden önce başka bir şey (ör. çamur) keşfeden çocukta adım 0'da kalıyordu: sipariş, günün ipucu hediyesi ve takılma yardımı hiç başlamıyordu (maymun testi buldu). Artık adım 0'daki ilk keşif ne olursa olsun "Şimdi sen dene!" ile ilerler | Hata düzeltmesi |
| 46 | Keşfin kalıcı sonuçları hemen kaydedilir | Öğretici adımı ve "laboratuvar tamamlandı" tacı keşif kartı kapandıktan sonra veriliyordu; aradaki 0,55 sn'de çocuk haritaya ya da avatarına dokunursa kayboluyordu (son keşifse taç bir daha hiç verilmezdi). Artık keşif anında kaydedilir, kutlama sonra gelir. Ayrıca tamamlama, bulunulan laboratuvara değil keşfin kendi paketine bakar: son Ev öğesi Uzay laboratuvarında bulunursa Ev tacı verilir | Hata düzeltmesi |
| 47 | Seslendirme yöntemi (spec 16) | Hedef: profesyonel kayıt (`audio/voice/<dil>/<anahtar>.ogg`). Kayıt gelene kadar, kaydı olmayan her söz cihazın metin okuma (TTS) sesiyle, biraz ince ve yavaş okunur (`Audio.voice_text`: emoji atılır, `{...}` yeri olan metin okunmaz). Cihazda o dilin sesi yoksa sessiz kalır (yanlış dilde okumaz). Ebeveyn Alanı'nda kapatılabilir ("Seslendirmesi olmayan sözleri cihazın sesiyle oku", varsayılan açık). Kayıtlar geldikçe dosya otomatik önce gelir. Deneme: `tools/VoiceCheck.tscn` | Okuma bilmeyen çocuk için oyun şu an sessizdi; Android'de Google TTS Türkçe ses içerir |
| 48 | Dinozor yayında (spec 16: ilk ücretli paket) | Uzay ve Dinozor açılışta birlikte ücretli paket (`pack_dino`); `packs.csv` durumu `paid`. İçerik tamam (45 keşif), dengelendi (soru 6), testler ve maymun testi Dinozor laboratuvarını da kapsıyor. Bu sırada bulunan hata: paketin temel öğesi (Fosil) herkese "bilinen" sayıldığı için fosil deneyi paket alınmadan Ebeveyn Alanı'nda açılıyordu; artık paket de gerekir | İki paket "Sonsuz Kazan"ı anlamlı kılar; kapalı testte hangisinin daha çok seçildiği ölçülebilir |
| 49 | Yaş bandı ve fiyatlar (spec 16) | Hedef yaş 5–8. Google Play Aileler: "5 ve altı" + "6–8"; App Store Çocuklar: "6–8". Fiyat: her paket 1,99 USD kademesi, Sonsuz Kazan 4,99 USD (iki paket varken; yeni paketler geldikçe spec'teki 6,99–9,99'a çıkarılabilir). Türkiye'de mağazanın önerdiği yerel kademe (global fiyatın TL karşılığı değil) | Okuma gerektirmeyen tasarım 5 yaşı destekler; spec 6.2 |
| 50 | Emoji yazı tipi gömüldü (soru 5) | `art/fonts/emoji.ttf` = Noto Color Emoji, bayraksız (oyunda bayrak yok), ~9,9 MB, SIL OFL 1.1; lisans metni `art/fonts/OFL.txt` (dışa aktarıma dahil) ve Ebeveyn Alanı'nda atıf satırı. Eski Android'lerde 🪺 🫙 🦣 gibi yeni emojiler artık kutu görünmez, her cihazda aynı çizim. `tools/Perf` ölçümü: ekran kurulumları kısaldı (Ev laboratuvarı ~175 → ~56 ms, kitap ~133 → ~86 ms; sistem emojisine düşmek yavaşmış) | Son çizimler gelene kadar tutarlı görünüm; APK ~10 MB büyür |
| 51 | Android'de oyun kaydı cihaz yedeğine girer | `user_data_backup/allow=true` (Godot varsayılanı kapalıydı). Çocuk telefon değiştirince ya da uygulamayı silip kurunca keşifleri kaybolmasın; satın almalar zaten mağazadan geri gelir, ilerleme gelmezdi. iOS'ta uygulama verisi zaten iCloud/cihaz yedeğine giriyor. Yedeği işletim sistemi alır, ebeveynin Google hesabında durur, bize gelmez; Play'in tanımıyla ("collect" = uygulamanın veriyi cihaz dışına göndermesi) "toplama" sayılmaması gerekir, ama Play belgeleri Android yedeklemesini açıkça anmıyor — Veri güvenliği formu doldurulurken bir kez daha bakılmalı. Gizlilik metni buna göre güncellendi. | Telefon değişiminde ilerleme kaybı küçük çocukta büyük üzüntü |
| 52 | Uygulama simgeleri platforma göre ayrıldı | `art/icon/`: Android uyarlanabilir simge için ön katman (kazan, başlatıcı maskesinin güvenli dairesine sığacak ölçekte), düz krem arka plan ve tek renkli siluet (Android 13+ temalı simge); iOS için köşesiz, **alfa kanalsız** 1024 PNG (`tools/MakeIcons.gd` SVG'den üretir; App Store alfa kanallı simgeyi reddeder, ITMS-90717). Önceden: Android'de kulplar ve kabarcıklar maskeyle kesilecekti, temalı simgede **Godot logosu** görünecekti; iOS simgesi bulanık (256'dan büyütme), köşeleri saydamdı. `test_app_icons` denetler. Son sanat gelince yalnız SVG'ler değişir. | Dışa aktarılan APK ve Xcode projesindeki simgeler tek tek açılıp bakıldı |
| 53 | Ara renk adları tarifi söyler | Renk Kazanı'nda 2+1 damlalı renkler renk çemberinin standart adlarıyla: Kırmızımsı Mor (eski "Eflatun"), Mavimsi Mor ("Menekşe"), Mavimsi Yeşil ("Camgöbeği"), Sarımsı Yeşil ("Fıstık Yeşili"); EN Red-Violet, Blue-Violet, Blue-Green, Yellow-Green. Zaten var olan Kırmızımsı/Sarımsı Turuncu ile aynı düzen. Aynı turda bilgi kartları iki dilde gözden geçirildi: dinozor dişleri cümlesi düzeltildi (ot yiyenlerin dişleri "düz" değildi), EN'de Ay kraterleri "meteor" değil "space rock" (Ay'da atmosfer yok), "T. rex" yazımı birleştirildi, Dinozor paketi açıklamasından olmayan "volkanlar" çıkarıldı. | Eflatun açık mor, camgöbeği cyan demek — renkleri yanlış adlandırıyordu; yeni adlar çocuğa hangi damlanın ağır bastığını söylüyor |
| 54 | Paket rafında başlangıç öğesinin ortakları öne | #40'taki raf sırasına bir basamak eklendi: paket öğelerinden hemen sonra, paketin başlangıç öğesiyle (Dinozor'da Fosil) doğrudan tarif veren Ev öğeleri (Taş, Kum, Çamur, Odun...). Sıra sabit; keşfe göre yeniden dizilmez (çocuğun kullandığı öğe yer değiştirmesin), hiçbir şey gizlenmez. `tools/Balance.gd` artık aynı fonksiyonu (`LabScreen.pack_shelf_order`) kullanır, ölçüm oyunla birebir. | `Balance -- --shelf=10` (rafın ilk 10 öğesiyle oynayan çocuk), ilk 10 keşif: Dinozor ~50 → ~16 deneme/keşif, Uzay 9,3 → 7,4 (Ev ~3,5). Dinozor yayına alınınca hiç ölçülmemişti; başı Uzay'dan 5 kat zordu |
| 55 | 2B için hafif çizim motoru, 60 kare sınırı | `gl_compatibility` (OpenGL ES 3 / WebGL2) ve `application/run/max_fps=60`. Oyun yalnız 2B; Vulkan tabanlı "mobile" motoru 3B içindir. Compatibility daha hızlı açılır, eski/ucuz tabletlerde daha geniş destek verir. 120 Hz ekranda saniyede 120 kare çizmek pili boşa harcar; yavaş animasyonlar için 60 yeterli. Ekran görüntüleri iki motorda aynı çıktı. iOS’ta da OpenGL ES 3 kullanılır: Apple bunu eski saydı ama iOS 26’da çalışıyor; Metal’in ilk açılıştaki shader derleme beklemesi de olmuyor. | Çocuklar uzun süre tablette oynar: pil ve ısınma önemli. Geri dönüş tek satır (`project.godot`). 90 Hz ekranda 60 kare hafif düzensiz görünebilir; cihaz testinde bakılacak. |
| 56 | Emoji yazı tipi alt kümesi | `tools/subset_emoji.py` data/, scripts/, scenes/ içinde geçen karakterleri toplar ve Noto Color Emoji’yi bunlara indirir (229 karakter; ZWJ dizileri GSUB ile korunur): 9,6 MB → 558 KB, Android APK 38,2 → 27,8 MB. Tam yazı tipi `art/fonts/source/` içinde (`.gdignore`: içe aktarılmaz, pakete girmez). `test_emoji_font_covers_content` oyundaki her emojinin alt kümede olduğunu denetler; emoji 🌈 çıkarılınca testin kırıldığı denendi. OFL alt kümeye izin verir (Reserved Font Name yok). | Daha küçük indirme ve ~9 MB daha az bellek (Godot yazı tipini bütün olarak yükler). Yeni içerik emoji eklerse araç yeniden çalıştırılır; unutulursa test kırmızı olur. ✓ ₺ ★ → gibi birkaç basit sembol tam yazı tipinde de yoktu, önceden de cihazın sistem yazı tipinden çiziliyordu. |
| 57 | Play paketinde 32-bit ARM da var | "Android (Play)" preset: `architectures/armeabi-v7a=true` + `arm64-v8a=true` (Godot varsayılanı yalnız arm64). AAB 59 MB, ama Play her cihaza yalnız kendi mimarisini indirir; indirme boyutu değişmez. Hızlı APK preset’i yalnız arm64 kalır (geliştirme). | Ucuz çocuk tabletlerinin bir kısmı hâlâ 32-bit Android çalıştırır; arm64-only paket bu cihazlarda mağazada hiç görünmez. Testle korunuyor. |

## Henüz yapılmayanlar

- IAP: Play Billing eklentisi (3.3.0) kuruldu, "Android (Play)" AAB ön ayarı eklendi; fiyat alanı eklenti kaynağına göre düzeltildi (önceki kod fiyatı hep boş gösterecekti). iOS `inappstore` eklentisi kurulmadı (Xcode/Mac gerekir). İkisi de gerçek cihazda test hesabıyla denenmedi.
- Son sanat (öğe ikonları, Fokurdi iskelet animasyonu, arka planlar), müzik, seslendirme.
- Gizlilik politikası: metin taslağı `docs/PRIVACY.md` (TR+EN); iletişim e-postası, adres ve barındırma adresi (alan adı) kullanıcıda.

## Eski açık soruların sonucu (2026-12-15)

Kullanıcı "kendi kararlarınla devam et" dedi; sorular şöyle kapandı:

1. **Soğuk** öğesi ve Duvar'ın kaldırılması: kalıyor.
2. Raftaki **dokununca kazana atma**: kalıyor (sürükleme de çalışıyor; küçük eller için kolaylık).
3. **Otomatik sipariş teslimi**: kalıyor (raftan müşteriye sürükleyerek teslim de var).
4. Spec 16: yaş bandı ve fiyatlar #49, ilk ücretli paket #48 (ikisi birlikte), seslendirme #47, yatay yön (zaten). Alan adı/marka araştırması kullanıcıda.
5. **Emoji yazı tipi**: gömüldü (#50).
6. Dinozor tarifleri: öneri dalıyla çözüldü (aşağıda), Dinozor yayında (#48).

### Öneri dalı `proposal/dino-tarifleri` (soru 6) — onaylandı, 2026-12-15'te main'e alındı

Kural: deneme öğesi olmayan bir paket öğesi yalnız Ev öğeleriyle yapılamaz (`test_pack_recipes_use_pack_item`).

| Öğe | Şimdi | Öneri | Neden |
|---|---|---|---|
| Eğrelti Otu | Filiz + Bataklık | **Fosil + Filiz** | "dinozorlardan bile eski bitki" |
| Bataklık | Çamur + Göl | **Eğrelti Otu + Göl** | eğreltiler bataklıkta yetişir |
| Timsah | Canlılık + Çamur | **Canlılık + Bataklık** | bataklık hayvanı |
| Kaplumbağa | Canlılık + Taş | **Kertenkele + Taş** | taş kabuklu sürüngen |
| Kertenkele | Canlılık + Kum | **Fosil + Kum** | |
| Mamut | Canlılık + Kar | **Fosil + Buz** | gerçek mamutlar buzda donmuş bulunur |
| Yapraklar | Ağaç + Rüzgâr | **Uzun Boyunlu Dinozor + Ağaç** | ağaç tepesinden yaprak yerdi |
| Güneş Pili (Uzay, **yayında**) | Güneş + Metal | **Uydu + Güneş** | uydular güneş piliyle çalışır; şu an Uzay'ı almamış çocuk Ev'de buna çarpıyor |

Ölçüm (`--pack=dino --unreleased --focus`, deneme/keşif): önce 35 / 118 / 591, 30. keşifte tıkanma → öneriyle 26 / 70 / 202 / 883, 45'in hepsine ulaşılıyor.
