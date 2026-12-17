# Kış Laboratuvarı (öneri dalı `proposal/kis-laboratuvari`)

> **Durum: onay bekliyor.** `data/packs.csv`'de `winter` hâlâ `soon`: oyunda "yakında" kapısı olarak görünür,
> içerik yalnız testlerde ve araçlarda taslak olarak doğrulanır. Onaylanırsa: durum `paid`, ürün `pack_winter`
> (mağaza konsolunda ürünü açmak gerekir, docs/CONSOLE_FORMS.md), mağaza metni, kapalı test rehberi, cihaz testi
> ve seslendirme rehberi Okyanus'taki gibi güncellenir.
>
> **Seslendirme yükü:** dil başına 106 yeni kayıt (TR ve EN birlikte 212). Yayındaki dört laboratuvarla bugün 520.
> Bilgi kartları iki dilde de en çok 100 karakter (yayındaki paketlerin en uzunları 96–107);
> ortanca 86 (TR) ve 90 (EN), yayındakilerde 55–66.
>
> **Üç öneri birlikte de denendi:** 3723 test, akış ve maymun testi geçti. Emoji yazı tipi üçüyle yaklaşık 1 MB
> (bugün 714 KB). Yedi laboratuvarda taşan kitap başlığı ve 13 şapkada taşan dolap ana dalda düzeltildi.

Haritada "yakında" görünen 🧊 Kış Laboratuvarı paketinin tam içeriği. Kapıdaki öğrenme metni zaten
"Buz, kar, kutup hayvanları ve ısı"; içerik buna göre kuruldu.
Tatlı Mutfağı önerisinden bağımsızdır: iki öneri ayrı ayrı ya da birlikte onaylanabilir. İkon ve tarif çakışması yok
(öneri yazılırken iki taslak birlikte denetlendi).

## Özet

