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
| Yaş derecelendirmesi | Tüm içerik soruları "Yok"; uygulama içi satın alma: **Evet**; kısıtlamasız web erişimi: Hayır. Beklenen: 4+ |
| Made for Kids | Evet. Dış bağlantı yok; satın alma ve gizlilik bağlantısı ebeveyn kapısının arkasında. |
| İhracat uyumluluğu (şifreleme) | Muaf: oyun kendisi şifreleme kullanmaz; yalnız Apple'ın StoreKit'i. `ITSAppUsesNonExemptEncryption = false` Godot şablonuyla Info.plist’e zaten giriyor (2026-12-16 iOS dışa aktarımında görüldü); yükleme sonrası soru gelirse "Hayır, muaf" deyin. |
| İnceleme notu | *"No account needed. Parent area (purchases, settings, privacy policy): press and hold the lock button for 2 seconds, then answer the addition question written in words. Packs can be tested with sandbox accounts."* |

Kaynaklar:
- Google Play Veri güvenliği: https://support.google.com/googleplay/android-developer/answer/10787469
- Apple şifreleme uyumu: https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations
