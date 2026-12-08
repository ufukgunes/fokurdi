# Fokurdi — Ürün & Oyun Tasarım Dokümanı (v0.1)

> **Yayıncı:** Güneş Labs / idilplay
> **Platform:** Android + iOS (Godot 4, 2D, tamamen çevrimdışı)
> **Hedef yaş:** 4–9 (çekirdek: 5–8)
> **Gelir modeli:** Ücretsiz indirme + tek seferlik içerik paketleri (non-consumable IAP), reklamsız
> **Durum:** Konsept / spec — Aralık 2026

---

## 1. Tek Cümlede Fokurdi

**Konuşan, hapşıran, fokur fokur kaynayan sevimli bir kazan olan Fokurdi'ye malzeme atıp yeni şeyler keşfettiğin; her keşfin çocuğa küçük bir "vay be!" anı, ebeveyne de gerçek bir öğrenme anı yaşattığı keşif oyunu.**

### Neden işe yarar?
| Kim | Ne görür |
|---|---|
| **Çocuk** | Sürpriz, merak ("gölgedeki şey ne?"), toplama dürtüsü, komik kazan, kendi keşfettiği şeyler |
| **Ebeveyn** | Neden-sonuç, hal değişimi, renk karışımı, canlılar, reklamsız ve güvenli ortam, ilerleme raporu |
| **Sen (geliştirici)** | Veriye dayalı içerik → yeni paket = yeni tablo + çizim; sunucu yok, API yok, düşük bakım |

---

## 2. Maskot: Fokurdi

- **Görünüm:** Yuvarlak, hafif yamuk bakır kazan; iki iri göz, kabarcıklardan yanaklar, iki küçük kulp-kol. Ağzı kazanın ağzı.
- **Kişilik:** Meraklı, biraz sakar, çok heyecanlı. Yanlış karışımda hapşırır, doğru keşifte zıplar.
- **Durumlar (animasyon seti):**
  - `idle` — hafif fokurdama, göz kırpma
  - `hungry` — uzun süre etkileşim yoksa ağzını açıp "Hmm, ne atsak?" der
  - `mixing` — malzeme düşünce dönerek karıştırır
  - `discover` — zıplar, renkli kabarcık patlaması, "FOKUR-DU!" efekti
  - `sneeze` — tarif yok: "Hapşu!" + komik duman bulutu (ceza değil, eğlence)
  - `known` — bilinen tarif: göz kırpar, "Bunu biliyoruz!"
  - `sleepy` — ebeveyn süre sınırı dolunca uyur (bkz. §9)
- **Ses:** Kendine has, kısa, anlamsız-sevimli sesler + Türkçe/İngilizce kısa cümleler.

> **Kural:** Yanlış karışım asla ceza değildir. Çocuk yanlış denemekten korkmamalı; hapşırık ve duman komik olmalı.

---

## 3. Çekirdek Oyun Döngüsü

```
  Malzeme seç (raf)  ──►  Kazana sürükle (2 adet)  ──►  Fokurdi karıştırır
        ▲                                                        │
        │                                                        ▼
  Yeni malzeme rafa eklenir  ◄──  KEŞİF! (animasyon + ses + isim + bilgi kartı)
        │
        ▼
  Tarif Kitabı dolar  ──►  Sipariş tamamlanır  ──►  Yıldız ⭐  ──►  Kozmetik / ipucu
```

### 3.1 Temel mekanik
1. Ekranın altında **Malzeme Rafı** (yatay kaydırmalı, ikonlu).
2. Çocuk iki malzemeyi kazana sürükler (ilk malzeme kazanda "yüzer", ikincisi düşünce karışım başlar).
3. Sonuç:
   - **Yeni keşif** → büyük animasyon, malzemenin adı sesli okunur, rafa eklenir, kitapta açılır.
   - **Bilinen tarif** → küçük animasyon, malzeme yine üretilir (tekrar oynamak keyifli).
   - **Tarif yok** → hapşırık + duman, malzemeler rafa geri döner.
4. Bazı malzemeler **kendisiyle** birleşebilir (Su + Su = Göl).

### 3.2 Tarif Kitabı (toplama motoru)
- Her laboratuvarın kendi sayfaları var; **keşfedilmemiş öğeler gölge (siluet)** olarak görünür.
- Gölgeye dokununca Fokurdi tek bir ipucu fısıldar: *"Bunun içinde biraz ateş var gibi…"* (ipucu hakkı gerekir, bkz. 3.4).
- Sayaç: `Ev Laboratuvarı 23 / 60`. Tamamlanınca rozet + Fokurdi'ye kozmetik.

### 3.3 Siparişler (hedef veren katman)
Serbest keşif küçük çocuklarda bazen dağılır. Siparişler yön verir:
- Dükkana sırayla **müşteri karakterler** gelir (Bahçıvan Tavşan, Üşüyen Penguen, Ressam Kedi…).
- Konuşma balonunda **resimli istek**: "Bahçem kurudu! 🌧️" → çocuk Yağmur yapıp müşteriye sürükler.
- Ödül: 1–3 ⭐. Yıldızlar **sadece oyun içinde kazanılır, asla satılmaz.**
- Siparişler her zaman **o an yapılabilir** tariflerden seçilir (çocuk sıkışmaz).

### 3.4 İpucu sistemi
- İpucu hakları **siparişlerden ve günlük ilk girişten** kazanılır.
- **İpucu satılmaz.** (Çocuğu ilerlemek için ödeme yapmaya zorlamak hem Kids politikalarına aykırı hem de ebeveyn güvenini öldürür.)
- 3 kademeli ipucu: (1) kategori ("bir hava olayı"), (2) bir malzeme ("içinde Su var"), (3) ikinci malzemenin silueti.

### 3.5 Renk Kazanı (ikinci mod — ücretsiz)
- Ayrı küçük bir kazan: **Kırmızı, Sarı, Mavi, Beyaz, Siyah** damlaları.
- Ressam Kedi belirli renkte iksir ister (Turuncu, Mor, Yeşil, Pembe, Açık Mavi, Kahverengi, Gri…).
- Damla sayısı ile ton değişir (2 kırmızı + 1 sarı = kırmızımsı turuncu) → 6+ yaş için ton eşleştirme siparişleri.
- **Ebeveyn değeri:** ana/ara renkler, açık-koyu ton — okul öncesi müfredatıyla birebir.

---

## 4. İçerik: Laboratuvarlar

| # | Laboratuvar | Durum | Tarif sayısı | Tema / öğrenme |
|---|---|---|---|---|
| 0 | 🏠 **Ev Laboratuvarı** | Ücretsiz | ~60 | Doğa, hal değişimi, hava olayları, canlılar |
| 0b | 🎨 **Renk Kazanı** | Ücretsiz | ~20 sipariş | Renk karışımı |
| 1 | 🚀 **Uzay Laboratuvarı** | Ücretli (MVP) | ~45 | Gezegenler, yıldız, roket, yerçekimi |
| 2 | 🐙 **Okyanus Laboratuvarı** | Ücretli | ~45 | Deniz canlıları, besin zinciri, gelgit |
| 3 | 🦖 **Dinozor Laboratuvarı** | Ücretli | ~45 | Fosil, volkan, yumurta, nesli tükenme |
| 4 | 🍰 **Tatlı Mutfağı** | Ücretli | ~45 | Pişirme, ölçü, eriyen/donan şeyler |
| 5 | ❄️ **Kış Laboratuvarı** | Ücretli | ~40 | Buz, kar, kutup hayvanları, ısı |
| 6 | 🧚 **Sihirli Orman** | Ücretli | ~40 | Masal öğeleri, bitkiler, mantarlar |

Her ücretli paket içerir:
- Yeni arka plan (laboratuvar ortamı) + müzik
- ~45 yeni tarif (paketler arası çapraz tarifler: Ev malzemeleri + paket malzemeleri)
- 10–15 yeni sipariş + 2 yeni müşteri karakteri
- Fokurdi için 1 tema kostümü (astronot kaskı, dalgıç gözlüğü…)

### 4.1 Ev Laboratuvarı — başlangıç tarif taslağı

**Başlangıç malzemeleri:** 💧 Su · 🔥 Ateş · 🟫 Toprak · 💨 Hava

| # | Karışım | Sonuç | Bilgi kartı (kısa) |
|---|---|---|---|
| 1 | Su + Ateş | ♨️ Buhar | Su ısınınca buhar olur |
| 2 | Su + Toprak | 🟤 Çamur | |
| 3 | Ateş + Toprak | 🌋 Lav | Lav, eriyen taştır |
| 4 | Ateş + Hava | 🌫️ Duman | |
| 5 | Toprak + Hava | 💨 Toz | |
| 6 | Su + Su | 🏞️ Göl | |
| 7 | Göl + Su | 🌊 Deniz | |
| 8 | Ateş + Ateş | ☀️ Güneş | Güneş dev bir ateş topu |
| 9 | Hava + Hava | 🌬️ Rüzgâr | |
| 10 | Buhar + Hava | ☁️ Bulut | Bulutlar küçük su damlalarıdır |
| 11 | Bulut + Su | 🌧️ Yağmur | |
| 12 | Güneş + Yağmur | 🌈 Gökkuşağı ⭐ | Işık damlalardan geçince renklere ayrılır |
| 13 | Bulut + Rüzgâr | ⛈️ Fırtına | |
| 14 | Fırtına + Ateş | ⚡ Şimşek | |
| 15 | Yağmur + Rüzgâr | ❄️ Kar | |
| 16 | Kar + Kar | ⛄ Kardan Adam ⭐ | |
| 17 | Su + Kar | 🧊 Buz | Su donunca buz olur |
| 18 | Lav + Su | 🪨 Taş | Lav soğuyunca taşa döner |
| 19 | Toprak + Lav | 🌋 Volkan | |
| 20 | Taş + Hava | ⏳ Kum | Rüzgâr taşları ufalar |
| 21 | Kum + Ateş | 🪟 Cam | Cam, erimiş kumdan yapılır |
| 22 | Taş + Ateş | ⚙️ Metal | |
| 23 | Çamur + Ateş | 🧱 Tuğla | |
| 24 | Tuğla + Tuğla | 🧱 Duvar | |
| 25 | Duvar + Duvar | 🏠 Ev ⭐ | |
| 26 | Yağmur + Toprak | 🌱 Filiz | Bitkiler suyla büyür |
| 27 | Filiz + Güneş | 🌻 Çiçek | Bitkiler güneşle beslenir |
| 28 | Filiz + Yağmur | 🌳 Ağaç | |
| 29 | Ağaç + Ağaç | 🌲 Orman | |
| 30 | Çiçek + Çiçek | 🏡 Bahçe | |
| 31 | Ağaç + Metal | 🪓 Balta | |
| 32 | Ağaç + Balta | 🪵 Odun | |
| 33 | Odun + Ateş | 🏕️ Kamp Ateşi | |
| 34 | Şimşek + Çamur | ✨ Hayat Kıvılcımı ⭐ | (Masalsı "canlılık" öğesi) |
| 35 | Hayat + Deniz | 🐟 Balık | |
| 36 | Hayat + Hava | 🐦 Kuş | |
| 37 | Hayat + Toprak | 🪱 Solucan | Solucanlar toprağı havalandırır |
| 38 | Hayat + Çiçek | 🦋 Kelebek | |
| 39 | Hayat + Orman | 🐿️ Sincap | |
| 40 | Kuş + Ağaç | 🪺 Yuva | |
| 41 | Yuva + Kuş | 🥚 Yumurta | |
| 42 | Çiçek + Kelebek | 🐝 Arı | Arılar çiçeklerden bal yapar |
| 43 | Arı + Çiçek | 🍯 Bal | |
| 44 | Metal + Hayat | 🤖 Robot ⭐ | (komik animasyon: robot dans eder) |
| 45 | Cam + Kum | ⌛ Kum Saati | |
| 46 | Cam + Su | 🫙 Su Şişesi | |
| 47 | Ev + Ev | 🏘️ Köy | |
| 48 | Köy + Köy | 🏙️ Şehir | |
| 49 | Deniz + Kum | 🏖️ Plaj | |
| 50 | Plaj + Güneş | 🕶️ Tatil ⭐ | |
| … | … | … | (60'a tamamlanacak: Çay, Ekmek, Kurbağa, Örümcek ağı, Kale, Uçurtma…) |

> ⭐ = "Büyük keşif" — daha uzun animasyon, özel ses, kitapta parlak çerçeve.

**Not (özgünlük):** Element birleştirme mekaniği türün ortak dilidir; ancak tarif listesi, görseller, maskot, sipariş sistemi ve Renk Kazanı tamamen Fokurdi'ye özgü olmalı. Rakip oyunların tarif tablolarını kopyalama.

### 4.2 Uzay Laboratuvarı — örnek çapraz tarifler
| Karışım | Sonuç |
|---|---|
| Güneş + Güneş | ⭐ Yıldız |
| Taş + Uzay | ☄️ Göktaşı |
| Metal + Ateş (uzayda) | 🚀 Roket |
| Hayat + Roket | 👩‍🚀 Astronot |
| Toprak + Uzay | 🪐 Gezegen |
| Gezegen + Buz | 🧊 Neptün (bilgi kartı: buz devi) |
| Yıldız + Yıldız + … | 🌌 Galaksi |

---

## 5. Kullanıcı Deneyimi

### 5.1 Okuma bilmeyen çocuklar için
- **Her öğe = ikon + sesli isim.** Metin yalnızca destekleyici.
- Tüm sesler önceden kaydedilmiş (TR + EN). Çalışma anında TTS/API yok.
- Butonlarda yazı yok, büyük ikonlar. Minimum dokunma alanı ~64 dp.
- Sürükle-bırak toleransı yüksek: kazanın çevresi geniş "mıknatıs alanı".

### 5.2 Ekranlar
| Ekran | İçerik |
|---|---|
| **Açılış** | Fokurdi uyanır, esner, "Hadi karıştıralım!" — tek dokunuşla oyuna giriş |
| **Laboratuvar (ana ekran)** | Ortada Fokurdi, altta Malzeme Rafı, sağ üstte Kitap, sol üstte Harita (laboratuvarlar), müşteri kapısı |
| **Tarif Kitabı** | Sayfa sayfa öğeler, gölgeler, ilerleme sayacı |
| **Harita** | Laboratuvar adaları/kapıları; kilitliler "Yakında açılacak" görünümünde, asla yanıp sönen "AL!" yok |
| **Renk Kazanı** | Damla şişeleri + küçük kazan + Ressam Kedi |
| **Fokurdi Gardırobu** | Yıldızlarla açılan şapkalar, renkler |
| **Ebeveyn Alanı** 🔒 | Ebeveyn kilidi arkasında (bkz. §9) |

### 5.3 İlk 3 dakika (onboarding)
1. Fokurdi: "Karnım aç!" → yanıp sönen **Su** ve **Ateş** (yazısız el animasyonu).
2. Çocuk Su'yu atar, Ateş'i atar → **Buhar!** (ilk büyük ödül anı, < 20 saniye).
3. Fokurdi: "Bir de sen dene!" → serbest bırakılır.
4. İlk müşteri gelir (Bahçıvan Tavşan → Yağmur ister). Yol: Buhar + Hava → Bulut; Bulut + Su → Yağmur.
5. İlk 3 dakikada ~6–8 keşif hedeflenir (hızlı dopamin, sonra tempo yavaşlar).

### 5.4 Tempo eğrisi
- İlk 10 keşif: çok kolay, ipucu gerektirmez.
- 10–35: orta; siparişler yönlendirir.
- 35–60: zor; ipucu sistemi devreye girer.
- Ev Laboratuvarı ~%60'a ulaşınca Harita'da Uzay Laboratuvarı kapısının **önizlemesi** açılır (3 ücretsiz deneme tarifi — bkz. §6.3).

---

## 6. Gelir Modeli

### 6.1 İlkeler
1. **Satın almayı ebeveyn yapar.** Çocuk ister, ebeveyn değerini görür.
2. Sadece **tek seferlik (non-consumable)** paketler. Coin, enerji, bekleme süresi, şans kutusu **yok**.
3. Reklam **yok** (üçüncü taraf reklam SDK'sı yok).
4. Her satın alma **ebeveyn kilidi** arkasında.
5. Ücretsiz içerik kendi başına doyurucu olmalı (Ev Laboratuvarı + Renk Kazanı ≈ birkaç haftalık oyun).

### 6.2 Ürünler
| Ürün ID | Ürün | Tür | Fiyat önerisi* |
|---|---|---|---|
| `pack_space` | Uzay Laboratuvarı | Non-consumable | Düşük kademe (~1,99–2,99 USD eşdeğeri) |
| `pack_ocean` | Okyanus Laboratuvarı | Non-consumable | aynı |
| `pack_dino` | Dinozor Laboratuvarı | Non-consumable | aynı |
| `pack_bakery` | Tatlı Mutfağı | Non-consumable | aynı |
| `pack_all` | **Sonsuz Kazan** — tüm paketler + gelecekte çıkacak paketler | Non-consumable | ~3 paket fiyatı (~6,99–9,99 USD eşdeğeri) |
| `costume_bundle` (opsiyonel, sonra) | Fokurdi kostüm paketi | Non-consumable | En düşük kademe |

\* Kesin fiyatlar mağaza fiyat kademelerine ve Türkiye bölgesel fiyatlandırmasına göre yayın öncesi belirlenir. Türkiye için mağazanın önerdiği yerel kademeler kullanılmalı; global fiyatın doğrudan TL karşılığı genelde pahalı kalır.

> **"Sonsuz Kazan" en önemli üründür.** Ebeveynler tek seferlik "her şey dahil" ödemeyi parça parça satın almaktan çok daha rahat yapar ve bu ürün ortalama sepet tutarını yükseltir.

### 6.3 Satın almaya yönlendiren (ama dürüst) tasarım
| Yap ✅ | Yapma ❌ |
|---|---|
| Kilitli laboratuvar Harita'da görünür, kapısından içerisi hafifçe görünür | Ekranı kaplayan, kapatması zor satış pop-up'ları |
| Her paketten **3 ücretsiz deneme tarifi** (örn. Uzay'dan Yıldız, Roket, Göktaşı) | "Şimdi almazsan kaybolur" geri sayımları |
| Ücretsiz bölümde kitaptaki çapraz-tarif gölgeleri: "Bu gölge Uzay Laboratuvarı'nda!" | Çocuğun ilerlemesini satın almaya bağlamak (ipucu satmak vb.) |
| Bir laboratuvar bitince Fokurdi'nin heyecanla "Yeni bir yere gidebilir miyiz?" demesi — sonra **ebeveyne gösterilecek** ekran | Çocuğa doğrudan fiyat göstermek |
| Ebeveyn alanında paketin **öğrenme kazanımlarını** listelemek | Satın almayı kozmetik/statü baskısıyla zorlamak |

### 6.4 "Ebeveyne Göster" akışı
1. Çocuk kilitli kapıya dokunur → Fokurdi: "Bu kapıyı açmak için bir büyüğünü çağır!" 👨‍👩‍👧
2. Ekranda büyük bir "Büyüğünü çağır" kartı: kapının arkasındaki 6 sürpriz silueti + öğrenme kazanımları ikonları.
3. Ebeveyn kilidi → satın alma ekranı: paket tek tek / Sonsuz Kazan.
4. Satın alınmazsa çocuk nazikçe laboratuvara döner, hiçbir şey kaybetmez.

---

## 7. Öğrenme Katmanı

| Kavram | Nerede |
|---|---|
| Hal değişimi (katı-sıvı-gaz) | Su/Buhar/Buz/Lav/Taş |
| Hava olayları | Bulut, Yağmur, Kar, Fırtına, Gökkuşağı |
| Canlılar ve yaşam alanları | Balık-Deniz, Kuş-Yuva, Arı-Çiçek-Bal |
| Neden-sonuç | Tüm çekirdek mekanik |
| Renkler ve tonlar | Renk Kazanı |
| Kelime dağarcığı (TR + EN) | Her öğenin sesli adı; dil değiştirince ikinci dilde tekrar oynanabilir |
| Sınıflandırma | Kitap kategorileri (Doğa, Hava, Canlılar, Yapılar) |

- **Bilgi kartları:** Keşiften sonra ⓘ'ye dokunulursa 1 cümlelik sesli bilgi. İsteğe bağlı, oyunu kesmez.
- **İki dil modu:** Ebeveyn "İngilizce öğrenme modu"nu açarsa öğe adları önce İngilizce, sonra Türkçe söylenir. (Enkido fikriyle köprü.)

---

## 8. Sanat ve Ses Yönü

- **Stil:** Yumuşak köşeli, düz renkli (flat) vektör; hafif doku. Sıcak bakır + pastel arka planlar.
- **İkon tutarlılığı:** Tüm öğeler aynı ızgara (256×256), aynı kontur kalınlığı, aynı ışık yönü.
- **Animasyon:** Godot'da `AnimationPlayer` + basit `Tween` (zıplama, ölçek, kabarcık parçacıkları). İskelet animasyonu sadece Fokurdi için.
- **Parçacıklar:** `GPUParticles2D` — kabarcık, buhar, yıldız patlaması. Düşük segment cihazlar için `CPUParticles2D` yedeği.
- **Müzik:** Her laboratuvar için 1 sakin döngü (60–90 sn), keşif anında kısa jingle.
- **Ses efektleri:** Fokurdama, "blup", hapşırık, keşif "ding", Fokurdi sesleri.
- **Seslendirme:** TR + EN, tüm öğe adları + Fokurdi repliği (~150–200 kısa kayıt/dil, ücretsiz pakette). Kendin/ailenden biri seslendirebilir veya çevrimdışı önceden üretilmiş ses kullanılabilir (lisans kontrolü şart).
- **Görsel üretim:** Elle çizim veya üretken araçlarla taslak + elle temizleme; tüm varlıkların ticari kullanım lisansı kontrol edilmeli.

---

## 9. Ebeveyn Alanı & Uyum

### 9.1 Ebeveyn kilidi
- Basılı tut (2 sn) + yazıyla sorulan basit işlem ("yedi artı beş kaç?") — sayı tuşları ile cevap.
- Satın alma, dış bağlantılar (gizlilik politikası, değerlendirme), ayarlar bu kilidin arkasında.

### 9.2 Ebeveyn Alanı içeriği
- **İlerleme raporu:** "Bu hafta 14 yeni keşif · Öğrendiği kavramlar: hal değişimi, hava olayları · En sevdiği öğe: Gökkuşağı"
- **Süre hatırlatıcı:** 15/30/45 dk sonra Fokurdi uyur ("Kazan dinlenmeli, yarın görüşürüz!"). Çocuğa nazik bir kapanış verir ve ebeveynin çok değer verdiği bir özelliktir.
- Dil seçimi (TR / EN / İngilizce öğrenme modu)
- Müzik / efekt ses seviyeleri
- Satın alımları geri yükle
- İlerlemeyi sıfırla (ikinci çocuk için) — opsiyonel: 2–3 çocuk profili (v1.1)

### 9.3 Mağaza ve mevzuat kontrol listesi
- [ ] **Apple Kids Category** (5 yaş ve altı / 6–8 yaş bandı): üçüncü taraf reklam ve analiz yok, ebeveyn kilidi, dış bağlantılar kilit arkasında.
- [ ] **Google Play Families politikası** + hedef kitle beyanı; uygunsa "Teacher Approved" başvurusu.
- [ ] **Veri toplama yok**: hesap yok, kişisel veri yok, ağ isteği yok. Gizlilik etiketleri: "Veri toplanmaz".
- [ ] **COPPA** (ABD) / **GDPR-K** (AB) / **KVKK** (TR): veri toplanmadığı için basit, ama gizlilik politikası yine de zorunlu.
- [ ] Gizlilik politikası sayfası (Güneş Labs web sitesinde).
- [ ] Yaş derecelendirme anketleri (IARC / App Store).

> Kurallar zaman zaman güncellenir; yayın öncesi Apple App Review Guidelines (Kids bölümü) ve Google Play Families politikası güncel hâlleriyle tekrar okunmalı.

---

## 10. Teknik Mimari (Godot 4)

### 10.1 Genel
- **Motor:** Godot 4.x (GDScript), 2D, `Mobile` renderer.
- **Hedef cihaz:** Android 8+ / iOS 15+ civarı, düşük segment tablet dahil 60 FPS.
- **Ağ:** Yok (yalnızca mağaza satın alma API'leri).
- **Boyut hedefi:** < 150 MB (tüm paketler uygulama içinde gömülü, satın alma yalnızca kilidi açar — indirme altyapısı gerekmez).

### 10.2 Proje yapısı
```
fokurdi/
├── project.godot
├── data/
│   ├── items.csv            # id, pack, category, icon, sfx, is_big, fact_key
│   ├── recipes.csv          # a, b, result, pack
│   ├── orders.csv           # id, customer, wants, pack, min_discoveries, stars
│   ├── color_orders.csv     # id, target_rgb, tolerance, difficulty
│   └── translations.csv     # key, tr, en
├── scenes/
│   ├── Boot.tscn
│   ├── Lab.tscn             # ana ekran
│   ├── Cauldron.tscn        # Fokurdi + karıştırma mantığı
│   ├── Shelf.tscn           # malzeme rafı
│   ├── RecipeBook.tscn
│   ├── Map.tscn
│   ├── ColorCauldron.tscn
│   ├── Wardrobe.tscn
│   ├── ParentGate.tscn
│   └── ParentZone.tscn
├── scripts/
│   ├── autoload/
│   │   ├── GameData.gd      # CSV → sözlükler (items, recipes, orders)
│   │   ├── SaveManager.gd   # user://save.json
│   │   ├── Store.gd         # IAP soyutlama katmanı (Android/iOS/Editor-mock)
│   │   ├── Audio.gd
│   │   └── Settings.gd
│   ├── RecipeResolver.gd
│   ├── OrderManager.gd
│   └── HintManager.gd
├── art/ (items/, characters/, backgrounds/, ui/)
├── audio/ (music/, sfx/, voice/tr/, voice/en/)
└── addons/ (billing plugin'leri)
```

### 10.3 Tarif çözümleme
```gdscript
# RecipeResolver.gd
func key(a: String, b: String) -> String:
    return a + "|" + b if a < b else b + "|" + a   # sırasız eşleşme

func resolve(a: String, b: String) -> String:
    var k := key(a, b)
    if not GameData.recipes.has(k):
        return ""                          # hapşırık
    var r: Dictionary = GameData.recipes[k]
    if not Store.is_pack_owned(r.pack) and not GameData.is_trial(r.result):
        return "LOCKED:" + r.pack          # "Büyüğünü çağır" akışı
    return r.result
```
- İçerik **tamamen CSV'den** gelir → yeni paket = yeni satırlar + görseller. Kod değişmez.
- İçerik hattı: Google Sheets → CSV dışa aktarım → `data/` → Godot editör aracı ile doğrulama (yetim öğe, ulaşılamayan tarif, döngü kontrolü).

### 10.4 Ulaşılabilirlik doğrulayıcı (editör aracı)
Her paket için başlangıç malzemelerinden BFS ile tüm öğelerin **ulaşılabilir** olduğunu, her siparişin **min_discoveries** eşiğinde yapılabilir olduğunu kontrol eden bir `@tool` betiği. Bu, içerik hatalarını yayından önce yakalar.

### 10.5 Kayıt
```json
{
  "version": 1,
  "discovered": ["steam", "mud", "rainbow"],
  "stars": 42,
  "hints": 3,
  "orders_done": ["o_rabbit_rain"],
  "wardrobe": {"owned": ["hat_chef"], "equipped": "hat_chef"},
  "owned_packs_cache": ["pack_space"],
  "settings": {"lang": "tr", "bilingual": false, "time_limit_min": 30}
}
```
- Sahip olunan paketler **mağazadan doğrulanır**, `owned_packs_cache` sadece çevrimdışı açılış için.
- Kayıt şeması sürümlü (`version`) → ileride migrasyon kolay.

### 10.6 Satın alma (IAP)
- `Store.gd` platformdan bağımsız arayüz: `query_products()`, `purchase(id)`, `restore()`, `is_pack_owned(pack)`, sinyal `purchase_completed(id)`.
- **Android:** Godot'nun Google Play Billing eklentisi.
- **iOS:** Godot iOS StoreKit (in-app store) eklentisi.
- **Editör/Debug:** Sahte (mock) mağaza — tüm akış satın almasız test edilebilir.
- `pack_all` sahibi → tüm `pack_*` sahibi sayılır (gelecek paketler dahil).

> Eklenti adları ve sürümleri Godot sürümüne göre değişebilir; geliştirme başında güncel resmi eklentiler kontrol edilmeli.

### 10.7 Yerelleştirme
- Godot `TranslationServer` + `translations.csv`.
- Seslendirme dosya adı = öğe id'si (`voice/tr/rainbow.ogg`) → dil değişince yol değişir, kod değişmez.

---

## 11. MVP Kapsamı (v1.0)

| Dahil ✅ | Sonraya ⏭️ |
|---|---|
| Ev Laboratuvarı (60 tarif) | Okyanus, Dinozor, Tatlı Mutfağı, Kış, Sihirli Orman |
| Renk Kazanı (20 sipariş) | Çoklu çocuk profili |
| 25 sipariş, 5 müşteri karakter | Fokurdi gardırobu genişletmesi |
| Uzay Laboratuvarı (ücretli, 45 tarif) | Mevsimsel etkinlikler (Kış, Yılbaşı tarifleri) |
| `pack_space` + `pack_all` IAP | Tablet için yatay/dikey ayrı yerleşim iyileştirmesi |
| Tarif Kitabı + ipucu sistemi | Ek diller (DE, AR, ES…) |
| Ebeveyn kilidi + Ebeveyn Alanı (rapor, süre, dil) | |
| TR + EN seslendirme | |
| Fokurdi tam animasyon seti | |

### 11.1 Kaba zaman planı (yarı zamanlı, Claude Code destekli)
| Hafta | İş |
|---|---|
| 1 | Proje iskeleti, GameData/CSV, RecipeResolver, kaba Lab ekranı (placeholder görseller) |
| 2 | Sürükle-bırak, Fokurdi durum makinesi, keşif animasyonları, kayıt |
| 3 | Tarif Kitabı, siparişler, ipucu sistemi, ulaşılabilirlik doğrulayıcı |
| 4 | Renk Kazanı, Harita, Ebeveyn kilidi + Ebeveyn Alanı |
| 5 | IAP soyutlama + Android billing, mock store, Uzay paketi içerik |
| 6 | iOS StoreKit, yerelleştirme, seslendirme entegrasyonu |
| 7–8 | Son görseller, ses, cilalama, cihaz testleri, kapalı test (aile/arkadaş çocukları) |
| 9 | Mağaza sayfaları, gizlilik politikası, Kids/Families başvuruları, yayın |

---

## 12. Başarı Ölçütleri

Üçüncü taraf analiz SDK'sı kullanılmayacağı için ölçüm şunlardan gelir:
- **Mağaza konsolları:** indirme, gelir, dönüşüm, iade, ülke dağılımı, (Play Console) elde tutma.
- **Kapalı test gözlemi:** 5–10 çocukla oturum; ilk keşif süresi, takıldığı yerler, gülme anları.

| Metrik | Hedef (ilk tahmin) |
|---|---|
| İlk keşfe kadar süre | < 20 sn |
| İlk oturum keşif sayısı | ≥ 8 |
| Ev Laboratuvarı tamamlanma | Oyuncuların anlamlı bir kısmı (testte ölçülecek) |
| Ücretliye dönüşüm | Kapalı testte "ebeveyn satın alır mıydı?" anketiyle doğrulanacak |
| Mağaza puanı | ≥ 4,5 |

---

## 13. Sıfır Bütçe Pazarlama

- **ASO:** "çocuk deney oyunu", "bilim oyunu çocuk", "renk karıştırma oyunu", "kids science game", "potion game for kids". Ekran görüntülerinde **Gökkuşağı keşfi** ve **"Reklamsız · İnternetsiz · Güvenli"** rozeti.
- **Kısa video:** "Fokurdi ile gökkuşağı nasıl yapılır?" serisi (Reels/TikTok/Shorts) — her keşif 10 saniyelik içerik. Mevcut 60 tarif = 60 video.
- **Öğretmen/kreş topluluğu:** Okul öncesi öğretmen gruplarına renk ve hal değişimi etkinlik kâğıtları (ücretsiz PDF) + uygulama bağlantısı.
- **Ebeveyn toplulukları:** Türkiye anne-baba forumları/grupları; "reklamsız çocuk uygulaması" araması çok değerli bir niş.
- **Fiziksel bağ (ileride):** 3D yazıcıyla basılmış küçük Fokurdi figürü / kazan kalemlik — çekiliş ve tanıtım materyali.

---

## 14. Riskler ve Önlemler

| Risk | Önlem |
|---|---|
| Türün benzer oyunlarla karıştırılması | Maskot, siparişler, Renk Kazanı, seslendirme, çocuk odaklı yaş bandı ile farklılaşma; tarif tablosu özgün |
| Küçük çocuk takılıp bırakır | Siparişler + kademeli ipucu + kolay başlangıç eğrisi; ulaşılabilirlik doğrulayıcı |
| Ücretsiz içerik çok cömert → kimse almaz | Deneme tarifleri ve çapraz gölgeler ile merak; kapalı testte ayarlanır |
| Ücretsiz içerik çok az → kötü yorum | Ev Laboratuvarı tek başına "tam oyun" hissi vermeli |
| Mağaza reddi (Kids kuralları) | Baştan veri toplamayan mimari, ebeveyn kilidi, dış link yok |
| Görsel üretim yükü (60 + 45/paket ikon) | Tutarlı basit stil, şablon ızgara, ikon üretim hattı |
| Seslendirme maliyeti | Ev içi kayıt; kısa, tekrar kullanılabilir replikler |

---

## 15. Gelecek Fikirleri (backlog)

- **Fokurdi'nin Arkadaşları:** Her paket sonunda yeni bir kazan karakteri (Uzay'da "Zıpzıp" roket kazanı…) — koleksiyon katmanı.
- **Kendi Tarifim:** Çocuk iki öğeyi seçip sonucu çizer (Kalemo/Çizmon fikriyle köprü).
- **Ebeveyn-çocuk modu:** Aynı cihazda sırayla tarif bulma yarışı.
- **Fiziksel deney kartları:** Gerçek hayatta yapılabilir güvenli mini deneyler (buz eritme, renk karıştırma) — ebeveyn alanında.
- **Mahallo / Ustaville ile ortak evren:** Fokurdi'de keşfedilen Ev/Köy/Şehir öğeleri diğer oyunlarda sürpriz olarak görünür.

---

## 16. Açık Kararlar

- [ ] Hedef yaş bandı kesinleşmesi: 4–7 mi, 5–9 mu? (Mağaza Kids bandını belirler)
- [ ] İlk ücretli paket: Uzay mı Dinozor mu? (Kapalı testte çocuklara sor)
- [ ] Seslendirme: kendi kayıt mı, profesyonel mi?
- [ ] Görsel üretim yöntemi ve stil rehberi
- [ ] Fiyat kademeleri (TR bölgesel + global)
- [ ] Dikey mi yatay mı? (Öneri: **yatay** — kazan + raf + müşteri kapısı yan yana daha rahat)
- [ ] Alan adı (fokurdi.com / fokurdi.app) ve TÜRKPATENT marka araştırması