- **45 keşif** (Uzay 46, Okyanus 45, Dinozor 45). Başlangıç öğesi 🌨️ **Kış** (Okyanus'taki Deniz Altı gibi):
  Kış + Ev malzemesi = kışın hâli (Kış + Kurbağa = Kış Uykusu, Kış + Buhar = Kar Maymunu).
- **3 deneme tarifi** Ev malzemeleriyle, paketi almamış çocuk da bulur:
  🐧 Penguen (kuş + buz), 🛷 Kızak (kar + odun), ⛸️ Buz Pateni (buz + metal).
- **Konular:**
  - **Sıcak tutmak (yalıtım):** Koyun → Yün → Atkı, Eldiven, Yün Çorap, Mont.
    - Bilgi kartları aynı fikri işler: aradaki hava ısıyı zor geçirir.
    - Deney kartı da bunu evde gösterir.
  - **Kutup hayvanları ve kışa uyum:**
    - Kutup tilkisinin kışın beyazlaması.
    - Kutup ayısının siyah derisi.
    - Kış uykusu, yarasalar.
    - Kuğuların göçü.
  - **Kutuplar:** Kutup Ayısı + Penguen = Kutuplar ("hiç karşılaşmazlar: biri kuzeyde, biri güneyde").
  - **Kış sporları:** kızak, paten, kayak, snowboard, hokey, curling, teleferik, madalya.
  - **Kış sofrası:** kestane, çorba, demlik, közde patates, mandalina.
  - **Kış bilimi:**
    - Nefes Buharı (soğukta nefesimizi neden görürüz).
    - Büyüteçle kar taneleri.
    - Yollara tuz.
    - Mum.
- **Paketler birbirinden bağımsız:** bütün Kış tarifleri yalnız Ev ve Kış malzemesi kullanır. Testte denetlenir.
- **2 müşteri, 14 sipariş** (en az 20–30 keşif):
  - 🦡 Uykucu Porsuk: sıcak tutan şeyler (çorap, atkı, çorba, demlik, mum, oyuncak ayı, mont).
  - 🦫 Sporcu Kunduz: kış sporları (kayak, hokey, curling, snowboard, teleferik, kızak köpeği, madalya).
- **Şapka:** 🐧 Penguen Şapka (paketle gelir; Okyanus'taki Ahtapot Şapka gibi).
- **Deney kartı:** 🧦 Kazaklı Buz (yün bulununca açılır).
  - Çoraba sarılı buz küpü açıktakinden geç erir: yün yalnız sıcağı değil soğuğu da tutar.
  - Ateş ve sıcak su yok.
  - Var olan "Buz Yarışı" (güneş ile gölge) kartından farklı bir fikir.
- **Arka plan:** açık mavi gökyüzü, soluk karlı tepeler, yağan kar.
  - Fokurdi ile müşteri kapısı arasında karlı bir çam var; altta karlı zemin.
- **Yer tutucu müzik:** `lab_winter` (parlak, yankılı).

## Denge (`tools/Balance.tscn -- --pack=<paket> --unreleased --focus`, ipucusuz rastgele deneme / keşif)

| | 0–10 | 10–20 | 20–35 | 35–50 |
|---|---|---|---|---|
| Kış, ilk taslak (18 ikinci tarif) | 14,5 | 44,4 | 139,6 | 661,2 |
| Kış, 11 "Kış + X" ikinci tarifi çıkınca | 20,6 | 62,0 | 184,0 | 713,3 |
| **Kış (bu dal)** | 22,5 | 67,4 | 203,6 | 772,7 |
| Okyanus | 25,7 | 76,7 | 208,4 | 908,7 |
| Dinozor | 25,9 | 69,9 | 201,9 | 883,4 |

İlk taslak fazla kolaydı: başlangıç öğesi Kış neredeyse her Ev malzemesiyle bir şey yapıyordu.

- Kış ile başlayan ikinci tarifler çıkarıldı.
- Çorba ve Beluga bir basamak geriye alındı:
  - Çorba = Havuç + Minik Kazan.
  - Beluga = Kutup Ayısı + Deniz (ikisi de Kuzey Kutbu denizinde).
- Kalan 4 ikinci tarif:
  - Kızak Köpeği = Kurt + Ev
  - Közde Patates = Patates + Kamp Ateşi
  - Teleferik = Kayak + Metal
  - Kızak Çanı = Kızak + Metal
- Hiçbir tarif çifti başka bir tarifle çakışmıyor; her paket tarifinde en az bir paket öğesi var (deneme öğeleri hariç).

## Tarifler

| Öğe | Tarif(ler) |
|---|---|
| 🌨️ Kış (başlangıç) | – |
| 🐧 Penguen (deneme) | 🐦 Kuş + 🧊 Buz |
| 🛷 Kızak (deneme) | ❄️ Kar + 🪵 Odun |
| ⛸️ Buz Pateni (deneme) | 🧊 Buz + ⚙️ Metal |
| 🐻‍❄️ Kutup Ayısı | 🌨️ Kış + 🧊 Buz |
| 🦌 Ren Geyiği | 🌨️ Kış + 🐪 Deve |
| 🐺 Kurt | 🌨️ Kış + 🌲 Orman |
| 🐕 Kızak Köpeği | 🐺 Kurt + 🛷 Kızak · 🐺 Kurt + 🏠 Ev |
| 🦊 Kutup Tilkisi | 🐺 Kurt + ❄️ Kar |
| 🐒 Kar Maymunu | 🌨️ Kış + ♨️ Buhar |
| 🦢 Kuğu | 🌨️ Kış + 🐦 Kuş |
| 🐳 Beluga | 🐻‍❄️ Kutup Ayısı + 🌊 Deniz |
| 💤 Kış Uykusu | 🌨️ Kış + 🐸 Kurbağa |
| 🦇 Yarasa | 💤 Kış Uykusu + 🪨 Taş |
| 🌐 Kutuplar | 🐻‍❄️ Kutup Ayısı + 🐧 Penguen |
| 🐑 Koyun | 🌨️ Kış + ☁️ Bulut |
| 🐂 Misk Öküzü | 🐑 Koyun + 🏔️ Karlı Dağ |
| 🧶 Yün | 🐑 Koyun + 🕸️ Örümcek Ağı |
| 🧣 Atkı | 🧶 Yün + 🌬️ Rüzgâr |
| 🧤 Eldiven | 🧶 Yün + 🥶 Soğuk |
| 🧦 Yün Çorap | 🧶 Yün + 🥾 Bot |
| 🧥 Mont | 🧶 Yün + 💨 Hava |
| 🥾 Bot | 🌨️ Kış + 🟤 Çamur |
| 🐐 Dağ Keçisi | 🐑 Koyun + ⛰️ Dağ |
| 👵 Örgücü Nine | 🧶 Yün + ✨ Hayat Kıvılcımı |
| 🧸 Oyuncak Ayı | 🐻‍❄️ Kutup Ayısı + 🧶 Yün |
| 🎿 Kayak | 🛷 Kızak + 🏔️ Karlı Dağ |
| ⛷️ Kayakçı | 🎿 Kayak + ✨ Hayat Kıvılcımı |
| 🏂 Snowboardcu | 🎿 Kayak + 🌊 Deniz |
| 🏒 Buz Hokeyi | ⛸️ Buz Pateni + 🪵 Odun |
| 🥌 Curling Taşı | ⛸️ Buz Pateni + 🪨 Taş |
| 🚠 Teleferik | ⛷️ Kayakçı + ⛰️ Dağ · 🎿 Kayak + ⚙️ Metal |
| 🥇 Madalya | 🏂 Snowboardcu + ⛷️ Kayakçı |
| 🔔 Kızak Çanı | 🛷 Kızak + 🦌 Ren Geyiği · 🛷 Kızak + ⚙️ Metal |
| 🌰 Kestane | 🌨️ Kış + 🐿️ Sincap |
| 🍲 Çorba | 🥕 Havuç + 🫕 Minik Kazan |
| 🫖 Demlik | 🌨️ Kış + 🍵 Çay |
| 🥔 Patates | 🌨️ Kış + 🟫 Toprak |
| 🍠 Közde Patates | 🥔 Patates + 🔥 Ateş · 🥔 Patates + 🏕️ Kamp Ateşi |
| 🍊 Mandalina | 🌨️ Kış + ☀️ Güneş |
| 🥕 Havuç | 🌨️ Kış + ⛄ Kardan Adam |
| 🕯️ Mum | 🌨️ Kış + 🔥 Ateş |
| 🔍 Büyüteç | 🌨️ Kış + 🪟 Cam |
| 🚜 Kar Küreme Aracı | 🌨️ Kış + 🏙️ Şehir |
| 🏯 Buz Sarayı | 🌨️ Kış + 🏰 Kale |
| 😮‍💨 Nefes Buharı | 🌨️ Kış + 💨 Hava |

## Siparişler

| Müşteri | İstek | En az keşif | Yıldız |
|---|---|---|---|
| 🦡 Uykucu Porsuk | 🧦 "Ayaklarım buz gibi! Yumuşacık bir şey giyebilir miyim?" | 20 | 1 |
| | 🧣 "Rüzgâr boynumu üşütüyor. Ne sarabilirim?" | 20 | 1 |
| | 🍲 "Kaşıkla içilen sıcacık bir yemek istiyorum." | 22 | 2 |
| | 🫖 "Misafirlerime sıcak çay demlemek istiyorum!" | 24 | 2 |
| | 🕯️ "Kış geceleri çok uzun. Küçük bir ışık lazım." | 24 | 2 |
| | 🧸 "Kış uykusunda sarılacak yumuşak bir arkadaş istiyorum." | 26 | 2 |
| | 🧥 "Dışarısı çok soğuk! İçi havayla dolu, kabarık bir şey giymek istiyorum." | 28 | 3 |
| 🦫 Sporcu Kunduz | 🎿 "Karlı tepeden kayarak inmek istiyorum!" | 20 | 1 |
| | 🏒 "Donmuş gölde sopayla oynanan bir oyun var mı?" | 22 | 2 |
| | 🥌 "Buzun üstünde kayan ağır bir taş lazım!" | 24 | 2 |
| | 🏂 "Karda sörf yapmak istiyorum!" | 26 | 2 |
| | 🚠 "Dağın tepesine yürümeden nasıl çıkarım?" | 26 | 2 |
| | 🐕 "Kızağımı çekecek güçlü bir arkadaş arıyorum." | 28 | 2 |
| | 🥇 "Yarışı kazandım! Boynuma ne takacaksın?" | 30 | 3 |

## Kararını beklediğim noktalar

1. **Yayın sırası:** Tatlı Mutfağı ile birlikte onaylanırsa beş ücretli paket olur.
   - Sonsuz Kazan fiyatı Tatlı Mutfağı önerisinde konuşuluyor: dört paketle 5,99 USD öneriliyor. Beş paketle
     6,99 USD (spec'teki aralığın başı) önerim.
   - Her paket kendi başına 1,99 USD.
2. **Penguen hem müşteri hem öğe:** Ev'deki "Üşüyen Penguen" müşterisi duruyor; Kış'ta penguen bir keşif ve şapka.
   - Kapının öğrenme ikonları zaten 🐧 içeriyordu.
   - Çocuk için tutarlı: penguen kışın laboratuvarında.
   - İstenirse şapka başka bir şey olabilir (ör. 🧣 atkı).
3. **İkon yakıştırmaları:** son çizimde her biri kendi resmini alır; emoji yalnız yer tutucu.
   - 🐳 Beluga (emoji mavi balina)
   - 🏯 Buz Sarayı (emoji Japon kalesi)
   - 🌐 Kutuplar
   - 😮‍💨 Nefes Buharı
   - 💤 Kış Uykusu
   - 🐂 Misk Öküzü
4. **İglo yok:** emojisi olmadığı için konmadı. Son çizimlerle eklenebilir: Kış + Ev = İglo.
5. **Kültürel öğeler:** Kestane (kış sokak lezzeti), Örgücü Nine, Demlik ve Mandalina var.
   - Yılbaşı ve Noel öğeleri bilerek konmadı (çam ağacı, Noel Baba).
6. Emoji yazı tipi alt kümesi taslakla birlikte 714 → 809 KB büyür (pakete girer). Tatlı Mutfağı da onaylanırsa
   ikisi birlikte yaklaşık 920 KB olur.

## Görüntüler

`godot --path . res://tools/Screenshots.tscn -- --out=<klasör>` bu dalda `12k_winter_lab`, `12l_winter_book` ve
`12m_winter_info` (Nefes Buharı bilgi kartı) görüntülerini de üretir.
