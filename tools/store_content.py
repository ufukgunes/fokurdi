"""Mağaza içeriği, tek yerden: yükleme betikleri (store_play.py, store_appstore.py) bunu okur.

    python tools/store_content.py        # içeriği denetler (karakter sınırları, ürünler, görsel boyut ve sayıları)

Kaynaklar (elle yazılan, insan okuyan belgeler; burası yalnız ayrıştırır):
    docs/STORE_LISTING.md   ad, alt başlık, kısa/uzun açıklama, anahtar kelimeler (Türkçe ve English bölümleri)
    docs/CONSOLE_FORMS.md   "Uygulama içi ürünler" tablosu (kimlik, TR/EN ad ve açıklama, USD fiyat)
    build/store/<set>_<dil> yazılı ekran görüntüleri (make_store_art.py), docs/store/feature_graphic_<dil>.png
"""
import glob
import io
import os
import re
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LISTING_MD = os.path.join(ROOT, "docs", "STORE_LISTING.md")
FORMS_MD = os.path.join(ROOT, "docs", "CONSOLE_FORMS.md")
STORE_DIR = os.path.join(ROOT, "build", "store")
ICON = os.path.join(ROOT, "art", "icon", "icon_square_ios.png")
PACKAGE = "com.guneslabs.fokurdi"
CONTACT_EMAIL = "guneslabs.dev@gmail.com"   # mağazalarda ve sitede görünen tek adres
LANGS = ("tr", "en")

# Sınırlar (Play Console ve App Store Connect yardım sayfaları; Play ürün alanları onetimeproducts API'sinden)
LIMITS = {
    "name": 30,            # Play başlık ve App Store adı
    "subtitle": 30,        # App Store
    "short": 80,           # Play kısa açıklama
    "full": 4000,          # Play uzun açıklama ve App Store açıklaması
    "keywords": 100,       # App Store
    "iap_name": 30,        # App Store ürün görünen adı (Play 55)
    "iap_desc": 45,        # App Store ürün açıklaması (Play 200)
}
# (mağaza, cihaz) -> build/store altındaki set adı ve beklenen boyut
SETS = {
    ("play", "phone"): ("play", (1920, 1080)),
    ("apple", "iphone"): ("iphone69", (2868, 1320)),
    ("apple", "ipad"): ("ipad13", (2752, 2064)),
}
MAX_SHOTS = {"play": 8, "apple": 10}


def _read(path):
    return io.open(path, encoding="utf-8").read()


def _field(block, *labels):
    for label in labels:
        m = re.search(r"^\*\*%s[^*]*:\*\*[ \t]*(.+)$" % re.escape(label), block, re.M)
        if m:
            return m.group(1).strip()
    raise ValueError("STORE_LISTING.md: '%s' bulunamadı" % labels[0])


def unwrap(text):
    """Markdown'daki satır kaydırmalarını birleştirir: mağazalar her satır sonunu yeni satır olarak gösterir.
    Boş satır (paragraf arası) ve "•" ile başlayan madde satırları yerinde kalır; maddenin devam satırı maddeye eklenir."""
    out = []
    for line in text.split("\n"):
        line = line.rstrip()
        if out and out[-1] and line and not line.startswith("•"):
            out[-1] += " " + line
        else:
            out.append(line)
    return "\n".join(out)


def listing(lang):
    """{'name', 'subtitle', 'short', 'full', 'keywords'}: STORE_LISTING.md'nin Türkçe ya da English bölümü."""
    text = _read(LISTING_MD)
    head = "## Türkçe" if lang == "tr" else "## English"
    m = re.search(r"^%s\s*$(.*?)(?=^## |\Z)" % re.escape(head), text, re.S | re.M)
    if not m:
        raise ValueError("STORE_LISTING.md: '%s' bölümü yok" % head)
    block = m.group(1)
    tr = lang == "tr"
    full = re.search(r"^\*\*%s:\*\*\s*$(.*?)^\*\*%s" % ("Uzun açıklama" if tr else "Full description",
                                                        "Anahtar kelimeler" if tr else "Keywords"), block, re.S | re.M)
    if not full:
        raise ValueError("STORE_LISTING.md: uzun açıklama bulunamadı (%s)" % lang)
    return {
        "name": _field(block, "Uygulama adı" if tr else "App name"),
        "subtitle": _field(block, "Alt başlık" if tr else "Subtitle"),
        "short": _field(block, "Kısa açıklama" if tr else "Short description"),
        "full": unwrap(full.group(1).strip()),
        "keywords": _field(block, "Anahtar kelimeler" if tr else "Keywords"),
    }


def products():
    """CONSOLE_FORMS.md tablosu: [{'id', 'name': {tr, en}, 'desc': {tr, en}, 'usd': '1.99'}], tablodaki sırayla."""
    text = _read(FORMS_MD)
    sec = re.search(r"^## Uygulama içi ürünler.*?$(.*?)(?=^## |\Z)", text, re.S | re.M)
    if not sec:
        raise ValueError("CONSOLE_FORMS.md: 'Uygulama içi ürünler' bölümü yok")
    out = []
    for row in re.finditer(r"^\| `([a-z0-9_]+)` \|(.+)\|\s*$", sec.group(1), re.M):
        cells = [c.strip() for c in row.group(2).split("|")]
        if len(cells) != 5:
            raise ValueError("CONSOLE_FORMS.md: %s satırında 6 sütun olmalı" % row.group(1))
        price = re.fullmatch(r"(\d+),(\d\d) USD", cells[4])
        if not price:
            raise ValueError("CONSOLE_FORMS.md: %s fiyatı '1,99 USD' biçiminde değil: %s" % (row.group(1), cells[4]))
        out.append({"id": row.group(1), "name": {"tr": cells[0], "en": cells[2]},
                    "desc": {"tr": cells[1], "en": cells[3]}, "usd": "%s.%s" % price.groups()})
    return out


def review_note():
    """Apple ürün inceleme notu (CONSOLE_FORMS.md'deki tırnak içi İngilizce cümle)."""
    m = re.search(r"Apple ürün inceleme notu:\*\* \*\"(.+?)\"\*", _read(FORMS_MD), re.S)
    if not m:
        raise ValueError("CONSOLE_FORMS.md: Apple ürün inceleme notu bulunamadı")
    return " ".join(m.group(1).split())


def app_review_note():
    """App Store sürüm inceleme notu (CONSOLE_FORMS.md, App Store Connect tablosundaki "İnceleme notu" satırı)."""
    m = re.search(r"^\| İnceleme notu \| \*\"(.+?)\"\* \|", _read(FORMS_MD), re.M)
    if not m:
        raise ValueError("CONSOLE_FORMS.md: App Store inceleme notu bulunamadı")
    return " ".join(m.group(1).split())


def screenshots(store, device, lang):
    """Yazılı mağaza görüntüleri, sırayla (01_..., 02_...); mağazanın üst sınırına göre kesilir."""
    name, _ = SETS[(store, device)]
    files = sorted(glob.glob(os.path.join(STORE_DIR, "%s_%s" % (name, lang), "[0-9][0-9]_*.png")))
    return files[:MAX_SHOTS[store]]


def feature_graphic(lang):
    return os.path.join(ROOT, "docs", "store", "feature_graphic_%s.png" % lang)


def review_screenshot():
    """Apple ürün inceleme görüntüsü: Ebeveyn Alanı'ndaki paket listesi (yazısız ham görüntü, iPhone, İngilizce)."""
    return os.path.join(STORE_DIR, "raw", "iphone69_en", "11b_parent_packs.png")


def version():
    """project.godot'daki sürüm (ör. 1.0.0): mağaza sürüm adı."""
    for line in io.open(os.path.join(ROOT, "project.godot"), encoding="utf-8"):
        if line.startswith("config/version="):
            return line.split("=", 1)[1].strip().strip('"')
    raise ValueError("project.godot: config/version yok")


def check():
    """Sorunların listesi (boşsa her şey yüklenebilir)."""
    problems = []
    for lang in LANGS:
        try:
            li = listing(lang)
        except ValueError as e:
            problems.append(str(e))
            continue
        for key in ("name", "subtitle", "short", "full", "keywords"):
            if len(li[key]) > LIMITS[key]:
                problems.append("%s %s: %d karakter (en çok %d)" % (lang, key, len(li[key]), LIMITS[key]))
        if " ," in li["keywords"] or ", " in li["keywords"]:
            problems.append("%s anahtar kelimelerde virgülün yanında boşluk var (Apple boşluğu da sayar)" % lang)
    try:
        prods = products()
    except ValueError as e:
        return problems + [str(e)]
    ids = [p["id"] for p in prods]
    if len(ids) != 7 or len(set(ids)) != 7 or "pack_all" not in ids:
        problems.append("ürün listesi beklenen yedi ürün değil: %s" % ids)
    for p in prods:
        for lang in LANGS:
            if len(p["name"][lang]) > LIMITS["iap_name"]:
                problems.append("%s ad (%s) %d karakter" % (p["id"], lang, len(p["name"][lang])))
            if len(p["desc"][lang]) > LIMITS["iap_desc"]:
                problems.append("%s açıklama (%s) %d karakter" % (p["id"], lang, len(p["desc"][lang])))
    try:
        review_note()
        app_review_note()
    except ValueError as e:
        problems.append(str(e))
    for (store, device), (name, size) in SETS.items():
        for lang in LANGS:
            files = screenshots(store, device, lang)
            if len(files) < (4 if store == "play" else 1):
                problems.append("%s_%s: %d görüntü (build/store'u make_store_art.py ile üret)" % (name, lang, len(files)))
            for f in files:
                with Image.open(f) as im:
                    if im.size != size or im.mode != "RGB":
                        problems.append("%s: %sx%s %s (beklenen %sx%s RGB)" % (f, im.size[0], im.size[1], im.mode, *size))
    for lang in LANGS:
        fg = feature_graphic(lang)
        if not os.path.exists(fg):
            problems.append("öne çıkan görsel yok: %s" % fg)
    if not os.path.exists(ICON):
        problems.append("simge yok: %s" % ICON)
    if not os.path.exists(review_screenshot()):
        problems.append("Apple inceleme görüntüsü yok: %s (Screenshots.tscn çıktısı)" % review_screenshot())
    return problems


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    found = check()
    for lang in LANGS:
        li = listing(lang)
        print("%s: %s | %s | kısa %d, uzun %d, anahtar %d karakter" % (lang, li["name"], li["subtitle"], len(li["short"]),
                                                                    len(li["full"]), len(li["keywords"])))
    for p in products():
        print("  %-12s %-22s %-24s %s USD" % (p["id"], p["name"]["tr"], p["name"]["en"], p["usd"]))
    for (store, device), (name, _) in SETS.items():
        print("  %s/%s: %s" % (store, device, ", ".join("%s %d" % (l, len(screenshots(store, device, l))) for l in LANGS)))
    print("\n".join(["SORUN: " + p for p in found]) if found else "İçerik yüklenmeye hazır.")
    sys.exit(1 if found else 0)
