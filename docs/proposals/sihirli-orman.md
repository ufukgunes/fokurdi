# Sihirli Orman (öneri dalı `proposal/sihirli-orman`)

> **Durum: onay bekliyor.** `data/packs.csv`'de `forest` hâlâ `soon`: oyunda "yakında" kapısı olarak görünür,
> içerik yalnız testlerde ve araçlarda taslak olarak doğrulanır. Onaylanırsa: durum `paid`, ürün `pack_forest`
> (mağaza konsolunda ürünü açmak gerekir, docs/CONSOLE_FORMS.md), mağaza metni, kapalı test rehberi, cihaz testi
> ve seslendirme rehberi Okyanus'taki gibi güncellenir.
>
> **Seslendirme yükü:** dil başına 106 yeni kayıt (TR ve EN birlikte 212). Yayındaki dört laboratuvarla bugün 520.
> Bilgi kartları iki dilde de en çok 100 karakter (yayındaki paketlerin en uzunları 96–107);
> ortanca 90 (TR) ve 92 (EN), yayındakilerde 55–66.
>
> **Üç öneri birlikte de denendi:** 3723 test, akış ve maymun testi geçti. Emoji yazı tipi üçüyle yaklaşık 1 MB
> (bugün 714 KB). Yedi laboratuvarda taşan kitap başlığı ve 13 şapkada taşan dolap ana dalda düzeltildi.

Haritada "yakında" görünen 🧚 Sihirli Orman paketinin tam içeriği. Kapıdaki öğrenme metni zaten
"Masal öğeleri, bitkiler ve mantarlar"; içerik buna göre kuruldu.

**Ana fikir:** Masaldaki her sihrin arkasında gerçek bir bilim var ve bilgi kartları onu anlatır.
Kurbağa Prens'in kartı kurbağanın başkalaşımını, Anka Kuşu'nunki yangından sonra yeniden yeşeren ormanı,
Ay Işığı'nınki Ay'dan yansıyan Güneş ışığını, İksir'inki zerdeçalın renk değiştirmesini (asit ve baz) anlatır.

Tatlı Mutfağı ve Kış Laboratuvarı önerilerinden bağımsızdır; üçü ayrı ayrı ya da birlikte onaylanabilir.
İkon ve tarif çakışması yok: öneri yazılırken üç taslak birlikte denetlendi.

## Özet

