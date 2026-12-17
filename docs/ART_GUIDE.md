# Görsel stil rehberi ve teslim ölçüleri

Spec §8 ve §16'daki "Görsel üretim yöntemi ve stil rehberi" açık kararının cevabı. Çizeri (ya da üretken araçla taslak
çıkarıp elle temizleyeni) hedefler. Teslim edilecek dosyaların tam listesi ve hangilerinin geldiği:
[ASSET_LIST.md](ASSET_LIST.md).

**Kısaca:**

- Yumuşak köşeli, düz renkli vektör çizim; hafif doku olabilir. Sıcak bakır + pastel.
- Her şey PNG olarak bırakılır; dosya varsa oyun onu kullanır, yoksa bugünkü emoji ya da kodla çizim kalır.
- Çizimler parça parça gelebilir: tek bir ikon bile eklense oyun çalışır.

## Üretim yöntemi (öneri)

1. Vektör kaynak (SVG / Affinity / Illustrator) saklanır, oyuna PNG dışa aktarılır. Sonradan daha büyük ölçüde
   yeniden dışa aktarmak gerekebilir (bkz. "Ölçü" notları).
2. Üretken araç kullanılırsa:
   - Aracın ticari kullanım şartları okunur.
   - Komutlar ve ilk çıktılar saklanır.
   - Her çizim elle temizlenip bu rehberdeki çizgi, ışık ve renge uydurulur.
   - Yaşayan belirli bir sanatçının tarzı ya da bilinen bir karakter taklit edilmez.
3. Her dosyanın lisansı (kendi çizim, sipariş sözleşmesi, araç şartları) bir yerde kayıtlı olmalı: mağaza ve
   Aileler programı incelemesinde sorulabilir.

## Stil

- **Biçim:** yumuşak köşeler, sade şekiller, az ayrıntı. 5 yaşındaki çocuk 100 piksellik bir ikonda ne olduğunu
  anlayabilmeli.
