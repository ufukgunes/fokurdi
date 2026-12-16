"""Gömülü emoji yazı tipini oyunda geçen emojilere indirger.

Kaynak: art/fonts/source/NotoColorEmoji.ttf (SIL OFL 1.1; .gdignore ile pakete girmez)
Çıktı:  art/fonts/emoji.ttf (yalnız data/, scripts/, scenes/ içinde geçen karakterler)

Yeni içerik (öğe, şapka, düğme) emoji eklediyse yeniden çalıştırın:
    python tools/subset_emoji.py
TestRunner.test_emoji_font_covers_content eksik emojiyi yakalar.
Gerekli: fontTools (pip install fonttools).
"""
import pathlib
import sys

from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "art" / "fonts" / "source" / "NotoColorEmoji.ttf"
OUT = ROOT / "art" / "fonts" / "emoji.ttf"
SCAN = [("data", "*.csv"), ("scripts", "*.gd"), ("scenes", "*.tscn")]
# Emoji dizilerini birleştiren görünmez karakterler: ZWJ, renkli sunum seçicisi, tuş kapağı
ALWAYS = {0x200D, 0xFE0F, 0x20E3}


def used_codepoints() -> set[int]:
    cps: set[int] = set()
    for folder, pattern in SCAN:
        for p in (ROOT / folder).rglob(pattern):
            for ch in p.read_text(encoding="utf-8"):
                if ord(ch) > 0x7F:
                    cps.add(ord(ch))
    return cps


def main() -> int:
    # Zaman damgası kaynaktan kalır: aynı içerik her çalıştırmada aynı dosyayı verir (gereksiz ikili değişiklik olmaz)
    font = TTFont(SRC, recalcTimestamp=False)
    cmap = font.getBestCmap()
    wanted = sorted((used_codepoints() | ALWAYS) & set(cmap))
    opts = subset.Options()
    opts.layout_features = ["*"]  # ZWJ dizileri (ör. 👨‍👩‍👧) GSUB bağlarıyla gelir
    opts.notdef_outline = True
    opts.name_IDs = ["*"]
    opts.name_languages = ["*"]
    sub = subset.Subsetter(opts)
    sub.populate(unicodes=wanted)
    sub.subset(font)
    font.save(OUT)
    print(f"{len(wanted)} karakter, {SRC.stat().st_size // 1024} KB -> {OUT.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