- **45 keşif** (Okyanus, Dinozor ve Kış da 45). Başlangıç öğesi 🪄 **Sihir** (Kış'taki 🌨️ Kış gibi):
  Sihir + Ev malzemesi = masaldaki hâli.
  - Sihir + Kurbağa = Kurbağa Prens.
  - Sihir + Kelebek = Peri.
  - Sihir + Güneş = Ay Işığı.
- **3 deneme tarifi** Ev malzemeleriyle, paketi almamış çocuk da bulur:
  🍄 Mantar (orman + yağmur), 🐛 Tırtıl (kelebek + yumurta), 🍂 Sonbahar Yaprakları (ağaç + soğuk).
- **Konular:**
  - **Masallar ve arkalarındaki bilim:**
    - Peri ile kelebek pulları.
    - Tek Boynuzlu At ile narval.
    - Prenses ve Bezelye ile parmak uçlarının hassaslığı.
    - Trol ile mağaraların oluşması.
    - Süpürge ile süpürge darısı.
    - Sihirli Anahtar ile kilidin içi.
    - Simya ile kimyanın doğuşu (Fokurdi de bir kazan!).
  - **Sihir gibi görünen bilim:** Mıknatıs, Kristal Küre (mercek), Yankı, Ay Işığı, İksir, Dilek Çeşmesi
    (bakır neden yeşillenir), Kristal.
  - **Bitkiler:** Lale, Gül, Papatya (yüzlerce minik çiçek), Lotus (su itici yaprak), Lavanta, Bezelye
    (tırmanan dallar), Akçaağaç, Fındık, Dört Yapraklı Yonca, Çiçek Demeti (sapındaki borular).
  - **Mantarlar:** Mantar ("ormanda bulduğun mantarı asla yeme!"), Küf (ilk antibiyotik), yaprak kesen
    karıncaların mantar bahçesi.
  - **Orman canlıları:** Tırtıl, Cırcır Böceği, Kokarca, Karga (testiye taş atan akıllı kuş), Altın Kaz
    (V şeklinde göç), Orman Elfi (ormanın katları).
  - **Türkiye'den:** Peri Bacası (Kapadokya), Karagöz ile Hacivat (Gölge Oyunu), Keloğlan (Masal Kitabı),
    Isparta gül suyu, Lale, Karadeniz fındığı, Kaval, Anadolu'nun toprak kandilleri (Sihirli Lamba).
- **Paketler birbirinden bağımsız:** bütün Orman tarifleri yalnız Ev ve Orman malzemesi kullanır. Testte denetlenir.
- **2 müşteri, 14 sipariş** (en az 20–30 keşif):
  - 🧙 Unutkan Büyücü: süpürge, kristal küre, iksir, anahtar, mıknatıs, masal kitabı, simya.
  - 🦝 Meraklı Rakun: fındık, papatya, karınca, akçaağaç, cırcır böceği, dört yapraklı yonca, peri bacası.
- **Şapka:** 🍄 Mantar Şapka (paketle gelir; Okyanus'taki Ahtapot Şapka gibi). Mantarın da şapkası var!
- **Deney kartı:** 🧪 Renk Değiştiren İksir (İksir bulununca açılır).
  - Zerdeçallı su karbonatla kızarır, limon suyuyla yeniden sararır: asit ve baz.
  - Ateş, sıcak su ve kesici alet yok (limon suyu şişeden ya da sirke). Zerdeçal leke yaptığı için önlük.
  - Var olan kartlardan farklı bir fikir (kimya).
- **Arka plan:** lila-mint alacakaranlık, soluk ağaçlar, Fokurdi ile müşteri kapısı arasında kırmızı benekli
  iki mantar, süzülüp yanıp sönen ateş böcekleri, yosunlu zemin.
- **Yer tutucu müzik:** `lab_forest` (gizemli ama yumuşak bir dizi).

## Denge (`tools/Balance.tscn -- --pack=<paket> --unreleased --focus`, ipucusuz rastgele deneme / keşif)

| | 0–10 | 10–20 | 20–35 | 35–50 |
|---|---|---|---|---|
| Orman, ilk taslak (19 "Sihir + X", 1 ikinci tarif) | 21,0 | 63,0 | 185,1 | 826,1 |
| **Orman (bu dal)** | 22,8 | 67,4 | 195,8 | 793,1 |
| Kış (öneri) | 22,5 | 67,4 | 203,6 | 772,7 |
| Okyanus | 25,7 | 76,7 | 208,4 | 908,7 |
| Dinozor | 25,9 | 69,9 | 201,9 | 883,4 |

- İlk taslak biraz kolaydı. Yankı ve Sihirli Lamba bir basamak derine alındı:
  - Yankı = Trol + Dağ.
  - Sihirli Lamba = Peri + Ampul.
- İkinci tarif (Kurbağa Prens + Göl = Lotus) çıkarıldı.
- Hiçbir tarif çifti başka bir tarifle (öteki iki öneri dahil) çakışmıyor.
- Her paket tarifinde en az bir paket öğesi var (deneme öğeleri hariç).

## Tarifler

| Öğe | Tarif(ler) |
|---|---|
| 🪄 Sihir (başlangıç) | – |
| 🍄 Mantar (deneme) | 🌲 Orman + 🌧️ Yağmur |
| 🐛 Tırtıl (deneme) | 🦋 Kelebek + 🥚 Yumurta |
| 🍂 Sonbahar Yaprakları (deneme) | 🌳 Ağaç + 🥶 Soğuk |
| 🧚 Peri | 🪄 Sihir + 🦋 Kelebek |
| 🦄 Tek Boynuzlu At | 🪄 Sihir + 🌈 Gökkuşağı |
| 🧪 İksir | 🪄 Sihir + 🫕 Minik Kazan |
| 🤴 Kurbağa Prens | 🪄 Sihir + 🐸 Kurbağa |
| 👸 Prenses | 🪄 Sihir + 🏰 Kale |
| 🔮 Kristal Küre | 🪄 Sihir + 🪟 Cam |
| 🧌 Trol | 🪄 Sihir + 🪨 Taş |
| 🪿 Altın Kaz | 🪄 Sihir + 🥚 Yumurta |
| 🧲 Mıknatıs | 🪄 Sihir + ⚙️ Metal |
| 🍀 Dört Yapraklı Yonca | 🪄 Sihir + 🌱 Filiz |
| 🌹 Gül | 🪄 Sihir + 🌻 Çiçek |
| 🧹 Süpürge | 🪄 Sihir + 🌾 Buğday |
| 🪈 Kaval | 🪄 Sihir + 🌬️ Rüzgâr |
| 🗣️ Yankı | 🧌 Trol + ⛰️ Dağ |
| ⛲ Dilek Çeşmesi | 🪄 Sihir + 💧 Su |
| 🗝️ Sihirli Anahtar | 🪄 Sihir + 🏠 Ev |
| 🌛 Ay Işığı | 🪄 Sihir + ☀️ Güneş |
| 🐦‍🔥 Anka Kuşu | 🪄 Sihir + 🐦 Kuş |
| 🪔 Sihirli Lamba | 🧚 Peri + 💡 Ampul |
| 🌼 Papatya | 🧚 Peri + 🌻 Çiçek |
| 🪷 Lotus Çiçeği | 🧚 Peri + 🏞️ Göl |
| 🍄‍🟫 Peri Bacası | 🧚 Peri + 🪨 Taş |
| 🧝 Orman Elfi | 🧚 Peri + 🌳 Ağaç |
| 🪻 Lavanta | 🧚 Peri + 🏡 Bahçe |
| 🌷 Lale | 👸 Prenses + 🌻 Çiçek |
| 🫛 Bezelye | 👸 Prenses + 🌱 Filiz |
| 📚 Masal Kitabı | 👸 Prenses + 🤴 Kurbağa Prens |
| 💐 Çiçek Demeti | 🌹 Gül + 🌼 Papatya |
| 🧴 Gül Suyu | 🌹 Gül + ♨️ Buhar |
| ⚗️ Simya | 🧪 İksir + ♨️ Buhar |
| 💎 Kristal | 🔮 Kristal Küre + 🪨 Taş |
| 🌉 Köprü | 🧌 Trol + 🪵 Odun |
| 🦗 Cırcır Böceği | 🌛 Ay Işığı + 🪈 Kaval |
| 🦨 Kokarca | 🌛 Ay Işığı + 🌫️ Duman |
| 🐦‍⬛ Karga | ⛲ Dilek Çeşmesi + 🐦 Kuş |
| 🎭 Gölge Oyunu | 📚 Masal Kitabı + 💡 Ampul |
| 💭 Rüya | 📚 Masal Kitabı + 🌛 Ay Işığı |
| 🧫 Küf | 🍄 Mantar + 🍞 Ekmek |
| 🐜 Karınca | 🍄 Mantar + 🍂 Sonbahar Yaprakları |
| 🍁 Akçaağaç | 🍂 Sonbahar Yaprakları + 🍯 Bal |
| 🥜 Fındık | 🍂 Sonbahar Yaprakları + 🐿️ Sincap |
| 🧵 İpek | 🐛 Tırtıl + 🕸️ Örümcek Ağı |

## Siparişler

| Müşteri | İstek | En az keşif | Yıldız |
|---|---|---|---|
| 🧙 Unutkan Büyücü | 🧹 "Süpürgemi kaybettim! Uçmasa da olur, yeri süpürsün yeter." | 20 | 1 |
|  | 🔮 "İçinden bakınca dünyayı baş aşağı gösteren cam bir top arıyorum." | 20 | 1 |
|  | 🧪 "Renk değiştiren bir şey kaynatmak istiyorum. Bana yardım eder misin?" | 22 | 2 |
|  | 🗝️ "Büyü kitaplığımın kapısı kilitli kaldı! Neyle açarım?" | 24 | 2 |
|  | 🧲 "Demir şeyleri dokunmadan çeken bir şey lazım." | 24 | 2 |
|  | 📚 "Akşam okuyacak masal kalmadı. Masallarla dolu bir şey bulur musun?" | 26 | 2 |
|  | ⚗️ "Metali altına çevirmeyi hâlâ deniyorum! Eski usul bir deney kabı lazım." | 30 | 3 |
| 🦝 Meraklı Rakun | 🥜 "Karnım acıktı! Sert kabuklu bir orman yemişi var mı?" | 20 | 1 |
|  | 🌼 "Ortası sarı, yaprakları beyaz bir çiçek arıyorum." | 20 | 1 |
|  | 🐜 "Yaprak taşıyan minik çiftçileri görmek istiyorum!" | 22 | 2 |
|  | 🍁 "Sonbaharda kızaran, özsuyu tatlı bir ağacın yaprağı lazım." | 22 | 2 |
|  | 🦗 "Geceleri cır cır diye şarkı söyleyen arkadaşım nerede?" | 24 | 2 |
|  | 🍀 "Çok şanslı bir yonca arıyorum: üç değil, dört yapraklı!" | 26 | 2 |
|  | 🍄‍🟫 "Kapadokya'ya gidip şapkalı kayaları görmek istiyorum!" | 30 | 3 |

## Kararını beklediğim noktalar

1. **Yayın sırası ve fiyat:** üç öneri birlikte onaylanırsa altı ücretli paket olur.
   - Her paket kendi başına 1,99 USD.
   - Sonsuz Kazan için önerim: dört paketle 5,99, beş paketle 6,99, altı paketle 7,99 USD.
     Spec'teki aralık 6,99–9,99 USD.
2. **Masal ve büyü içeriği:** çocuklar için yumuşak tutuldu.
   - Cadı yalnız Süpürge'nin bilgi kartında, masal olarak geçiyor.
   - Cin ve nazar boncuğu bilerek konmadı: aileler için hassas olabilir.
   - Dört yapraklı yonca için "uğur getirdiğine inanılır" deniyor; inanış olarak, bilgi gibi değil.
   - Büyücü bir müşteri ("Unutkan Büyücü"); oyunun kendisi de bir simya kazanı.
3. **İkon yakıştırmaları:** son çizimde her biri kendi resmini alır; emoji yalnız yer tutucu.
   - 🍄‍🟫 Peri Bacası (emoji kahverengi mantar; peri bacasına çok benziyor).
   - 🥜 Fındık (emoji yer fıstığı).
   - 🌉 Köprü (emoji gece köprüsü).
   - 🗣️ Yankı, 💭 Rüya.
   - 🧫 Küf (emoji petri kabı).
   - 🪔 Sihirli Lamba (emoji kandil).
   - 🧴 Gül Suyu.
4. **Bilgi metinleri yayındakilerden uzun:**
   - En uzunlar kısaltıldı: her bilgi iki dilde de en çok 100 karakter (yayındaki paketlerin en uzunları 96–107).
   - Ortanca yine yüksek: 90 (TR) ve 92 (EN); yayındaki paketlerde 55–66.
   - Sebebi: her bilgi iki parçalı, önce masal sonra gerçek bilim. Tatlı Mutfağı ve Kış'ta da ortanca yüksek.
   - Bilgi kartına sığıyor; 12p görüntüsündeki Peri Bacası metni üç satır.
   - İstersen hepsini tek fikre indiririm: kayıt kısalır ama masal ile bilim arasındaki bağ zayıflar.
5. **Peri Halkası ve Ateş Böceği yok:** uygun emoji olmadığı için konmadı. Son çizimlerle eklenebilir:
   - Mantar + Peri = Peri Halkası (mantar iplikleri her yöne eşit büyür, mantarlar halka olur).
   - Ay Işığı + Tırtıl = Ateş Böceği.
6. **Emoji yazı tipi:** alt küme taslakla 714 → 823 KB büyür (pakete girer). Üç öneri birlikte yaklaşık 1 MB olur.

## Görüntüler

`godot --path . res://tools/Screenshots.tscn -- --out=<klasör>` bu dalda `12n_forest_lab`, `12o_forest_book` ve
`12p_forest_info` (Peri Bacası bilgi kartı) görüntülerini de üretir.
