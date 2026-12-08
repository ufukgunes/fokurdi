# Fokurdi

Konuşan kazan Fokurdi ile keşif oyunu (4–9 yaş). Godot 4.7, 2D, tamamen çevrimdışı, reklamsız.
Ürün tasarımı: [Fokurdi_Spec_v0.1.md](Fokurdi_Spec_v0.1.md) · Spec'ten sapmalar ve açık sorular: [docs/DECISIONS.md](docs/DECISIONS.md)

## Çalıştırma

Godot 4.7 ile projeyi aç ve F5'e bas. Komut satırından:

```sh
godot --path .                                   # oyunu başlat
godot --headless --path . res://tests/TestRunner.tscn   # birim testleri + içerik doğrulama
godot --headless --path . res://tests/FlowTest.tscn     # uçtan uca akış testi (oyunu otomatik oynar)
godot --path . res://tools/Screenshots.tscn -- --out=C:/klasor [--lang=en]   # tüm ekranların görüntüsü
godot --headless --path . res://tools/AssetList.tscn     # docs/ASSET_LIST.md + seslendirme metinleri (docs/voice_*.tsv)
```

Testlerin çıkış kodu 0 ise her şey geçti. Kayıt dosyası: `user://save.json`
(Windows: `%APPDATA%\Godot\app_userdata\Fokurdi\save.json`). Testler kendi geçici kayıtlarını kullanır.

İçerik doğrulayıcı editörde de çalışır: `tools/validate_content.gd` dosyasını aç → **Dosya > Çalıştır** (Ctrl+Shift+X).

## Proje yapısı

```
data/                 İçerik tabloları (CSV) — yeni paket = yeni satırlar, kod değişmez
  items.csv           id, pack, category, icon, is_big, is_base, trial, concept
  recipes.csv         a, b, result   (sırasız eşleşme)
  orders.csv          müşteri siparişleri (min_discoveries eşiği)
  color_orders.csv    Renk Kazanı siparişleri (R2Y1 gibi damla tarifleri)
  customers.csv, packs.csv, wardrobe.csv
  translations.csv    key, tr, en — öğe adları, bilgi kartları, tüm arayüz metinleri
scripts/autoload/     GameData (CSV yükleyici), Loc, SaveManager, Settings, Store (IAP), Audio
scripts/core/         Saf oyun mantığı — UI'sız test edilebilir
  RecipeResolver      tarif çözümleme, kilit/deneme kontrolü, ulaşılabilirlik
  OrderManager        "o an yapılabilir" sipariş seçimi
  HintManager         3 kademeli ipucu
  ColorMixer          RYB boya karışımı
  ContentValidator    yayın öncesi içerik denetimi (BFS, yetim öğe, çeviri, ikon tekrarı)
scripts/ui/           Ekranlar ve bileşenler (Main yönlendirici, LabScreen, Fokurdi, Shelf, ...)
scenes/Main.tscn      Giriş sahnesi
tests/                TestRunner (birim), FlowTest (uçtan uca)
tools/                Screenshots, validate_content (editör aracı)
art/, audio/          Son varlıklar buraya (aşağıya bak)
```

## Varlık (art/audio) hattı

Kod, dosya varsa onu kullanır, yoksa yer tutucuya düşer; yani varlıklar parça parça eklenebilir:

| Dosya | Ne olur |
|---|---|
| `art/items/<id>.png` (256×256) | Öğe ikonu olarak emoji yerine kullanılır |
| `audio/sfx/<ad>.ogg` | Sentez efektin yerine geçer (`blup, mix, ding, discover, big_discover, sneeze, known, star, wrong, drop, pop, whoosh, snore, tap`) |
| `audio/music/<parça>.ogg` | `lab_home`, `lab_space`, `color` |
| `audio/voice/<tr\|en>/<anahtar>.ogg` | Seslendirme. Anahtar = öğe id'si (`rainbow`), bilgi kartı (`fact.rainbow`), replik (`ui.hungry`) veya sipariş (`order.o_rabbit_rain`) |

## Yeni içerik ekleme

1. `items.csv`'ye satır ekle (benzersiz id ve ikon).
2. `recipes.csv`'ye en az bir tarif ekle.
3. `translations.csv`'ye `item.<id>` ve `fact.<id>` (tr + en) ekle.
4. `TestRunner`'ı çalıştır: doğrulayıcı ulaşılamayan öğe, eksik çeviri, ikon tekrarı gibi hataları yakalar.

## Dışa aktarma

`export_presets.cfg` Android ve iOS ön ayarlarını içerir. `data/*.csv` dosyaları "keep" içe aktarıcısıyla
pakete ham olarak girer (`include_filter`), `tests/` ve `tools/` dışarıda kalır. Gerçek IAP eklentileri
henüz bağlı değil: debug derlemede sahte (mock) mağaza çalışır, release derlemede satın alma kapalıdır
(bkz. `scripts/autoload/Store.gd`).
