# Seslendirme kayıt rehberi

Kayıt yapacak kişi (aile içi ya da profesyonel) ve kayıtları oyuna koyacak kişi için.
Kayıt gelmeyen sözleri oyun cihazın metin okuma sesiyle okur (karar #47). Bu yüzden kayıtlar parça parça
gelebilir, her yeni dosya o sözün yerine hemen geçer.

## Ne kaydedilecek

Metinler otomatik üretilir: `docs/voice_tr.tsv` ve `docs/voice_en.tsv`. Her satırda dosya adı ve okunacak metin
vardır, araya sekme girer. Dil başına **838 kayıt** var (yayındaki yedi laboratuvar: Ev, Uzay, Okyanus, Dinozor, Tatlı Mutfağı, Kış, Sihirli Orman). İçerik değişince liste
yeniden üretilir:

```
godot --headless --path . res://tools/AssetList.tscn
```

Doldurulacak yeri olan metinler (`{item}` gibi) listede yoktur; onları oyun okumaz.

## Öncelik sırası

Çocuk en çok baştaki grupları duyar. Kayıtlar bu sırayla gelirse en az emekle en çok fark edilir.

| Sıra | Grup | Kayıt (dil başına) | Dosya adları |
|---|---|---|---|
| 1 | Fokurdi'nin replikleri ve renk adları | 29 | `ui.*`, `drop.*` |
| 1 | Ev Laboratuvarı öğe adları | 72 | `water`, `steam`… |
| 2 | Ev siparişleri (müşteri cümleleri) | 27 | `order.o_*` |
| 2 | Ev bilgi kartları | 72 | `fact.*` |
| 3 | Uzay, Okyanus ve Dinozor öğe adları ve siparişleri | 182 | |
| 4 | Uzay, Okyanus ve Dinozor bilgi kartları | 138 | |
| 5 | Tatlı Mutfağı, Kış ve Sihirli Orman öğe adları ve siparişleri | 180 | |
| 6 | Tatlı Mutfağı, Kış ve Sihirli Orman bilgi kartları | 138 | |

## Kayıt

- **Dosya:** satır başına bir dosya, adı listedeki gibi. Örnek: `tr/fact.water.ogg`.
  WAV da olur (`tr/fact.water.wav`). Oyun önce .ogg'u, yoksa .wav'ı arar.
  WAV'ı Godot pakete sıkıştırarak koyar (QOA), ayrıca dönüştürmeye gerek yok.
- **Biçim:** mono, 44,1 ya da 48 kHz, 16 bit. Başta ve sonda en fazla 0,1 sn sessizlik bırakın. Uzun sessizlik,
  "su" dendikten sonra çocuğun beklemesi demektir.
- **Ses düzeyi:** tüm kayıtlarda aynı olsun (yaklaşık −16 LUFS, tepe −1 dBFS'nin altında). Aynı mikrofon, aynı oda,
  ağızdan aynı uzaklık. Müzik ve efektler seslendirmenin altında kalacak şekilde ayarlı (bkz. `docs/DEVICE_TEST.md`).
- **Ortam:** yankısız küçük bir oda; perde, yatak, dolap içi iyi gelir. Buzdolabı ve klima kapalı.

## Yorum

- **Öğe adları:** açık, yavaş, sevinçli; keşif anında duyulur. Türkçede sondaki harfleri yutmadan söyleyin
  ("Gök-ku-şa-ğı").
- **Fokurdi replikleri:** sıcak, oyunbaz, biraz ince ses; çocuğu yönlendiren bir arkadaş gibi. Bağırmadan.
- **Bilgi kartları:** sakin anlatıcı. Cümle sonunda ses düşsün, soru gibi bitmesin.
- **Siparişler:** müşteri hayvanların sesi. Kişi başına farklı bir renk (tavşan neşeli, penguen üşümüş, ayı acıkmış…)
  ama abartmadan; anlaşılır olmak önce gelir.

## Oyuna koyma

1. Dosyaları `audio/voice/tr/` ve `audio/voice/en/` klasörlerine koyun.
2. Godot düzenleyicisini bir kez açın ya da `godot --headless --path . --import` çalıştırın; kayıtlar içe aktarılır.
3. `godot --headless --path . res://tools/AssetList.tscn` çalıştırın; `docs/ASSET_LIST.md`'de gelen kayıtlar ✅ olur.
4. `./run_tests.ps1` ile testleri çalıştırın, sonra oyunda bir kaç keşif yapıp dinleyin.

## Hukuk

- Kayıt yapan kişiden kullanım izni yazılı alınmalı (uygulamada süresiz ve ticari kullanım). Çocuk sesi
  kullanılacaksa velisinin izni.
- Üretken ses aracıyla (TTS) önceden üretilen kayıtlarda aracın lisansı ticari kullanıma ve uygulamaya gömmeye
  izin vermeli (spec 8).