- **Çizgi:** koyu kahve kontur (#3b2416, mürekkep rengi). 256 piksellik tuvalde 6–8 px, bütün ikonlarda aynı kalınlık.
- **Işık:** sol üstten. Tek bir gölge tonu (sağ alt) ve tek bir parlama (sol üst); degrade yok ya da çok az.
- **Renk:** doygun ama yumuşak. Oyun arayüzü sıcak krem ve bakır; ikonlar pastel daireler üstünde durur.
- **Yazı yok:** ikonlarda harf ve rakam olmaz. Oyun okuma bilmeyen çocuklar için tasarlandı ve iki dilli.
- **Çocuk güvenliği:**
  - Korkutucu ifade yok; dinozorlar, volkan ve fırtına sevimli.
  - Silah vurgusu yok; Üç Dişli Mızrak bir masal eşyası olarak çizilir.
  - İnsan figürlerinde (aşçı, kaptan, astronot, pastacı) farklı ten renkleri dengeli dağıtılır.

### Palet (oyundaki değerler, `scripts/ui/UI.gd`)

| Ad | Renk | Nerede |
|---|---|---|
| Bakır | `#c8743b` | Fokurdi'nin gövdesi, düğme kenarları |
| Koyu bakır | `#8e4a22` | yazılar, gölgeler |
| Mürekkep | `#3b2416` | kontur, metin |
| Krem | `#fff3e2` | paneller |
| Arka plan üst / alt | `#ffe9cf` / `#ffd7b0` | sade ekranlar |
| Vurgu | `#ff8a5b` | seçili öğe |
| Altın | `#ffc93c` | yıldızlar, büyük keşif halkası |

Öğe daireleri kategori rengindedir:

| Kategori | Renk |
|---|---|
| element | `#ffd6a5` |
| nature | `#cdeac0` |
| weather | `#bde0fe` |
| plants | `#b9fbc0` |
| animals | `#ffc8dd` |
| things | `#e2d4f0` |
| food | `#fde4cf` |
| space | `#c3c7f7` |

İkonun ana rengi dairesinin rengine yakın olmamalı; kontur ayrımı garanti eder ama renk de yardım etmeli.

## Öğe ikonları: `art/items/<id>.png`

- **Ölçü:** 256×256 PNG, saydam arka plan. Daire oyunda çizilir, ikona çizilmez.
- **Yerleşim:**
  - Çizim ortadaki yaklaşık 180×180 alanda kalsın (%70).
  - Oyun resmi dairenin 8 px içine sığdırır; kenara kadar dolu bir çizim emojili öğelerden büyük görünür.
- **Gösterildiği boyutlar:** raf 112 px, kitap 104 px, sipariş 104 px, keşif penceresi yaklaşık 230 px.
  - Tablette ekran 2 katına kadar büyür. Keşif penceresinde bulanıklık görülürse aynı kaynaktan 384 ya da
    512 px dışa aktarılır; dosya adı değişmez.
- **Siluet kuralı:** bilinmeyen öğeler (siparişler, ipuçları, kitap) resmin tek renk gölgesi olarak gösterilir.
  - Dış hat tek başına tanınmalı: balık, kuş ve kelebek gölgeden ayırt edilmeli.
  - Şeklin dışında yarı saydam parıltı ya da duman bırakılmaz; gölgede leke olur.
- **Aile içi ayrım:**
  - Benzer öğeler (balık türleri, dinozorlar, gemiler, meyveler) hem şekil hem renkle ayrılır.
  - Altın halkalı "büyük keşif" öğeleri (`is_big`) ayrıca işaretlenmez; halkayı oyun çizer.
- **Adlandırma:** dosya adı öğe id'si (`rainbow.png`), küçük harf. Liste: ASSET_LIST.md. Yanlış adlı dosyayı
  `test_asset_filenames_known` testi yakalar.

## Fokurdi (maskot)

Bugün tamamen kodla çiziliyor (`scripts/ui/Fokurdi.gd`). Son çizim gelince kesme (cutout) ya da iskelet animasyonu
ile değiştirilecek; bu iş çizimle birlikte yapılır.

- **Görünüm (spec §2):** yuvarlak, hafif yamuk bakır kazan; iki iri göz; yanaklar; iki küçük kulp-kol; kısa ayaklar.
  Ağzı kazanın ağzı.
  - Renkler: gövde `#c8743b`, gövde gölgesi `#a65a2a`, parlama `#e9a46a`, ağız kenarı `#6e3a1c`.
  - Oyundaki boyutu yaklaşık 380×360 px. Teslim 2 katı (yaklaşık 760×720), ayrı katmanlar halinde.
- **Katmanlar:**
  - gövde, ağız kenarı (arka ve ön), sıvı yüzeyi
    - **Sıvı beyaz ya da gri tonlarda çizilir.** Oyun onu boyar: Renk Kazanı'nda karışan renk, keşifte değişen renk.
  - göz akı ve göz bebeği ayrı (bebek, sürüklenen malzemeye bakar)
  - göz kapağı: kırpma, kısma, göz kırpma
  - yanaklar
  - ağız ve sıvı açıklığı: kapalı, yarı açık, ağzı sonuna kadar açık (malzeme yaklaşınca ağzını açar)
  - kulp-kollar (sevinçte sallanır), ayaklar
- **İfadeler (durumlar):**
  - idle: göz kırpar, hafif fokurdar
  - hungry: "Hmm, ne atsak?"
  - mixing: döner, karıştırır
  - discover: zıplar, kabarcık patlaması
  - sneeze: "Hapşu!" ve duman; komik olmalı, ceza gibi değil
  - known: göz kırpar, "Bunu biliyoruz!"
  - sleepy: süre dolunca uyur
  - happy
  - Hareketi (zıplama, ezilip uzama, dönme) kod yapar; çizimden yalnız pozlar ve yüz ifadeleri gerekir.
- **Şapka yeri:** sağ üstte, ağız kenarının üstü; oyun şapkayı yaklaşık 14° sağa yatırır.

## Müşteriler: `art/customers/<id>.png`

- **Ölçü:** 512×512 PNG, saydam. Oyunda kapı içinde yaklaşık 220×200 px.
- **Duruş:** baş-gövde ya da tam boy; yüzü sola, kazana dönük (kapı ekranın sağında).
- **Renk:** `data/customers.csv`'deki `color` sütunu karakterin ana rengi olsun.
- Ressam Kedi (`cat`) Renk Kazanı'nda da görünür.

## Şapkalar: `art/hats/<id>.png`

- **Ölçü:** 256×256 PNG, saydam. Düz çizilir, eğmeyi oyun yapar.
- Şapkanın alt kenarı tuvalin alt ortasına yakın olsun; Fokurdi'nin başına oturur.
- Gardırop kartında da aynı resim görünür (yaklaşık 90 px).
- Paket şapkaları (Uzay Şapkası, Ahtapot Şapka, Kâşif Şapkası) paketin konusundan.

## Arka planlar: `art/backgrounds/<tema>.png`

- **Ölçü:** 2560×1440 PNG (oyun ekranının 2 katı), saydamlık yok.
- **Kırpma:** oyun resmi ekranı dolduracak kadar büyütür, taşan kenarları eşit kırpar.
  - 4:3 tablette her iki yandan yaklaşık %8 gider.
  - Çok geniş telefonda (19,5:9) üstten ve alttan yaklaşık %5 gider.
  - Önemli her şey ortadaki yaklaşık 1920×1180'lik alanda kalsın.
- **Yerleşim** (1280×720 ekrana göre; 2560'lık çizimde iki katı):
  - üstte düğmeler (y < 130)
  - solda kategori düğmeleri (x < 170)
  - ortada Fokurdi (x ≈ 380–730)
  - sağda müşteri kapısı (x ≈ 990–1235); kapıyı oyun çizer, arka plana çizilmez
  - alttaki %26 tezgâh; raf paneli büyük kısmını örter
  - Fokurdi'nin ve kapının arkası sakin kalsın: düşük kontrast, az ayrıntı.
- **Temalar:**

| Tema | Ekran | Hava |
|---|---|---|
| `home` | Ev Laboratuvarı | sıcak mutfak-laboratuvar: pencere, şişeli raflar |
| `color` | Renk Kazanı | pastel boya atölyesi |
| `space` | Uzay Laboratuvarı | koyu lacivert, yıldızlar |
| `ocean` | Okyanus Laboratuvarı | açık mavi su altı, ışık huzmeleri, yosun |
| `dino` | Dinozor Laboratuvarı | tarih öncesi orman, uzakta sevimli volkan |
| `map` | Harita | gökyüzü ve tepeler (kartlar üstünde durur) |
| `night` | Ebeveyn Alanı | sakin, soluk |
| `plain` | Tarif Kitabı ve Gardırop | sade sıcak degrade ve zemin |
| `bakery`, `winter`, `forest` | taslak paketler | onaylanınca |

- `space` tek koyu temadır; o ekranda bazı yazılar açık renk olur. Son çizim açık renkli olursa
  `Background.is_dark` güncellenir.
- **Hareketli öğeler:** uzayda yanıp sönen yıldızlar, okyanusta kabarcıklar ve yosunlar, mutfakta buhar. Bunlar bugün
  kodla çiziliyor; PNG arka plan gelince o temada durur. İstenirse sonra ayrı küçük parçalar olarak eklenir.

## Uygulama simgesi: `art/icon/*.svg`

- Bugünkü yer tutucu SVG'lerle aynı tuval ve güvenli alan kullanılır:
  - `icon_foreground`, `icon_background`: Android uyarlanabilir simge
  - `icon_monochrome`: Android 13 temalı simge
  - `icon_square`: iOS, 1024, saydamlık yok
- Değişince: `godot --headless --path . -s res://tools/MakeIcons.gd` iOS PNG'sini yeniden üretir.
- Mağazanın öne çıkan görseli ve çerçeveli ekran görüntüleri oyundan üretilir: Screenshots ve `tools/make_store_art.py`.
  Çizimler gelince yeniden çalıştırılır.

## Teslimden sonra

1. Dosyaları klasörlerine koyun:
   - `art/items/`
   - `art/customers/`
   - `art/hats/`
   - `art/backgrounds/`
2. İçe aktarın: projeyi Godot editöründe bir kez açın ya da `godot --headless --path . --import`.
   Dışa aktarma da içe aktarır.
3. `godot --headless --path . res://tools/AssetList.tscn`: ASSET_LIST.md'de gelenler ✅ olur.
4. `./run_tests.ps1`: yanlış adlı dosya, eksik içe aktarma ve benzeri hatalar.
5. Görüntü alın ve bakın:
   - `godot --path . res://tools/Screenshots.tscn -- --out=<klasör>`
   - tablet için `--size=1280x960`
   - Kontrol: siluetler (sipariş, ipucu, kitap), raf, keşif penceresi.

## Öncelik sırası

1. Fokurdi ve uygulama simgesi (her ekranda ve mağazada).
2. Ev Laboratuvarı:
   - 72 ikon
   - `home` arka planı
   - Ev'in müşterileri
   - ücretsiz şapkalar
3. Renk Kazanı arka planı ve Ressam Kedi.
4. Haritanın, kitabın ve Ebeveyn Alanı'nın arka planları.
5. Ücretli paketler yayın sırasıyla: Uzay, Okyanus, Dinozor, Tatlı Mutfağı, Kış, Sihirli Orman. Her biri için:
   - 46 ikon
   - arka plan
   - paketin müşterileri
   - paket şapkası

Emojiler yer tutucu olarak kaldığı için sıra esnektir. Kapalı testten önce en azından 1. ve 2. madde önerilir, çünkü
çocukların ilk izlenimi Ev Laboratuvarı'dır.
