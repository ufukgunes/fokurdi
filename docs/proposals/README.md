# Paket önerileri

**Bekleyen öneri yok.** Son üç öneri, Tatlı Mutfağı, Kış Laboratuvarı ve Sihirli Orman, 2026-12-17'de onaylandı,
ana dala alındı ve yayında (karar #70). Açık sorular önerildiği gibi kapandı. Daha önce onaylananlar:
Okyanus Laboratuvarı (karar #66) ve Uzay başlangıç tarifleri.

Her önerinin tam belgesi bu klasörde: tarifler, siparişler, denge ölçümleri ve açık soruların gerekçeleri.

## Son yayına girenler yan yana

| | 🍰 Tatlı Mutfağı | 🧊 Kış Laboratuvarı | 🧚 Sihirli Orman |
|---|---|---|---|
| Belge | [tatli-mutfagi.md](tatli-mutfagi.md) | [kis-laboratuvari.md](kis-laboratuvari.md) | [sihirli-orman.md](sihirli-orman.md) |
| Ürün | `pack_bakery` | `pack_winter` | `pack_forest` |
| Kapıdaki öğrenme metni | Pişirme, ölçme, eriyen ve donan şeyler | Buz, kar, kutup hayvanları ve ısı | Masal öğeleri, bitkiler ve mantarlar |
| Keşif | 45 | 45 | 45 |
| Başlangıç öğesi | ⬜ Şeker | 🌨️ Kış | 🪄 Sihir |
| Deneme tarifleri (paketi almayan çocuk da bulur) | 🍨 Dondurma, 🥞 Pankek, 🍓 Çilek | 🐧 Penguen, 🛷 Kızak, ⛸️ Buz Pateni | 🍄 Mantar, 🐛 Tırtıl, 🍂 Sonbahar Yaprakları |
| Müşteriler (7'şer sipariş) | 🐭 Aşçı Fare, 🦒 Susamış Zürafa | 🦡 Uykucu Porsuk, 🦫 Sporcu Kunduz | 🧙 Unutkan Büyücü, 🦝 Meraklı Rakun |
| Şapka | 🧁 Kek Şapka | 🐧 Penguen Şapka | 🍄 Mantar Şapka |
| Evde deney | 🍫 Avuçta Eriyen Çikolata | 🧦 Kazaklı Buz | 🧪 Renk Değiştiren İksir |
| Denge: keşif başına deneme (0–10 · 10–20 · 20–35 keşif) | 25,5 · 71,9 · 199,4 | 22,5 · 67,4 · 203,6 | 22,8 · 67,4 · 195,8 |
| Bilgi kartı uzunluğu: ortanca TR / EN, en uzun | 76 / 78, 100 | 86 / 90, 100 | 90 / 92, 100 |
| Seslendirme kaydı (dil başına) | 106 | 106 | 106 |

Karşılaştırma için: Okyanus 25,7 · 76,7 · 208,4; Dinozor 25,9 · 69,9 · 201,9. Üç paket de aynı eğride.
Yedi laboratuvarla seslendirme dil başına 838 kayıt, emoji yazı tipi yaklaşık 1 MB.

## Fiyat (karar #70)

Her paket tek başına 1,99 USD (karar #49). Sonsuz Kazan (tüm paketler, gelecekteki dahil) altı ücretli paketle
7,99 USD; paketleri ayrı ayrı almak 11,94 USD.

## Açık soruların sonucu (karar #70)

- **Tatlı Mutfağı:** ⬜ Şeker son çizime kadar yer tutucu (küp şeker çizilecek). Karsambaç adı kalıyor: yerel bir
  lezzet, bilgi kartı anlatıyor. Hediye = Parti + Robot ve Mısır = Şeker + Filiz kalıyor. Aşçı Fare kalıyor.
  Tek değişiklik: 🍹 Meyve Kokteyli artık Buzlu Meyve Suyu (Iced Juice), içki çağrışımı olmasın diye.
- **Kış Laboratuvarı:** Penguen hem Ev'de müşteri hem Kış'ta keşif ve şapka. Yaklaşık ikonlar (Beluga, Buz Sarayı…)
  son çizime kadar. Noel öğeleri yok. İglo son çizimlerle eklenebilir (Kış + Ev).
- **Sihirli Orman:** masal içeriği yumuşak (cin ve nazar boncuğu yok). Bilgiler iki parçalı kalıyor: önce masal,
  sonra gerçek bilim. Peri Halkası ve Ateş Böceği son çizimlerle eklenebilir.

## Yeni bir öneri gelince

Yeni paket önce kendi `proposal/<ad>` dalında, `data/packs.csv`'de `soon` durumunda gelir: oyunda "yakında"
kapısıdır, içerik testlerde taslak olarak doğrulanır. Bu sayfa o zaman bekleyen önerileri yan yana gösterir.

- Belgeyi dal değiştirmeden okumak: `git show proposal/<ad>:docs/proposals/<ad>.md`.
- Oyunda denemek:
  1. Dalı aç ve `data/packs.csv`'de paketin durumunu `soon` yerine `paid` yap.
  2. Editörde çalıştır. Laboratuvardaki 🔒 düğmesiyle Ebeveyn Alanı'na geç, paket listesinden satın al.
     Editörde ödeme sahtedir.
  3. Denedikten sonra `data/packs.csv` değişikliğini geri al.
- Gerçek arayüzde sınamak: `--pack=<ad>` ile maymun testi (README).
- Onay gelince: dal ana dala birleşir, paket `paid` olur; mağaza metni, kapalı test rehberi, cihaz testi, seslendirme
  rehberi ve basılabilir deney kâğıtları güncellenir. Mağaza konsolunda ürünü açmak kullanıcıda
  (`docs/CONSOLE_FORMS.md`).
