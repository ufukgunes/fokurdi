# Öneri: Okyanus Laboratuvarı (dal `proposal/okyanus-laboratuvari`)

Haritada "yakında" görünen 🐙 Okyanus paketinin tam içeriği. **Durumu hâlâ `soon`**: oyunda görünmez,
yalnız testler ve araçlar taslak olarak doğrular. Onaylanırsa yayına almak tek satır: `data/packs.csv`'de
`ocean` satırında `soon` → `paid` (ürün kimliği `pack_ocean` zaten tanımlı; mağazada ürünü açmak gerekir).
Yayına alma bu dalda geçici olarak denendi: akış ve maymun testleri geçti, kod değişikliği gerekmedi
(iki birim testi Okyanus'u örnek "yakında" paketi diye anıyordu; main'de düzeltildi, 0936ca7).

## Özet

- **45 keşif** (Uzay 46, Dinozor 45). Başlangıç öğesi 🫧 **Deniz Altı** (Dinozor'daki Fosil gibi).
- **3 deneme tarifi** Ev malzemeleriyle, paketi almamış çocuk da bulur: 🐙 Ahtapot (deniz + örümcek: sekiz bacak),
  🐬 Yunus (balık + hava: yunuslar hava solur), 🧂 Tuz (deniz + güneş: buharlaşma).
- Konular: deniz canlıları, besin zinciri (plankton → karides → balık), tuzlu su, yüzme ve batma, gemiler.
  Masal öğeleri (deniz kızı, üç dişli mızrak) bilgi kartında "masallarda" diye ayrılır.
- **2 müşteri, 14 sipariş:** 🦦 Dalgıç Su Samuru (deniz canlıları), 🦆 Denizci Ördek (gemiler).
- **Şapka:** 🐙 Ahtapot Şapka (paketle gelir). **Deney kartı:** 🥚 Yüzen Yumurta (tuzlu suda yumurta yüzer;
  tuz bulununca açılır, ateş ve sıcak su yok).
- **Arka plan:** açık mavi su, ışık huzmeleri, kenarlarda sallanan yosunlar, yükselen kabarcıklar, kum ve mercan.
  **Yer tutucu müzik:** `lab_ocean` (daha yavaş, daha uzun yankı).
- `learn.ocean` metni içerikle uyumlu hale getirildi: "gelgit" yerine "tuzlu su ve gemiler" (gelgit için Ay gerekir,
  o da Uzay paketinde; paketler birbirine bağımlı olmasın diye konmadı).

## Denge (`tools/Balance.tscn -- --pack=<paket> --unreleased --focus`, ipucusuz rastgele deneme / keşif)

| | 0–10 | 10–20 | 20–35 |
|---|---|---|---|
| Okyanus, ilk taslak | 41,9 | 116,7 | 274,4 |
| Okyanus, ikinci tariflerle (39 keşif) | 28,0 | 91,6 | 259,7 |
| Okyanus, 45 keşif (bu dal) | 25,7 | 75,9 | 213,6 |
| Dinozor (karşılaştırma) | 25,9 | 69,9 | 201,9 |

İlk taslakta başlangıç zordu: gemiler zinciri önce Çapa'yı ister. Var olan öğelere mantıklı ikinci tarifler eklendi
(Deniz Altı + balık / su / güneş / buz / hava / kuş / çamur; Çapa + ağaç; Gemi + hava). Hiçbir tarif çifti
başka bir tarifle çakışmıyor; her paket tarifinde en az bir paket öğesi var (deneme öğeleri hariç).

## Tarifler

| Öğe | Tarif(ler) |
|---|---|
| 🐙 Ahtapot (deneme) | 🌊 Deniz + 🕷️ Örümcek |
| 🐬 Yunus (deneme) | 🐟 Balık + 💨 Hava |
| 🧂 Tuz (deneme) | 🌊 Deniz + ☀️ Güneş |
| 🪸 Mercan | 🫧 Deniz Altı + 🪨 Taş |
| 🐠 Tropik Balık | 🐟 Balık + 🪸 Mercan · 🫧 Deniz Altı + 🐟 Balık |
| 🐡 Balon Balığı | 🐠 Tropik Balık + 💨 Hava · 🫧 Deniz Altı + 💨 Hava |
| 🎏 Gökkuşağı Balığı | 🐠 Tropik Balık + 🌈 Gökkuşağı |
| 🦠 Plankton | 🫧 Deniz Altı + ✨ Hayat Kıvılcımı |
| 🦐 Karides | 🦠 Plankton + 🐟 Balık |
| 🦞 Istakoz | 🦐 Karides + 🪨 Taş |
| 🦪 İstiridye | 🫧 Deniz Altı + 🟨 Kum · 🫧 Deniz Altı + 🟤 Çamur |
| ⚪ İnci | 🦪 İstiridye + 🟨 Kum |
| 🧽 Deniz Süngeri | 🪸 Mercan + 💧 Su |
| 🪼 Denizanası | 🐙 Ahtapot + 🪟 Cam · 🫧 Deniz Altı + 💧 Su |
| 🖋️ Mürekkep | 🐙 Ahtapot + 🌫️ Duman |
| 🏮 Fener Balığı | 🫧 Deniz Altı + 💡 Ampul |
| 🎋 Dev Yosun | 🫧 Deniz Altı + 🌳 Ağaç · 🫧 Deniz Altı + ☀️ Güneş |
| 🤿 Dalış Maskesi | 🫧 Deniz Altı + 🪟 Cam |
| ⚓ Çapa | 🫧 Deniz Altı + ⚙️ Metal |
| 🚢 Gemi | ⚓ Çapa + 🪵 Odun · ⚓ Çapa + 🌳 Ağaç |
| ⛵ Yelkenli | 🚢 Gemi + 🌬️ Rüzgâr · 🚢 Gemi + 💨 Hava |
| 🚤 Sürat Teknesi | 🚢 Gemi + ⚙️ Metal |
| ⛴️ Vapur | 🚢 Gemi + 🏙️ Şehir |
| 🛳️ Yolcu Gemisi | 🚢 Gemi + 🕶️ Tatil |
| 🛟 Can Simidi | 🚢 Gemi + 🍞 Ekmek |
| 🧑‍✈️ Kaptan | 🚢 Gemi + ✨ Hayat Kıvılcımı |
| 🕊️ Martı | 🚢 Gemi + 🐦 Kuş · 🫧 Deniz Altı + 🐦 Kuş |
| 🎣 Olta | 🚢 Gemi + 🪱 Solucan |
| 🪙 Hazine | ⚓ Çapa + 🟨 Kum |
| 🏴‍☠️ Korsan Gemisi | 🚢 Gemi + 🪙 Hazine |
| 🦜 Papağan | 🏴‍☠️ Korsan Gemisi + 🐦 Kuş |
| 🧜‍♀️ Deniz Kızı | 🫧 Deniz Altı + 🏰 Kale |
| 🔱 Üç Dişli Mızrak | 🧜‍♀️ Deniz Kızı + ⚙️ Metal |
| 🏄 Sörfçü | 🐬 Yunus + 🏖️ Plaj |
| 🏊 Yüzücü | 🛟 Can Simidi + 🌊 Deniz |
| 🦭 Fok | 🐬 Yunus + 🧊 Buz · 🫧 Deniz Altı + 🧊 Buz |
| ✈️ Deniz Uçağı | 🚢 Gemi + 🪁 Uçurtma |
| ⛱️ Plaj Şemsiyesi | 🏄 Sörfçü + ☀️ Güneş |
| 🔦 Dalış Feneri | 🤿 Dalış Maskesi + 💡 Ampul |
| 🛶 Kano | 🏄 Sörfçü + 🪵 Odun |
| 🩱 Mayo | 🏊 Yüzücü + 🏖️ Plaj |
| 🥽 Yüzücü Gözlüğü | 🏊 Yüzücü + 🪟 Cam |
| 🥥 Hindistan Cevizi | 🦜 Papağan + 🌳 Ağaç |
| 🪣 Kova | ⛱️ Plaj Şemsiyesi + 🟨 Kum |
| 💦 Su Sıçraması | 🐬 Yunus + 💧 Su |

## Kararını beklediğim noktalar

1. **Keşif sayısı:** önce 39'du; diğer paketlerle aynı fiyatta olacağı için 45'e tamamladım (Kano, Mayo, Yüzücü Gözlüğü,
   Hindistan Cevizi, Kova, Su Sıçraması). İstenirse bu altısı çıkarılabilir.
2. **İkon yakıştırmaları:** 🏮 Fener Balığı (fener = ışık), 🎏 Gökkuşağı Balığı, ⚪ İnci, 🎋 Dev Yosun, 🫧 Deniz Altı,
   🦠 Plankton. Son çizimlerde hepsi kendi resmini alır; emoji yalnız yer tutucu.
3. **Can Simidi = Gemi + Ekmek** Türkçe kelime oyunu (simit); İngilizcede "halka biçimli" diye anlaşılır.
4. **Korsan teması** (Hazine → Korsan Gemisi → Papağan) ve **masal öğeleri** (Deniz Kızı, Üç Dişli Mızrak) uygun mu?
5. Emoji yazı tipi alt kümesi taslaklarla birlikte 570 → 714 KB büyüdü (pakete girer).

## Görüntüler

`godot --path . res://tools/Screenshots.tscn -- --out=<klasör>` bu dalda `12e_ocean_lab`, `12f_ocean_book`,
`12g_ocean_info` görüntülerini de üretir.
