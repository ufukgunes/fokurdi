# Bekleyen paket önerileri

Üç öneri hazır, her biri kendi dalında. Ayrı ayrı ya da birlikte onaylanabilir: birbirine bağlı değiller,
üçü tek ağaçta birlikte de denendi (3723 test geçti). Her yeni laboratuvar maymun testiyle gerçek arayüzde de
oynatıldı (paket satın alınmış gibi, Türkçe ve İngilizce, 120'şer saniye; hata yok).
Tam belgeler dallarda; nasıl okunacağı aşağıda.

## Yan yana

| | 🍰 Tatlı Mutfağı | 🧊 Kış Laboratuvarı | 🧚 Sihirli Orman |
|---|---|---|---|
| Dal | `proposal/tatli-mutfagi` | `proposal/kis-laboratuvari` | `proposal/sihirli-orman` |
| Kapıdaki öğrenme metni | Pişirme, ölçme, eriyen ve donan şeyler | Buz, kar, kutup hayvanları ve ısı | Masal öğeleri, bitkiler ve mantarlar |
| Keşif | 45 | 45 | 45 |
| Başlangıç öğesi | ⬜ Şeker | 🌨️ Kış | 🪄 Sihir |
| Deneme tarifleri (paketi almayan çocuk da bulur) | 🍨 Dondurma, 🥞 Pankek, 🍓 Çilek | 🐧 Penguen, 🛷 Kızak, ⛸️ Buz Pateni | 🍄 Mantar, 🐛 Tırtıl, 🍂 Sonbahar Yaprakları |
| Müşteriler (7'şer sipariş) | 🐭 Aşçı Fare, 🦒 Susamış Zürafa | 🦡 Uykucu Porsuk, 🦫 Sporcu Kunduz | 🧙 Unutkan Büyücü, 🦝 Meraklı Rakun |
| Şapka | 🧁 Kek Şapka | 🐧 Penguen Şapka | 🍄 Mantar Şapka |
| Evde deney | 🍫 Avuçta Eriyen Çikolata | 🧦 Kazaklı Buz | 🧪 Renk Değiştiren İksir |
| Denge: keşif başına deneme (0–10 · 10–20 · 20–35 keşif) | 25,5 · 71,9 · 199,4 | 22,5 · 67,4 · 203,6 | 22,8 · 67,4 · 195,8 |
| Bilgi kartı uzunluğu: ortanca TR / EN, en uzun | 76 / 78, 100 | 86 / 90, 100 | 90 / 92, 100 |
| Yeni seslendirme kaydı (dil başına) | 106 | 106 | 106 |
| Emoji yazı tipi (bugün 714 KB) | 826 KB | 809 KB | 823 KB |

Karşılaştırma için yayındakiler:

- Denge: Okyanus 25,7 · 76,7 · 208,4; Dinozor 25,9 · 69,9 · 201,9. Üç öneri de aynı eğride.
- Bilgi kartları: ortanca 55–66, en uzunlar 96–107 karakter. Önerilerin bilgileri iki parçalı (örneğin masal + gerçek bilim),
  bu yüzden ortanca daha yüksek.
- Üçü birlikte gelirse: emoji yazı tipi yaklaşık 1 MB, seslendirme dil başına 520'den 838 kayda çıkar.

## Fiyat

Her paket tek başına 1,99 USD (karar #49). Sonsuz Kazan (tüm paketler) bugün 4,99 USD.
Önerim: ücretli paket sayısı dörde çıkınca 5,99, beşe çıkınca 6,99, altıya çıkınca 7,99 USD.
Her durumda paketleri ayrı ayrı almaktan ucuz kalır (dört paket 7,96, altı paket 11,94 USD).

## Kararını beklediğim noktalar

Her belgenin sonunda ayrıntılı hâli var. Kısaca:

**Tatlı Mutfağı**

- ⬜ Şeker ikonu yer tutucu (emojide şeker yok); son çizimde küp şeker olur.
- 🍧 **Karsambaç** adı yerel ve tarife uygun, ama bazı çocuklar bilmeyebilir. Seçenek: "Karlı Şerbet".
- İki zayıf tarif: 🎁 Hediye = Parti + Robot, 🌽 Mısır = Şeker + Filiz.
- 🐭 Aşçı Fare mutfakta: bazı ebeveynler yadırgayabilir. Seçenek: 🐻 Ayı.

**Kış Laboratuvarı**

- 🐧 Penguen hem Ev'deki bir müşteri hem Kış'ta keşif ve şapka. Seçenek: şapka 🧣 atkı olur.
- İglo yok (emojisi yok); Noel ve yılbaşı öğeleri bilerek konmadı.
- Bazı ikonlar yaklaşık: 🐳 Beluga, 🏯 Buz Sarayı. Son çizimde her biri kendi resmini alır.

**Sihirli Orman**

- Masal içeriği yumuşak tutuldu: cin ve nazar boncuğu yok, cadı yalnız bir bilgi kartında masal olarak geçiyor.
- Bilgiler iki parçalı (masal + gerçek bilim). İstersen tek fikre indiririm: kayıt kısalır, masal ile bilim arasındaki bağ zayıflar.
- Peri Halkası ve Ateş Böceği yok (emojisi yok); çizimlerle eklenebilir.
- Bazı ikonlar yaklaşık: 🍄‍🟫 Peri Bacası, 🥜 Fındık.

## Belgeleri okumak

Tarifler, siparişler ve açık soruların tamamı dallardaki belgelerde. Dal değiştirmeden okumak için:

```
git show proposal/tatli-mutfagi:docs/proposals/tatli-mutfagi.md
git show proposal/kis-laboratuvari:docs/proposals/kis-laboratuvari.md
git show proposal/sihirli-orman:docs/proposals/sihirli-orman.md
```

VS Code'da sol alttaki dal adına tıklayıp dalı seçmek de olur; okuduktan sonra `main`'e dön.

## Oyunda denemek

1. Dalı aç ve `data/packs.csv`'de paketin durumunu `soon` yerine `paid` yap.
2. Editörde çalıştır. Laboratuvardaki 🔒 düğmesiyle Ebeveyn Alanı'na geç, paket listesinden satın al.
   Editörde ödeme sahtedir.
3. Denedikten sonra `data/packs.csv` değişikliğini geri al.

Mağaza görüntüleri aracı taslak paketleri kendisi açar: `godot --path . res://tools/Screenshots.tscn -- --out=<klasör>`
(her dalda o paketin laboratuvar, kitap ve bilgi kartı görüntüleri de çıkar).

## Onay gelince

Hangi paketleri onayladığını yazman yeterli. Onaylanan dalı ana dala birleştiririm, paketi `paid` yaparım;
mağaza metni, kapalı test rehberi, cihaz testi ve seslendirme rehberini Okyanus'taki gibi güncellerim.
Mağaza konsolunda ürünü açmak (`pack_bakery`, `pack_winter`, `pack_forest`) sende: `docs/CONSOLE_FORMS.md`.
