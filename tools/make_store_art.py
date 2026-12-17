"""Mağaza görselleri: Play öne çıkan görseli (1024×500) ve yazılı/rozetli ekran görüntüleri.

    python tools/make_store_art.py                                  # docs/store/feature_graphic_{tr,en}.png
    python tools/make_store_art.py --raw=C:/ham --out=C:/cikti [--lang=en]
        # Screenshots.tscn çıktısındaki önerilen sekiz görüntüyü (docs/STORE_LISTING.md sırası) aynı boyutta,
        # üstte kısa bir cümle ve ilkinde "Reklamsız · İnternetsiz · Güvenli" rozetiyle çerçeveler.

Görseller oyunun kendi varlıklarından yapılır: maskot art/icon/icon_square.svg, emojiler art/fonts/emoji.ttf, oyun
görüntüsü Screenshots.tscn. HTML'i Edge/Chrome başsız çizer; sonuç alfasız RGB PNG'dir (iki mağaza da ister).
Play kuralı gereği görsellerde fiyat, sıralama, "ücretsiz", "en iyi" gibi ifadeler yok.
"""
import os
import subprocess
import sys
import tempfile

from PIL import Image

# Konsol UTF-8 değilse (Windows'ta çıktı bir dosyaya/boruya gidince cp1252) Türkçe iletiler betiği düşürmesin.
for _stream in (sys.stdout, sys.stderr):
    if hasattr(_stream, "reconfigure"):
        _stream.reconfigure(encoding="utf-8", errors="replace")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_printables import ROOT, find_browser, mascot_svg  # noqa: E402

BUILD = os.path.join(ROOT, "build", "store")
EMOJI_URL = "file:///" + os.path.join(ROOT, "art", "fonts", "emoji.ttf").replace("\\", "/")

TEXT = {
    "tr": {"tagline": "Karıştır, keşfet, öğren!", "badge": "Reklamsız · İnternetsiz · Güvenli"},
    "en": {"tagline": "Mix, discover, learn!", "badge": "No ads · Works offline · Kid-safe"},
}

# Önerilen sıra (docs/STORE_LISTING.md, spec 13: ilk görüntü gökkuşağı keşfi) ve her görüntünün cümlesi.
SHOTS = [
    ("03_discovery", "İki şeyi karıştır, yeni bir şey keşfet!", "Mix two things, discover something new!"),
    ("01_lab", "Konuşan kazan Fokurdi seni bekliyor", "Fokurdi the talking pot is waiting for you"),
    ("08_color", "Renk Kazanı: renkleri karıştırmayı öğren", "Color Pot: learn how colors mix"),
    ("04_book", "Her keşif kitabına girer", "Every discovery goes into your book"),
    ("12_space_lab", "Uzay Laboratuvarı: gezegenler ve roketler", "Space Lab: planets and rockets"),
    ("12e_ocean_lab", "Okyanus Laboratuvarı: mercandan gemiye", "Ocean Lab: from coral reefs to ships"),
    ("12b_dino_lab", "Dinozor Laboratuvarı: fosilden T-Rex'e", "Dino Lab: from fossils to T-Rex"),
    ("11d_experiments", "Ebeveynlere: evde yapılacak deneyler", "For parents: experiments to try at home"),
    ("09_wardrobe", "Yıldız topla, Fokurdi'yi giydir", "Collect stars, dress up Fokurdi"),
]

BASE_CSS = """
@font-face { font-family: "Fokurdi Emoji"; src: url("%s"); }
html, body { margin: 0; width: 100%%; height: 100%%; overflow: hidden; }
body { font-family: "Segoe UI", "Helvetica Neue", Arial, sans-serif; color: #5a2e12;
       background: radial-gradient(ellipse at 30%% 20%%, #fff6ea 0%%, #ffe7c9 45%%, #ffcf9a 100%%); }
.emoji { font-family: "Fokurdi Emoji", "Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji", sans-serif; }
""" % EMOJI_URL


def render(html_text, name, w, h, out_png):
    """HTML -> w×h alfasız PNG."""
    os.makedirs(BUILD, exist_ok=True)
    page = os.path.join(BUILD, name + ".html")
    with open(page, "w", encoding="utf-8", newline="\n") as f:
        f.write(html_text)
    tmp_png = os.path.join(BUILD, name + "_rgba.png")
    for attempt in range(3):  # başsız Edge ara sıra takılır: süreç ağacını kapatıp yeniden dene
        if os.path.exists(tmp_png):
            os.remove(tmp_png)
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as profile:
            proc = subprocess.Popen([find_browser(), "--headless", "--disable-gpu", "--hide-scrollbars",
                                     "--force-device-scale-factor=1", "--allow-file-access-from-files",
                                     "--user-data-dir=" + profile, "--virtual-time-budget=4000",
                                     "--window-size=%d,%d" % (w, h), "--screenshot=" + tmp_png,
                                     "file:///" + page.replace("\\", "/")],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            try:
                proc.wait(timeout=60)
                break
            except subprocess.TimeoutExpired:
                if os.name == "nt":
                    subprocess.run(["taskkill", "/F", "/T", "/PID", str(proc.pid)], capture_output=True)
                else:
                    proc.kill()
                if _png_ok(tmp_png, w, h):  # görüntüyü yazıp kapanmayı unutmuş: sonuç geçerli
                    break
                print("tarayıcı takıldı, yeniden deneniyor:", name)
    else:
        sys.exit("tarayıcı yanıt vermedi: " + name)
    im = Image.open(tmp_png).convert("RGB")
    assert im.size == (w, h), "beklenen %dx%d, çıkan %s" % (w, h, im.size)
    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    im.save(out_png, optimize=True)
    os.remove(tmp_png)
    os.remove(page)
    print("%s (%dx%d, %d KB)" % (out_png, w, h, os.path.getsize(out_png) // 1024))


def _png_ok(path, w, h):
    try:
        with Image.open(path) as im:
            im.load()
            return im.size == (w, h)
    except Exception:
        return False


def feature_graphic(lang):
    """Play öne çıkan görseli: 1024×500. Önemli içerik ortada; kenarlardan uzak (Play bazı yerlerde kırpar)."""
    t = TEXT[lang]
    items = "💧 🔥 🌈 🐙 🦖 🚀"
    css = BASE_CSS + """
.wrap { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; gap: 46px; }
.mascot { width: 300px; height: 300px; border-radius: 64px; box-shadow: 0 14px 34px rgba(120,60,20,.28); }
h1 { font-size: 112px; font-weight: 800; margin: 0; letter-spacing: -2px; color: #8e4a22; line-height: 1; }
.tag { font-size: 40px; font-weight: 600; margin: 10px 0 18px; }
.items { font-size: 50px; letter-spacing: 8px; }
.bubble { position: absolute; border-radius: 50%; background: rgba(255,255,255,.55); }
"""
    bubbles = "".join('<div class="bubble" style="left:%dpx;top:%dpx;width:%dpx;height:%dpx"></div>' % b for b in
                      [(40, 60, 34, 34), (90, 380, 22, 22), (930, 70, 40, 40), (965, 400, 26, 26), (520, 30, 18, 18)])
    body = ('%s<div class="wrap">%s<div><h1>Fokurdi</h1><div class="tag">%s</div><div class="items emoji">%s</div></div></div>'
            % (bubbles, mascot_svg(), t["tagline"], items))
    out = os.path.join(ROOT, "docs", "store", "feature_graphic_%s.png" % lang)
    render('<!DOCTYPE html><html><head><meta charset="utf-8"><style>%s</style></head><body>%s</body></html>' % (css, body),
           "feature_%s" % lang, 1024, 500, out)


def framed(raw_dir, out_dir, lang):
    """Ham görüntü aynı boyutta tuvalin alt %84'üne yuvarlak köşeli, gölgeli yerleşir; üstte cümle."""
    t = TEXT[lang]
    done = 0
    for i, (shot, tr, en) in enumerate(SHOTS):
        src = os.path.join(raw_dir, shot + ".png")
        if not os.path.exists(src):
            print("yok, atlandı:", src)
            continue
        w, h = Image.open(src).size
        cap = h * 0.13  # cümle şeridi
        scale = (h - cap - h * 0.05) / h  # altta %5 boşluk
        sw, sh = round(w * scale), round(h * scale)
        badge = ('<div class="badge">%s</div>' % t["badge"]) if i == 0 else ""
        css = BASE_CSS + """
.cap { position: absolute; left: 0; right: 0; top: 0; height: %(cap)dpx; display: flex; align-items: center;
       justify-content: center; gap: %(gap)dpx; }
.cap h1 { margin: 0; font-size: %(fs)dpx; font-weight: 800; color: #8e4a22; }
.badge { font-size: %(bfs)dpx; font-weight: 700; color: #fff; background: #2f8f4e; border-radius: 999px;
         padding: %(bp)dpx %(bp2)dpx; white-space: nowrap; }
.shot { position: absolute; left: %(x)dpx; top: %(y)dpx; width: %(sw)dpx; height: %(sh)dpx; border-radius: %(r)dpx;
        box-shadow: 0 %(sy)dpx %(sb)dpx rgba(90,40,10,.35); border: %(bw)dpx solid #fff8ef; }
""" % {"cap": cap, "gap": h * 0.025, "fs": min(h * (0.058 if badge else 0.064), w * 0.03), "bfs": min(h * 0.03, w * 0.016),
            "bp": h * 0.008, "bp2": h * 0.022, "x": (w - sw) / 2, "y": cap, "sw": sw, "sh": sh, "r": h * 0.03, "sy": h * 0.012,
            "sb": h * 0.035, "bw": max(2, h * 0.006)}
        body = ('<div class="cap"><h1>%s</h1>%s</div><img class="shot" src="%s">'
                % (tr if lang == "tr" else en, badge, "file:///" + src.replace("\\", "/")))
        render('<!DOCTYPE html><html><head><meta charset="utf-8"><style>%s</style></head><body>%s</body></html>'
               % (css, body), "shot_%s_%s" % (lang, shot), w, h, os.path.join(out_dir, "%02d_%s.png" % (i + 1, shot)))
        done += 1
    print("%d görüntü" % done)


def main():
    if not find_browser():
        sys.exit("Edge/Chrome bulunamadı.")
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if "raw" in args:
        if "out" not in args:
            sys.exit("--out=<klasör> gerekli")
        # Görüntü HTML'e file:/// adresiyle girer: göreli yol (build/store/raw/...) sürücü köküne çözülür ve
        # tarayıcı boş çerçeve çizerdi. Yollar mutlak yapılır.
        framed(os.path.abspath(args["raw"]), os.path.abspath(args["out"]), args.get("lang", "tr"))
    else:
        for lang in TEXT:
            feature_graphic(lang)


if __name__ == "__main__":
    main()
