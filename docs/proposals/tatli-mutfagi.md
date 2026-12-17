# Tatlı Mutfağı (öneri dalı `proposal/tatli-mutfagi`)

> **Durum: onay bekliyor.** `data/packs.csv`'de `bakery` hâlâ `soon`: oyunda "yakında" kapısı olarak görünür,
> içerik yalnız testlerde ve araçlarda taslak olarak doğrulanır. Onaylanırsa: durum `paid`, ürün `pack_bakery`
> (mağaza konsolunda ürünü açmak gerekir, docs/CONSOLE_FORMS.md), mağaza metni, kapalı test rehberi, cihaz testi
> ve seslendirme rehberi Okyanus'taki gibi güncellenir.
>
> **Seslendirme yükü:** dil başına 106 yeni kayıt (TR ve EN birlikte 212). Yayındaki dört laboratuvarla bugün 520.
> Bilgi kartları iki dilde de en çok 100 karakter (yayındaki paketlerin en uzunları 96–107);
> ortanca 76 (TR) ve 78 (EN), yayındakilerde 55–66.
>
> **Üç öneri birlikte de denendi:** 3723 test, akış ve maymun testi geçti. Emoji yazı tipi üçüyle yaklaşık 1 MB
> (bugün 714 KB). Yedi laboratuvarda taşan kitap başlığı ve 13 şapkada taşan dolap ana dalda düzeltildi.

Haritada "yakında" görünen 🍰 Tatlı Mutfağı paketinin tam içeriği.

## Özet

