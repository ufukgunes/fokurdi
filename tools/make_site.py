"""Mağaza kayıtlarına girecek küçük statik site: gizlilik politikası ve destek sayfası (TR + EN, tek sayfada iki dil).

    python tools/make_site.py --email=destek@ornek.com [--address="..."] [--date=2027-01-15] [--out=build/site]
    python tools/make_site.py --draft            # e-postasız önizleme: "TASLAK" şeridi, arama motorlarına kapalı

Gizlilik metninin tek kaynağı docs/PRIVACY.md'dir (Türkçe ve English bölümleri); bu araç yalnız onu HTML'e çevirir,
yer tutucuları doldurur. Çıktı klasörü olduğu gibi herhangi bir statik barındırmaya (GitHub Pages, Netlify...) yüklenir:
    index.html     kısa tanıtım, iki sayfaya bağlantı
    privacy.html   gizlilik politikası  -> Play "Gizlilik politikası" ve App Store "Privacy Policy URL"
    support.html   destek ve iletişim   -> App Store "Support URL"
Sayfalar dış kaynak (yazı tipi, betik, analiz) yüklemez.
"""
import datetime
import html
import io
import os
import re
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PRIVACY = os.path.join(ROOT, "docs", "PRIVACY.md")
ICON = os.path.join(ROOT, "art", "icon", "icon_square_ios.png")

MONTHS_TR = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]
MONTHS_EN = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
             "November", "December"]

CSS = """
:root { color-scheme: light; }
body { margin: 0; background: #fff8ef; color: #3b2a1e; font: 17px/1.6 system-ui, -apple-system, "Segoe UI", Roboto,
       "Noto Sans", sans-serif; }
main { max-width: 760px; margin: 0 auto; padding: 24px 20px 64px; }
header { display: flex; align-items: center; gap: 16px; margin-bottom: 8px; }
header img { width: 72px; height: 72px; border-radius: 18px; box-shadow: 0 4px 14px rgba(90,40,10,.18); }
header a { color: inherit; text-decoration: none; }
h1 { color: #8e4a22; font-size: 30px; margin: 0; }
h2 { color: #8e4a22; font-size: 24px; margin: 36px 0 8px; padding-top: 12px; border-top: 2px solid #f0dcc6; }
h3 { font-size: 19px; margin: 24px 0 4px; }
a { color: #8e4a22; }
nav { margin: 8px 0 20px; font-size: 15px; }
nav a { margin-right: 14px; }
.card { background: #fff; border: 2px solid #f0dcc6; border-radius: 18px; padding: 4px 22px 14px; margin: 18px 0; }
.draft { background: #b3261e; color: #fff; text-align: center; padding: 8px; font-weight: 700; }
footer { margin-top: 40px; font-size: 14px; color: #7a6656; }
"""


def md_to_html(md):
    """docs/PRIVACY.md'de kullanılan alt küme: ###, paragraf, '- ' listesi, **kalın**."""
    out, para, items = [], [], []

    def inline(s):
        s = html.escape(s, quote=False)
        return re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)

    def flush():
        if para:
            out.append("<p>%s</p>" % inline(" ".join(para)))
            para.clear()
        if items:
            out.append("<ul>%s</ul>" % "".join("<li>%s</li>" % inline(i) for i in items))
            items.clear()

    for line in md.splitlines():
        t = line.strip()
        if not t or t == "---":
            flush()
        elif t.startswith("### "):
            flush()
            out.append("<h3>%s</h3>" % inline(t[4:]))
        elif t.startswith("- "):
            if para:
                flush()
            items.append(t[2:])
        elif items and not para:
            items[-1] += " " + t  # liste maddesinin devam satırı
        else:
            para.append(t)
    flush()
    return "\n".join(out)


def sections():
    text = io.open(PRIVACY, encoding="utf-8").read()
    tr = re.search(r"^## Türkçe\s*$(.*?)^## English\s*$", text, re.S | re.M)
    en = re.search(r"^## English\s*$(.*)", text, re.S | re.M)
    if not tr or not en:
        sys.exit("docs/PRIVACY.md içinde '## Türkçe' ve '## English' bölümleri bulunamadı")
    return tr.group(1), en.group(1)


