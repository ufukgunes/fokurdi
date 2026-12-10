# Öneri: Uzay Laboratuvarı'nın başını kolaylaştırmak (dal `proposal/uzay-baslangic`)

Sorun (DECISIONS #40): Uzay'a giren çocuk ilk keşiflerini ~33 denemede bir buluyor; Ev'in başı ~4.

Öneri: yeni öğe eklemeden, var olan dört Uzay öğesine 🌌 Uzay ile **ikinci bir tarif**. Eski tarifler kalır;
sistem bir sonuca birden çok tarifi zaten destekliyor (ipucu bilinen malzemelere en yakın olanı seçer).

| Yeni tarif | Sonuç | Neden |
|---|---|---|
| Uzay + Roket | Astronot | roketle uzaya giden insan |
| Uzay + Buz | Kuyruklu Yıldız | kuyruklu yıldızlar kirli kartopudur |
| Uzay + Toz | Yıldız Tozu | |
| Uzay + Cam | Teleskop | uzaya bakan cam |

Ölçüm (`tools/Balance.tscn`, deneme/keşif, ilk 10 keşif):

| | Önce | Sonra |
|---|---|---|
| `--pack=space --focus` | 33 | 27 |
| `--pack=space --shelf=10` (yalnız ekrandaki ilk 10 öğe) | 14 | 10 |

Buz, Toz ve Cam bu tariflerle Uzay rafında öne gelir. Tüm testler geçiyor.
Almak için: `git merge proposal/uzay-baslangic`. Daha büyük etki için 2–3 yeni kolay öğe gerekir (içerik kararı).