- **45 keşif** (Uzay 46, Okyanus 45, Dinozor 45). Başlangıç öğesi ⬜ **Şeker** (Okyanus'taki Deniz Altı,
  Dinozor'daki Fosil gibi).
- **3 deneme tarifi** Ev malzemeleriyle, paketi almamış çocuk da bulur: 🍨 Dondurma (kar + bal),
  🥞 Pankek (yumurta + buğday), 🍓 Çilek (çiçek + bahçe: çilek bir çiçekten olur).
- Konular (`learn.bakery`: "Pişirme, ölçme, eriyen ve donan şeyler"):
  - **Hâl değişimi:** şeker ateşte karamel olur, suda çözünüp şurup olur; çikolata erir; dondurma donar.
  - **Ölçme:** Terazi, Mutfak Saati; Termometre = Dondurma + Sıcak Çikolata (soğuk + sıcak).
  - **Meyveler nerede yetişir:** Çilek + ağaç / orman / güneş / ada → Kiraz, Yaban Mersini, Üzüm, Muz.
  - **Fırında kabarma**, mısırın patlaması (bilgi kartlarında).
- Yerel tatlar: 🥯 **Simit** = Ekmek + Şurup (simit hamuru pekmezli suya batırılır), 🍧 **Karsambaç** = Şurup + Kar
  (kara pekmez dökülerek yapılan eski bir Anadolu tatlısı; İngilizcede "Snow Cone").
- **2 müşteri, 14 sipariş** (en az 20–30 keşif):
  - 🐭 Aşçı Fare: fırından çıkanlar (kurabiye, kek, simit, krem karamel, turta, kruvasan, doğum günü pastası).
  - 🦒 Susamış Zürafa: içecekler ve soğuk tatlılar (limonata, meyve suyu, karsambaç, külah dondurma,
    meyve kokteyli, sıcak çikolata, karpuz).
- **Şapka:** 🧁 Kek Şapka (paketle gelir). **Deney kartı:** 🍫 Avuçta Eriyen Çikolata (çikolata bulununca açılır).
  - Avuçta tutulan parça erir, tabaktaki katı kalır: vücut ısısı.
  - Ateş, ocak ve sıcak su yok.
- **Arka plan:** pastel pembe-krem degrade, damalı fayans şeridi, üstte renkli parti flaması.
  - Fokurdi ile müşteri kapısı arasında, kapak camı turuncu yanan bir fırın var; üstünden buhar süzülür.
  - Fırının üstündeki rafta kek standı ve kavanozlar.
  - Fırın ilk taslakta soldaydı; kategori düğmeleri ve tanıtım balonu örttüğü için taşındı.
- **Yer tutucu müzik:** `lab_bakery` (daha hızlı ve parlak: 104 vuruş).

## Denge (`tools/Balance.tscn -- --pack=<paket> --unreleased --focus`, ipucusuz rastgele deneme / keşif)

| | 0–10 | 10–20 | 20–35 | 35–50 |
|---|---|---|---|---|
| **Tatlı Mutfağı (bu dal)** | 25,5 | 71,9 | 199,4 | 846,3 |
| Okyanus | 25,7 | 76,7 | 208,4 | 908,7 |
| Dinozor | 25,9 | 69,9 | 201,9 | 883,4 |
| Uzay | – | 80,1 | 205,6 | 843,6 |

Yayındaki paketlerle aynı eğri; ayar gerekmedi.

- 18 öğenin ikinci (ya da üçüncü) tarifi var. Örneğin Karsambaç'a Şeker + Kar ve Şurup + Buz ile de ulaşılır,
  Meyve Suyu'na Çilek, Kiraz ya da Elma + Su ile.
- Hiçbir tarif çifti başka bir tarifle çakışmıyor.
- Her paket tarifinde en az bir paket öğesi var (deneme öğeleri hariç).

## Tarifler

| Öğe | Tarif(ler) |
|---|---|
| ⬜ Şeker (başlangıç) | – |
| 🍨 Dondurma (deneme) | ❄️ Kar + 🍯 Bal |
| 🥞 Pankek (deneme) | 🥚 Yumurta + 🌾 Buğday |
| 🍓 Çilek (deneme) | 🌻 Çiçek + 🏡 Bahçe |
| 🍬 Karamel | ⬜ Şeker + 🔥 Ateş |
| 🫗 Şurup | ⬜ Şeker + 💧 Su |
| 🍭 Lolipop | 🍬 Karamel + 🪵 Odun · 🍬 Karamel + 🌈 Gökkuşağı |
| 🍧 Karsambaç | 🫗 Şurup + ❄️ Kar · ⬜ Şeker + ❄️ Kar · 🫗 Şurup + 🧊 Buz |
| 🫘 Kakao Çekirdeği | 🍌 Muz + 🌲 Orman · 🍌 Muz + 🌳 Ağaç |
| 🍫 Çikolata | 🫘 Kakao Çekirdeği + ⬜ Şeker |
| ☕ Sıcak Çikolata | 🍫 Çikolata + 🫕 Minik Kazan · 🍫 Çikolata + ♨️ Buhar |
| 🌡️ Termometre | 🍨 Dondurma + ☕ Sıcak Çikolata · 🍧 Karsambaç + ☕ Sıcak Çikolata |
| 🍒 Kiraz | 🍓 Çilek + 🌳 Ağaç |
| 🍌 Muz | 🍓 Çilek + 🏝️ Ada |
| 🍋 Limon | 🍒 Kiraz + ☀️ Güneş |
| 🍉 Karpuz | 🍓 Çilek + 🕶️ Tatil · 🍓 Çilek + 🏖️ Plaj |
| 🫐 Yaban Mersini | 🍓 Çilek + 🌲 Orman |
| 🍇 Üzüm | 🍓 Çilek + ☀️ Güneş |
| 🍍 Ananas | 🍌 Muz + 🌵 Kaktüs |
| 🍏 Elma | 🍒 Kiraz + 🏡 Bahçe |
| 🥭 Mango | 🍌 Muz + ☀️ Güneş |
| 🥤 Limonata | 🍋 Limon + ⬜ Şeker · 🍋 Limon + 🫗 Şurup |
| 🧃 Meyve Suyu | 🍓 Çilek + 💧 Su · 🍒 Kiraz + 💧 Su · 🍏 Elma + 💧 Su |
| 🍹 Meyve Kokteyli | 🧃 Meyve Suyu + 🧊 Buz |
| 🍪 Kurabiye | 🌾 Buğday + ⬜ Şeker |
| 🧁 Kek | 🍞 Ekmek + ⬜ Şeker |
| 🍰 Çilekli Pasta | 🧁 Kek + 🍓 Çilek |
| 🎂 Doğum Günü Pastası | 🍰 Çilekli Pasta + 🔥 Ateş (mumlar) |
| 🎉 Parti | 🎂 Doğum Günü Pastası + 🏠 Ev · 🎂 Doğum Günü Pastası + 🏘️ Köy |
| 🎁 Hediye | 🎉 Parti + 🤖 Robot (oyuncak robot hediyesi) |
| 🎊 Konfeti | 🎉 Parti + 🌬️ Rüzgâr · 🎉 Parti + 💨 Hava |
| 🥯 Simit | 🍞 Ekmek + 🫗 Şurup |
| 🍩 Donut | 🥯 Simit + ⬜ Şeker · 🥯 Simit + 🍬 Karamel |
| 🍮 Krem Karamel | 🍬 Karamel + 🥚 Yumurta · ⬜ Şeker + 🥚 Yumurta |
| 🧇 Waffle | 🥞 Pankek + ⚙️ Metal (waffle makinesi) |
| 🥧 Turta | 🍒 Kiraz + 🍪 Kurabiye · 🍏 Elma + 🍪 Kurabiye |
| 🍦 Külah Dondurma | 🍨 Dondurma + 🍪 Kurabiye |
| 🌽 Mısır | ⬜ Şeker + 🌱 Filiz ("tatlı mısır") |
| 🍿 Patlamış Mısır | 🌽 Mısır + 🔥 Ateş |
| 🧑‍🍳 Pastacı | 🧁 Kek + ✨ Hayat Kıvılcımı · 🍪 Kurabiye + ✨ Hayat Kıvılcımı |
| 🏪 Pastane | 🧑‍🍳 Pastacı + 🏙️ Şehir · 🧑‍🍳 Pastacı + 🏠 Ev |
| ⚖️ Terazi | ⬜ Şeker + ⚙️ Metal |
| 🥄 Kaşık | 🍨 Dondurma + ⚙️ Metal |
| ⏲️ Mutfak Saati | 🧁 Kek + ⌛ Kum Saati |
| 🧺 Piknik Sepeti | 🍓 Çilek + 🪵 Odun · 🍓 Çilek + 🪺 Yuva |
| 🥐 Kruvasan | 🧑‍🍳 Pastacı + 🍞 Ekmek |

## Siparişler

| Müşteri | İstek | En az keşif | Yıldız |
|---|---|---|---|
| 🐭 Aşçı Fare | 🍪 "Fırından mis gibi kokan, çıtır bir şey istiyorum!" | 20 | 1 |
| | 🧁 "Fırında kabaran küçük bir tatlı yapar mısın?" | 20 | 1 |
| | 🥯 "Kahvaltıda susamlı, halka gibi bir şey yemek istiyorum!" | 22 | 2 |
| | 🍮 "Tabakta titreyen, karamelli bir tatlı var mı?" | 24 | 2 |
| | 🥧 "İçi meyveli, kenarı çıtır bir tatlı istiyorum." | 26 | 2 |
| | 🥐 "Kat kat, hilal şeklinde bir hamur işi istiyorum!" | 26 | 2 |
| | 🎂 "Bugün benim doğum günüm! Mumlu bir pasta olur mu?" | 30 | 3 |
| 🦒 Susamış Zürafa | 🥤 "Çok susadım! Hem ekşi hem tatlı bir içecek istiyorum." | 20 | 1 |
| | 🧃 "Meyveden yapılmış bir içecek lütfen!" | 20 | 1 |
| | 🍧 "Hava çok sıcak! Kardan yapılmış bir tatlı var mı?" | 22 | 2 |
| | 🍦 "Külahta dondurma istiyorum, erimeden yiyeceğim!" | 24 | 2 |
| | 🍹 "Buzlu, meyveli bir içecek yapar mısın?" | 24 | 2 |
| | ☕ "Üşüdüm! Sıcacık, tatlı bir içecek istiyorum." | 26 | 2 |
| | 🍉 "Yaz geldi! Dışı yeşil, içi kırmızı kocaman bir meyve istiyorum!" | 28 | 3 |

## Kararını beklediğim noktalar

1. **Paket sırası:** Tatlı Mutfağı dördüncü ücretli paket olur.
   - Karar #66'da "Sonsuz Kazan (tüm paketler) 4,99 USD'de kalır, dördüncü paketle gözden geçirilir" demiştim.
   - Önerim: tek paket 1,99 USD kademesinde kalsın, Sonsuz Kazan 5,99 USD'ye çıksın. Hâlâ dört paketin ayrı ayrı
     fiyatından (7,96 USD) ucuz olur; spec'teki 6,99–9,99 aralığına daha çok paket gelince çıkılır.
2. **Şeker ikonu:** emojide şeker yok; yer tutucu ⬜ (küp şeker). Rafta boş bir kare gibi görünebilir; son çizimde
   küp şeker çizilecek. 🧂 Okyanus'taki Tuz'da kullanılıyor.
3. **Adlar:** 🍧 **Karsambaç** (yerel ve tarife uygun, ama bazı çocuklar bilmeyebilir; seçenek: "Karlı Şerbet").
   İngilizcede Simit = "Sesame Bagel", Krem Karamel = "Caramel Custard".
4. **Zayıf tarifler:** 🎁 Hediye = Parti + Robot (oyuncak robot hediyesi), 🌽 Mısır = Şeker + Filiz ("tatlı mısır").
   - Her paket tarifinde bir paket öğesi olmak zorunda olduğu için Mısır'ı Ev öğeleriyle yapamıyoruz.
   - Meyveler "Çilek + nerede yetişir" kalıbını izliyor: Muz = Çilek + Ada, Üzüm = Çilek + Güneş.
5. **Müşteriler:** 🐭 Aşçı Fare ve 🦒 Susamış Zürafa. Fare mutfakta: bazı ebeveynler yadırgayabilir, ama bilinen
   bir çocuk masalı motifi. Seçenek: 🐻 Ayı ya da 🐧 Penguen (Penguen Kış paketine saklanabilir).
6. Emoji yazı tipi alt kümesi taslakla birlikte 714 → 826 KB büyür (pakete girer).

## Görüntüler

`godot --path . res://tools/Screenshots.tscn -- --out=<klasör>` bu dalda `12h_bakery_lab`, `12i_bakery_book` ve
`12j_bakery_info` (Patlamış Mısır bilgi kartı) görüntülerini de üretir.