def fill(s, lang, email, address, date):
    mail = '<a href="mailto:%s">%s</a>' % (html.escape(email), html.escape(email)) if email else None
    ph_mail, ph_addr, ph_date = ("[İLETİŞİM E-POSTASI]", "[ADRES]", "[TARİH]") if lang == "tr" \
        else ("[CONTACT EMAIL]", "[ADDRESS]", "[DATE]")
    months = MONTHS_TR if lang == "tr" else MONTHS_EN
    day = ("%d %s %d" % (date.day, months[date.month - 1], date.year)) if lang == "tr" \
        else ("%s %d, %d" % (months[date.month - 1], date.day, date.year))
    s = s.replace(ph_date, day)
    if address:
        s = s.replace(ph_addr, html.escape(address))
    else:
        s = re.sub(r",\s*" + re.escape(ph_addr), "", s)  # adres verilmezse "e-posta, [ADRES]." -> "e-posta."
    if mail:
        s = s.replace(html.escape(ph_mail, quote=False), mail)
    return s


def page(title, body, draft, home=False):
    head_link = "<span>" if home else '<a href="index.html">'
    head_end = "</span>" if home else "</a>"
    return """<!DOCTYPE html>
<html lang="tr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
%s<title>%s</title><link rel="icon" href="icon.png"><style>%s</style></head>
<body>%s<main>
<header>%s<img src="icon.png" alt="">%s<h1>%s</h1></header>
%s
<footer>Fokurdi · Güneş Labs / idilplay</footer>
</main></body></html>
""" % ('<meta name="robots" content="noindex">\n' if draft else "", html.escape(title), CSS,
       '<div class="draft">TASLAK — yayımlamayın / DRAFT — do not publish</div>' if draft else "",
       head_link, head_end, html.escape(title), body)


def support_body(email):
    contact = ('<a href="mailto:%s">%s</a>' % (html.escape(email), html.escape(email))) if email \
        else "[İLETİŞİM E-POSTASI]"
    return """<nav><a href="#tr">Türkçe</a><a href="#en">English</a><a href="privacy.html">Gizlilik / Privacy</a></nav>
<section id="tr"><h2>Destek</h2>
<p>Sorunuz, öneriniz ya da bir hata bildiriminiz varsa yazın: %(c)s. Cihaz modelini ve oyunun sürümünü
(Ebeveyn Alanı &gt; Gizlilik bölümünde yazar) eklerseniz daha hızlı yardımcı oluruz.</p>
<div class="card">
<h3>Ebeveyn Alanı'na nasıl girerim?</h3>
<p>Laboratuvarın sağ üstündeki kilide dokunun, düğmeyi 2 saniye basılı tutun ve yazıyla sorulan toplama sorusunu
yanıtlayın. Satın alma, süre sınırı, dil, ses ve sıfırlama ayarları buradadır.</p>
<h3>Satın aldığım laboratuvar açılmadı ya da yeni cihazda görünmüyor</h3>
<p>Ebeveyn Alanı'nda <strong>Satın alımları geri yükle</strong>'ye dokunun. Satın almanın yapıldığı Google Play ya da
Apple hesabıyla oturum açık olmalıdır. İade talepleri mağaza üzerinden yapılır.</p>
<h3>Birden çok çocuk oynuyor</h3>
<p>Ebeveyn Alanı &gt; <strong>Çocuk profilleri</strong>'nden en çok 3 profil açabilirsiniz. Her çocuğun keşifleri,
yıldızları ve süre sınırı ayrıdır; satın alınan laboratuvarlar herkes için açıktır.</p>
<h3>Oyun süresini sınırlamak istiyorum</h3>
<p>Ebeveyn Alanı &gt; <strong>Günlük süre sınırı</strong>. Süre dolunca Fokurdi uyur; o gün için süreyi buradan
uzatabilirsiniz.</p>
<h3>İlerlemeyi silmek istiyorum</h3>
<p>Ebeveyn Alanı &gt; <strong>İlerlemeyi sıfırla</strong> (silmek için 3 saniye basılı tutulur). Satın almalar silinmez.</p>
<h3>İnternet gerekiyor mu?</h3>
<p>Hayır. Fokurdi internetsiz oynanır; yalnız satın alma ve geri yükleme için mağazaya bağlanılır. Reklam ve veri
toplama yoktur (<a href="privacy.html">gizlilik politikası</a>).</p>
</div></section>
<section id="en" lang="en"><h2>Support</h2>
<p>Questions, ideas or a bug to report? Write to %(c)s. Including your device model and the game version
(shown in Parent Area &gt; Privacy) helps us help you faster.</p>
<div class="card">
<h3>How do I open the Parent Area?</h3>
<p>Tap the lock in the top right of the lab, hold the button for 2 seconds and answer the addition question written
in words. Purchases, the time limit, language, sound and reset are there.</p>
<h3>A lab I bought is locked, or missing on a new device</h3>
<p>Tap <strong>Restore purchases</strong> in the Parent Area. Make sure you are signed in with the Google Play or
Apple account used for the purchase. Refunds are requested through the store.</p>
<h3>More than one child plays</h3>
<p>Parent Area &gt; <strong>Child profiles</strong> lets you add up to 3 profiles. Each child has their own discoveries,
stars and time limit; purchased labs are open for everyone.</p>
<h3>I want to limit play time</h3>
<p>Parent Area &gt; <strong>Daily time limit</strong>. When time is up Fokurdi goes to sleep; you can extend today's time
there.</p>
<h3>I want to erase progress</h3>
<p>Parent Area &gt; <strong>Reset progress</strong> (hold for 3 seconds). Purchases are kept.</p>
<h3>Does it need the internet?</h3>
<p>No. Fokurdi plays offline; it connects to the store only to buy or restore. There are no ads and no data
collection (<a href="privacy.html">privacy policy</a>).</p>
</div></section>""" % {"c": contact}


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows konsolu (cp1252) Türkçe harfte çökmesin
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    draft = "--draft" in sys.argv
    email = args.get("email", "").strip()
    if not email and not draft:
        sys.exit("--email=<iletişim adresi> gerekli (önizleme için --draft)")
    if email and not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
        sys.exit("Geçersiz e-posta: %s" % email)
    date = datetime.date.fromisoformat(args["date"]) if "date" in args else datetime.date.today()
    address = args.get("address", "").strip()
    out = os.path.abspath(args.get("out", os.path.join(ROOT, "build", "site")))
    os.makedirs(out, exist_ok=True)

    tr, en = sections()
    privacy = ('<nav><a href="#tr">Türkçe</a><a href="#en">English</a><a href="support.html">Destek / Support</a></nav>\n'
               '<section id="tr"><h2>Gizlilik Politikası</h2>\n%s</section>\n'
               '<section id="en" lang="en"><h2>Privacy Policy</h2>\n%s</section>'
               % (fill(md_to_html(tr), "tr", email, address, date), fill(md_to_html(en), "en", email, address, date)))
    index = ('<p>Fokurdi, 5–8 yaş çocuklar için konuşan bir kazanla oynanan, reklamsız ve internetsiz bir keşif oyunudur.<br>'
             'Fokurdi is an ad-free, offline discovery game for children aged 5–8, played with a talking pot.</p>\n'
             '<div class="card"><h3><a href="privacy.html">Gizlilik Politikası / Privacy Policy</a></h3>'
             '<h3><a href="support.html">Destek / Support</a></h3></div>')
    pages = {"index.html": page("Fokurdi", index, draft, home=True),
             "privacy.html": page("Fokurdi — Gizlilik / Privacy", privacy, draft),
             "support.html": page("Fokurdi — Destek / Support", support_body(email), draft)}
    for name, content in pages.items():
        if not draft and re.search(r"\[(İLETİŞİM E-POSTASI|ADRES|TARİH|CONTACT EMAIL|ADDRESS|DATE)\]", content):
            sys.exit("%s içinde doldurulmamış yer tutucu kaldı" % name)
        io.open(os.path.join(out, name), "w", encoding="utf-8", newline="\n").write(content)
    Image.open(ICON).convert("RGB").resize((256, 256), Image.LANCZOS).save(os.path.join(out, "icon.png"), optimize=True)
    print("Yazıldı: %s (%s)" % (out, "TASLAK" if draft else email))


if __name__ == "__main__":
    main()
