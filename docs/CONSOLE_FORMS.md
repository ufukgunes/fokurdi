# Mağaza Konsolu Formları — hazır yanıtlar (taslak)

Play Console "Uygulama içeriği" ve App Store Connect sorularına önerilen yanıtlar. Kaynak: kodun kendisi
(izinler, ağ kullanımı) ve `docs/DECISIONS.md`. Yanıtların doğruluğundan geliştirici sorumludur: formu doldururken
soruların güncel metnini okuyun, bir şey bu belgeyle çelişirse formu esas alın ve bu belgeyi düzeltin.

Oyunun veriyle ilgili gerçekleri (yanıtların dayanağı):
- Hesap, giriş, reklam, analiz/çökme SDK'sı yok. Oyun kodu ağa hiç çıkmaz.
- Kayıt yalnız cihazda (`user://`). Android'de cihaz yedeğine, iOS'ta iCloud yedeğine girer (kullanıcının hesabında kalır, bize gelmez; karar #51).
- Satın alma: Android'de Google Play Billing, iOS'ta StoreKit. Ödeme ekranını ve ödeme bilgisini mağaza yürütür; oyun yalnız
  "hangi paketler alınmış" listesini cihazda okur, hiçbir yere göndermez.
- İzinler (AAB, 2026-12-15): `INTERNET`, `ACCESS_NETWORK_STATE`, `BILLING` (üçü de Billing kütüphanesinden), `VIBRATE`. `AD_ID` yok.

---

## Google Play Console → Uygulama içeriği

| Bölüm | Önerilen yanıt |
|---|---|
| Gizlilik politikası | `docs/PRIVACY.md` yayımlandığı adres (**henüz yok**; alan adı kullanıcıda) |
| Reklamlar | Uygulamada reklam **yok** |
| Uygulama erişimi | "Tüm işlevler özel erişim olmadan kullanılabilir". Ebeveyn Alanı bir giriş değil, bir ebeveyn kapısıdır; yine de inceleme notu ekleyin: *"Parent area: press and hold the lock button (top right) for 2 seconds, then answer the simple addition question written in words."* |
| İçerik derecelendirmesi | Aşağıdaki IARC anketi |
| Hedef kitle ve içerik | Yaş grupları: **5 ve altı**, **6–8** (karar #49). Çocuklara hitap ediyor: evet. Aileler politikasına uyar. |
| Haber uygulaması | Hayır |
| Devlet uygulaması | Hayır |
| Finansal özellikler | Yok |
| Sağlık | Yok |
| Reklam kimliği | Hayır (manifest'te `AD_ID` izni yok) |
| Veri güvenliği | Aşağıda |

### Veri güvenliği formu

Google'ın tanımı: "toplama", verinin **uygulamadan cihaz dışına gönderilmesi**dir; yalnız cihazda işlenen veri beyan edilmez.

Önerilen yanıt: **"Uygulamanız, gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu?" → Hayır.**
- Oyun kodu ağ isteği yapmaz. Kayıt cihazda kalır.
- Billing kütüphanesi, cihazdaki Play Store uygulamasıyla konuşur. Ödemeyi ve ödeme bilgisini Google Play yürütür;
  oyun yalnız sahip olunan paketlerin listesini cihazda okur.
- Yardım sayfasının Billing'e özel bölümünü tam doğrulayamadım. Formda "satın alma geçmişi" için ayrıca bir uyarı
  çıkarsa ihtiyatlı seçenek şudur: *Finansal bilgi → Satın alma geçmişi: toplanıyor, paylaşılmıyor, isteğe bağlı değil,
  amaç "Uygulama işlevselliği", şifreli aktarılıyor*. Hangisini seçeceğinize siz karar verin; karar #51'in notuyla birlikte değerlendirin.
- Güvenlik uygulamaları: "Veri aktarımda şifrelenir" sorusu toplama yoksa sorulmaz. "Aileler Politikası'na uymayı taahhüt eder"
  rozeti için Hedef kitle bölümünü tamamlayın.

### IARC içerik derecelendirmesi anketi

Kategori: **Oyun**. Beklenen sonuç: PEGI 3, ESRB Everyone, USK 0, IARC 3+.

| Konu | Yanıt | Not |
|---|---|---|
| Şiddet | Hayır | Dinozorlar sevimli emoji çizimi; kimse zarar görmez |
| Korku | Hayır | Masal öğeleri (büyücü, trol, süpürge, anka kuşu) sevimli emoji çizimi; korkutucu sahne yok |
| Cinsellik, çıplaklık | Hayır | |
| Küfür, kaba dil | Hayır | |
| Uyuşturucu, alkol, tütün | Hayır | Oyunda içki yok; "iksir" renk değiştiren zerdeçal suyu deneyi |
| Kumar, şans oyunu | Hayır | Şans kutusu, sanal para yok |
| Kullanıcılar arası etkileşim, sohbet | Hayır | |
| Konum paylaşımı | Hayır | |
| Kişisel bilgi paylaşımı | Hayır | |
| Dijital ürün satın alma | **Evet** | Tek seferlik paketler, ebeveyn kapısının arkasında |
| Kısıtlamasız internet erişimi (tarayıcı vb.) | Hayır | |

---

## App Store Connect

| Bölüm | Önerilen yanıt |
|---|---|
| Kategori | Birincil: Eğitim; **Kids → 6–8** (Apple tek yaş bandı seçtirir; karar #49) |
| Uygulama gizliliği | **Veri toplanmıyor** ("Data Not Collected"). StoreKit satın almasını Apple yürütür; oyun bir şey göndermez. |
| Gizlilik manifesti | `PrivacyInfo.xcprivacy` dışa aktarımda üretiliyor; izleme yok (iOS denemesinde doğrulandı) |
| Yaş derecelendirmesi | Tüm içerik soruları "Yok"; uygulama içi satın alma: **Evet**; kısıtlamasız web erişimi: Hayır; 2026'da eklenen sosyal medya, konum paylaşımı, flört soruları: Hayır. Sonuç: 4+ (Brezilya L, Kore ALL, Vietnam 00+) |
| İçerik hakları | Üçüncü taraf içerik var ve haklar tamam (OFL yazı tipleri, Noto emoji) |
| Ülkeler | Çin hariç hepsi (174) |
| Made for Kids | Evet. Dış bağlantı yok; satın alma ve gizlilik bağlantısı ebeveyn kapısının arkasında. |
| İhracat uyumluluğu (şifreleme) | Muaf: oyun kendisi şifreleme kullanmaz; yalnız Apple'ın StoreKit'i. `ITSAppUsesNonExemptEncryption = false` Godot şablonuyla Info.plist’e zaten giriyor (2026-12-16 iOS dışa aktarımında görüldü); yükleme sonrası soru gelirse "Hayır, muaf" deyin. |
| İnceleme bilgileri | Hesap gerekmez; e-posta guneslabs.dev@gmail.com; ad ve telefon yalnız `store_appstore.py --review` komut satırından (depoda durmaz) |
| İnceleme notu | *"No account needed. Parent area (purchases, settings, privacy policy): press and hold the lock button for 2 seconds, then answer the addition question written in words. Packs can be tested with sandbox accounts."* |

## Uygulama içi ürünler (iki konsolda aynı)

Yedi ürün, hepsi **tek seferlik**: Play'de tek seferlik ürün (oyun satın almayı onaylar, hiç tüketmez), App Store'da
**Non-Consumable**. Kimlikler koddakiyle birebir aynı olmalı (`data/packs.csv`, Sonsuz Kazan `pack_all`). Adlar
oyunda Ebeveyn Alanı'ndaki adlarla aynı. Metinler Apple sınırına göre yazıldı (ad en çok 30, açıklama en çok 45
karakter); Play'in alanları daha geniş, aynı metin kullanılabilir (konsoldaki sayaçla kontrol et).

| Ürün kimliği | Ad (TR) | Açıklama (TR) | Name (EN) | Description (EN) | Fiyat |
|---|---|---|---|---|---|
| `pack_space` | Uzay Laboratuvarı | Gezegenler, roketler ve 45 yeni keşif | Space Lab | Planets, rockets and 45 new discoveries | 1,99 USD |
| `pack_ocean` | Okyanus Laboratuvarı | Deniz canlıları, gemiler ve 45 keşif | Ocean Lab | Sea life, ships and 45 new discoveries | 1,99 USD |
| `pack_dino` | Dinozor Laboratuvarı | Fosiller, dinozorlar ve 45 yeni keşif | Dino Lab | Fossils, dinosaurs and 45 discoveries | 1,99 USD |
| `pack_bakery` | Tatlı Mutfağı | Pişirme, ölçme ve 45 tatlı keşif | Sweet Kitchen | Baking, measuring and 45 discoveries | 1,99 USD |
| `pack_winter` | Kış Laboratuvarı | Buz, kar, kutup hayvanları ve 45 keşif | Winter Lab | Ice, snow, polar animals: 45 discoveries | 1,99 USD |
| `pack_forest` | Sihirli Orman | Masallar, mantarlar ve 45 yeni keşif | Magic Forest | Fairy tales, mushrooms: 45 discoveries | 1,99 USD |
| `pack_all` | Sonsuz Kazan | Tüm laboratuvarlar, gelecektekiler dahil | Endless Pot | Every lab, including future ones | 7,99 USD |

- **Betikler bu tabloyu okur:** `python tools/store_play.py --products` (Play) ve `python tools/store_appstore.py --products`
  (App Store) yedi ürünü açar ya da günceller. Ad, açıklama ya da fiyat değişecekse yalnız bu tablo değişir; biçim
  `tools/store_content.py` ile denetlenir (sütun sayısı, "1,99 USD" yazımı, Apple karakter sınırları).
- **Fiyat:** USD kademeleri karar #49 ve #70'te. Türkiye ve diğer ülkelerde konsolun önerdiği yerel fiyat kullanılır
  (doğrudan kur çevirisi genelde pahalı kalır, spec 6.2).
- **Apple inceleme görüntüsü:** her ürün için ürünün uygulamada göründüğü bir görüntü istenir. Ekran görüntüsü aracının
  `11b_parent_packs` çıktısı (Ebeveyn Alanı'ndaki paket listesi) yedisine de olur.
- **Apple ürün inceleme notu:** *"Bought in the Parent area: press and hold the lock button for 2 seconds, then answer
  the addition question. Unlocks this lab permanently; Endless Pot unlocks every lab, including future ones."*
- **Aile Paylaşımı (App Store):** senin kararın. Açarsan paylaşılan satın almanın "Satın alımları geri yükle" ile
  geldiğini cihazda dene (`docs/DEVICE_TEST.md`).

Kaynaklar:
- Google Play Veri güvenliği: https://support.google.com/googleplay/android-developer/answer/10787469
- Apple şifreleme uyumu: https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations
