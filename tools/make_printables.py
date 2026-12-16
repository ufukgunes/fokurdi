"""Basılabilir etkinlik kâğıtları (spec §13: öğretmen/kreş topluluğu için ücretsiz PDF).

Oyunun kendi verisinden üretilir: data/experiments.csv + translations.csv (Ebeveyn Alanı'ndaki
"Evde Deneyin" kartlarıyla aynı metinler) ve Renk Kazanı'nın damla renkleri. Böylece oyunda bir deney
metni düzelince PDF de aynı kalır.

    python tools/make_printables.py            # docs/printables/*.pdf (TR + EN)
    python tools/make_printables.py --html     # yalnız build/printables/*.html (PDF yok)

PDF'i Microsoft Edge (ya da Chrome) başsız yazdırır. Alan adı / iletişim bilgisi kasıtlı olarak YOK:
henüz kesinleşmedi (spec §16); kesinleşince FOOTER'a eklenebilir.
"""
import csv
import html
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "docs", "printables")
HTML_DIR = os.path.join(ROOT, "build", "printables")
FILES = {"tr": "fokurdi_evde_deneyler_tr.pdf", "en": "fokurdi_home_experiments_en.pdf"}

# Renk sayfası: iki ana renk -> karışım. Renk Kazanı'nın ilk siparişleriyle aynı (color_orders.csv).
COLOR_ROWS = ["c_orange", "c_purple", "c_green", "c_pink", "c_lightblue", "c_gray"]

TEXT = {
    "tr": {
        "title": "Fokurdi ile Evde Deneyler",
        "subtitle": "5–8 yaş için {n} kısa, güvenli deney ve bir renk karıştırma sayfası",
        "how_title": "Nasıl kullanılır?",
        "how": [
            "<b>Önce tahmin:</b> Çocuk ne olacağını tahmin etsin, kutuya çizsin.",
            "<b>Sonra deney:</b> Birlikte yapın; sonucu ikinci kutuya çizsin.",
            "<b>Sonra konuşma:</b> “Neden?” bölümünü yüksek sesle okuyun.",
        ],
        "safety_title": "Güvenlik",
        "safety": [
            "Her deneyi bir yetişkin eşliğinde yapın.",
            "Hiçbir deneyde ateş, sıcak su ya da kesici alet yok.",
            "Küçük parçaları (fasulye, taş, kapak) küçük çocuklardan uzak tutun.",
            "Su olan deneylerde çocuğu yalnız bırakmayın.",
        ],
        "contents": "İçindekiler",
        "color_title": "Renk Karıştırma Sayfası",
        "color_note": "İki rengi karıştırın, çıkan rengi boş daireye boyayın.",
        "answers": "Cevaplar",
        "guess": "Tahminim",
        "saw": "Ne oldu?",
        "in_game": "Fokurdi'de: {item} keşfedilince açılır",
        "in_game_free": "Fokurdi'de: baştan açık",
        "footer": "Fokurdi · reklamsız, internetsiz çocuk oyunu · Bu sayfalar sınıfta ve evde serbestçe çoğaltılabilir.",
    },
    "en": {
        "title": "Home Experiments with Fokurdi",
        "subtitle": "{n} short, safe experiments and a color mixing page for ages 5–8",
        "how_title": "How to use",
        "how": [
            "<b>Guess first:</b> Your child guesses what will happen and draws it in the box.",
            "<b>Then try it:</b> Do it together; they draw what happened in the second box.",
            "<b>Then talk:</b> Read the “Why” part out loud.",
        ],
        "safety_title": "Safety",
        "safety": [
            "Always do the experiments with an adult.",
            "No experiment uses fire, hot water or sharp tools.",
            "Keep small parts (beans, stones, lids) away from young children.",
            "Never leave a child alone near water.",
        ],
        "contents": "Contents",
        "color_title": "Color Mixing Page",
        "color_note": "Mix the two colors, then paint the result in the empty circle.",
        "answers": "Answers",
        "guess": "My guess",
        "saw": "What happened?",
        "in_game": "In Fokurdi: opens when {item} is discovered",
        "in_game_free": "In Fokurdi: open from the start",
        "footer": "Fokurdi · an ad-free, offline kids' game · These pages may be freely copied at home and in class.",
    },
}


def read_csv(name):
    with open(os.path.join(ROOT, "data", name), encoding="utf-8", newline="") as f:
        rows = [r for r in f if not r.startswith("#")]
    return list(csv.DictReader(rows))


def translations():
    t = {}
    for r in read_csv("translations.csv"):
        t[r["key"]] = {"tr": r["tr"], "en": r["en"]}
    return t


def drop_colors():
    """ColorMixer.gd DROP_COLORS / DROP_ICONS -> {"R": ("#eb2929", "🍓"), ...} (oyundaki renklerin aynısı)."""
    src = open(os.path.join(ROOT, "scripts", "core", "ColorMixer.gd"), encoding="utf-8").read()
    colors = {}
    for key, r, g, b in re.findall(r'"([RYBWK])": Color\(([\d.]+), ([\d.]+), ([\d.]+)\)', src):
        colors[key] = "#%02x%02x%02x" % tuple(round(float(v) * 255) for v in (r, g, b))
    icons = dict(re.findall(r'"([RYBWK])": "([^"]+)"', src.split("DROP_ICONS", 1)[1].split("\n", 1)[0]))
    return {k: (colors[k], icons[k]) for k in colors}


def mixed_hex(recipe):
    """ColorMixer.mix'in birebir kopyası (RYB küpü köşeleri kaynaktan okunur): cevap anahtarı oyundaki renkle aynı."""
    src = open(os.path.join(ROOT, "scripts", "core", "ColorMixer.gd"), encoding="utf-8").read()
    corner = {n: tuple(float(v) for v in c) for n, *c in
              re.findall(r"const (C[01]{3}) := Color\(([\d.]+), ([\d.]+), ([\d.]+)\)", src)}
    d = {k: 0.0 for k in "RYBWK"}
    for k, c in re.findall(r"([RYBWK])(\d+)", recipe):
        d[k] += float(c)

    def lerp(a, b, t):
        return tuple(x + (y - x) * t for x, y in zip(a, b))

    chroma = d["R"] + d["Y"] + d["B"]
    total = chroma + d["W"] + d["K"]
    base = (1.0, 1.0, 1.0)
    if chroma > 0:
        m = max(d["R"], d["Y"], d["B"])
        r, y, b = d["R"] / m, d["Y"] / m, d["B"] / m
        c0 = lerp(lerp(corner["C000"], corner["C100"], r), lerp(corner["C010"], corner["C110"], r), y)
        c1 = lerp(lerp(corner["C001"], corner["C101"], r), lerp(corner["C011"], corner["C111"], r), y)
        base = lerp(c0, c1, b)
    out = [base[i] * chroma / total + d["W"] / total + (0.08, 0.08, 0.1)[i] * d["K"] / total for i in range(3)]
    return "#%02x%02x%02x" % tuple(round(min(1.0, v) * 255) for v in out)


def esc(s):
    return html.escape(s, quote=False)


def mascot_svg():
    svg = open(os.path.join(ROOT, "art", "icon", "icon_square.svg"), encoding="utf-8").read()
    svg = re.sub(r"<!--.*?-->", "", svg, flags=re.S)
    return svg.replace('width="1024" height="1024"', 'class="mascot"', 1)


CSS = """
@page { size: A4; margin: 12mm; }
* { box-sizing: border-box; }
body { font-family: "Segoe UI", "Helvetica Neue", Arial, sans-serif; color: #3b2414; margin: 0; font-size: 11.5pt; }
.emoji { font-family: "Fokurdi Emoji", "Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji", sans-serif; }
@font-face { font-family: "Fokurdi Emoji"; src: url("EMOJI_URL"); }
.page { page-break-after: always; height: 271mm; position: relative; display: flow-root; }  /* flow-root: başlığın üst boşluğu sayfadan taşmasın */
.page:last-child { page-break-after: auto; }
.footer { position: absolute; bottom: 0; left: 0; right: 0; text-align: center; font-size: 8.5pt; color: #8a6a50;
          border-top: 1px solid #ecd9c2; padding-top: 2mm; }
h1 { font-size: 26pt; margin: 4mm 0 1mm; color: #8e4a22; }
h2 { font-size: 15pt; margin: 0 0 2mm; color: #8e4a22; }
.cover { display: flex; gap: 8mm; align-items: center; }
.mascot { width: 52mm; height: 52mm; border-radius: 10mm; flex: none; }
.sub { font-size: 13pt; color: #6b4a33; }
.note { background: #fff4e6; border-radius: 4mm; padding: 4mm 5mm; margin: 6mm 0 4mm; }
.cols { display: flex; gap: 6mm; }
.cols > div { flex: 1; }
ul { margin: 1mm 0 0; padding-left: 5mm; } li { margin: 1.2mm 0; }
.toc { columns: 2; list-style: none; padding: 0; margin-top: 2mm; }
.toc li { font-size: 12pt; margin: 1.8mm 0; break-inside: avoid; }
.card { height: 131mm; border: 1.2mm solid #f1dcc3; border-radius: 6mm; padding: 4mm 6mm; margin-bottom: 4mm;
        display: flex; flex-direction: column; }
.card .head { display: flex; align-items: center; gap: 4mm; }
.card .icon { font-size: 30pt; line-height: 1; }
.card h2 { margin: 0; font-size: 17pt; }
.card .unlock { font-size: 8.5pt; color: #8a6a50; }
.card p { margin: 1.6mm 0; line-height: 1.32; }
.card b.lbl { color: #8e4a22; }
.boxes { display: flex; gap: 5mm; margin-top: 3mm; flex: 1; min-height: 40mm; }
.box { flex: 1; border: 0.6mm dashed #c9a27e; border-radius: 4mm; padding: 1.5mm 3mm;
       font-size: 9.5pt; color: #8a6a50; }
.mix { display: flex; align-items: center; justify-content: center; gap: 6mm; margin: 4.5mm 0; font-size: 24pt; color: #8e4a22; }
.dot { width: 30mm; height: 30mm; border-radius: 50%; border: 0.6mm solid #3b2414; display: flex; flex-direction: column;
       align-items: center; justify-content: center; font-size: 9.5pt; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
.dot .emoji { font-size: 19pt; background: rgba(255,250,242,0.95); border-radius: 50%; width: 12mm; height: 12mm;
              display: flex; align-items: center; justify-content: center; margin-bottom: 1mm; }
.dot .name { background: rgba(255,250,242,0.95); border-radius: 2mm; padding: 0 1.5mm; }
.dot.empty { border: 0.8mm dashed #3b2414; }
.answers { font-size: 8.5pt; color: #8a6a50; text-align: center; margin-top: 3mm; }
.answers span { display: inline-block; width: 3.2mm; height: 3.2mm; border-radius: 50%; vertical-align: -0.4mm;
                margin: 0 1mm 0 3mm; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
"""


def build_html(lang, tr, experiments, drops):
    T = TEXT[lang]
    footer = '<div class="footer">%s</div>' % esc(T["footer"])
    out = ['<!DOCTYPE html><html lang="%s"><head><meta charset="utf-8"><title>%s</title><style>%s</style></head><body>'
           % (lang, esc(T["title"]), CSS.replace("EMOJI_URL", "file:///" + os.path.join(ROOT, "art", "fonts", "emoji.ttf").replace("\\", "/")))]

    # 1) Kapak: ebeveyn/öğretmen notu, kullanım, güvenlik, içindekiler
    toc = "".join('<li><span class="emoji">%s</span> %s</li>' % (e["icon"], esc(tr["exp.%s.title" % e["id"]][lang]))
                  for e in experiments)
    toc += '<li><span class="emoji">🎨</span> %s</li>' % esc(T["color_title"])
    out.append('<div class="page"><div class="cover">%s<div><h1>%s</h1><div class="sub">%s</div></div></div>'
               % (mascot_svg(), esc(T["title"]), esc(T["subtitle"].replace("{n}", str(len(experiments))))))
    out.append('<div class="note">%s</div>' % esc(tr["ui.experiments_note"][lang]))
    out.append('<div class="cols"><div><h2>%s</h2><ul>%s</ul></div><div><h2>%s</h2><ul>%s</ul></div></div>'
               % (esc(T["how_title"]), "".join("<li>%s</li>" % h for h in T["how"]),
                  esc(T["safety_title"]), "".join("<li>%s</li>" % esc(s) for s in T["safety"])))
    out.append('<h2 style="margin-top:6mm">%s</h2><ul class="toc">%s</ul>%s</div>' % (esc(T["contents"]), toc, footer))

    # 2) Deney kartları: sayfa başına iki kart, her kartta tahmin / sonuç çizim kutuları
    lbl = {k: esc(tr["ui.exp_" + k][lang]) for k in ("need", "do", "why")}
    for i in range(0, len(experiments), 2):
        out.append('<div class="page">')
        for e in experiments[i:i + 2]:
            k = "exp.%s." % e["id"]
            unlock = (T["in_game"].format(item=tr["item." + e["unlock"]][lang]) if e["unlock"] else T["in_game_free"])
            out.append(
                '<div class="card"><div class="head"><span class="icon emoji">%s</span><div><h2>%s</h2>'
                '<div class="unlock">%s</div></div></div>'
                '<p><b class="lbl">%s:</b> %s</p><p><b class="lbl">%s:</b> %s</p><p><b class="lbl">%s:</b> %s</p>'
                '<div class="boxes"><div class="box">%s</div><div class="box">%s</div></div></div>'
                % (e["icon"], esc(tr[k + "title"][lang]), esc(unlock),
                   lbl["need"], esc(tr[k + "need"][lang]), lbl["do"], esc(tr[k + "do"][lang]),
                   lbl["why"], esc(tr[k + "why"][lang]), esc(T["guess"]), esc(T["saw"])))
        out.append(footer + "</div>")

    # 3) Renk karıştırma sayfası: oyundaki şişe renkleri ve nesneleri (renk körü / siyah-beyaz yazıcı için de okunur)
    orders = {r["id"]: r["recipe"] for r in read_csv("color_orders.csv")}

    def dot(k):
        bg, icon = drops[k]
        return ('<div class="dot" style="background:%s"><span class="emoji">%s</span><span class="name">%s</span></div>'
                % (bg, icon, esc(tr["drop." + k][lang])))

    out.append('<div class="page"><h1 style="text-align:center">%s</h1><div class="sub" style="text-align:center">%s</div>'
               % (esc(T["color_title"]), esc(T["color_note"])))
    answers = []
    for cid in COLOR_ROWS:
        a, b = [k for k, _ in re.findall(r"([RYBWK])(\d)", orders[cid])]
        out.append('<div class="mix">%s<span>+</span>%s<span>=</span><div class="dot empty"></div></div>' % (dot(a), dot(b)))
        answers.append('<span style="background:%s"></span>%s' % (mixed_hex(orders[cid]), esc(tr["color." + cid][lang])))
    out.append('<div class="answers">%s: %s</div>%s</div>' % (esc(T["answers"]), " ".join(answers), footer))
    out.append("</body></html>")
    return "".join(out)


def find_browser():
    for p in (r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
              r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
              r"C:\Program Files\Google\Chrome\Application\chrome.exe"):
        if os.path.exists(p):
            return p
    return shutil.which("msedge") or shutil.which("google-chrome") or shutil.which("chromium")


def main():
    tr = translations()
    experiments = read_csv("experiments.csv")
    drops = drop_colors()
    os.makedirs(HTML_DIR, exist_ok=True)
    browser = None if "--html" in sys.argv else find_browser()
    if "--html" not in sys.argv and not browser:
        sys.exit("Edge/Chrome bulunamadı; --html ile yalnız HTML üretilebilir.")
    os.makedirs(OUT_DIR, exist_ok=True)
    for lang, fname in FILES.items():
        page = os.path.join(HTML_DIR, fname.replace(".pdf", ".html"))
        with open(page, "w", encoding="utf-8", newline="\n") as f:
            f.write(build_html(lang, tr, experiments, drops))
        if not browser:
            print(page)
            continue
        pdf = os.path.join(OUT_DIR, fname)
        with tempfile.TemporaryDirectory() as profile:
            subprocess.run([browser, "--headless", "--disable-gpu", "--no-pdf-header-footer",
                            "--allow-file-access-from-files", "--user-data-dir=" + profile,
                            "--print-to-pdf=" + pdf, "file:///" + page.replace("\\", "/")],
                           check=True, timeout=120, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print("%s (%d KB)" % (os.path.relpath(pdf, ROOT), os.path.getsize(pdf) // 1024))


if __name__ == "__main__":
    main()
