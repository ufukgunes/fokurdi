class_name Licenses
extends RefCounted
## Açık kaynak lisans bildirimleri (Ebeveyn Alanı > Gizlilik > Açık kaynak lisansları).
## Godot'nun MIT lisansı ve motorun içindeki üçüncü taraf bileşenler (FreeType, yazı tipleri...) motorun kendisinden
## okunur (Engine.get_license_text / get_copyright_info / get_license_info); oyunun eklediği bileşenler aşağıda.
## Yeni bir eklenti ya da yazı tipi eklenince buraya da eklenir.

const EMOJI_OFL := "res://art/fonts/OFL.txt"

## addons/GodotGooglePlayBilling/LICENSE ile aynı (test denetler); eklenti yalnız Android (Play) derlemesine girer.
const PLAY_BILLING_LICENSE := """MIT License

Copyright (c) 2020 Godot Engine contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""


## ios/plugins/ios-in-app-purchase/LICENSE ile aynı (test denetler); eklenti yalnız iOS derlemesine girer (karar #76).
const IOS_IAP_LICENSE := """MIT License

Copyright (c) 2025-2026 Hiroki Taira

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""


## Bildirimlerin tamamı (İngilizce; lisans metinlerinin aslı İngilizcedir).
static func text() -> String:
	var parts := PackedStringArray()
	parts.append("Fokurdi v%s uses the following open-source software and fonts." \
			% ProjectSettings.get_setting("application/config/version", "?"))
	parts.append(_head("Godot Engine (godotengine.org)") + Engine.get_license_text())
	parts.append(_head("Noto Color Emoji font") + "Copyright 2022 Google Inc.\n\n" + _read(EMOJI_OFL))
	parts.append(_head("Godot Google Play Billing (Android)") + PLAY_BILLING_LICENSE)
	parts.append(_head("Godot iOS plugin for In-App purchase (iOS)") + IOS_IAP_LICENSE)
	var comp := PackedStringArray()
	for c in Engine.get_copyright_info():
		var lines := PackedStringArray([String(c.name)])
		for p in c.parts:
			for cr in p.copyright:
				lines.append("  (c) " + String(cr))
			lines.append("  License: " + String(p.license))
		comp.append("\n".join(lines))
	parts.append(_head("Third-party components in Godot Engine") + "\n\n".join(comp))
	var texts := Engine.get_license_info()
	for k in texts:
		parts.append(_head("License: " + String(k)) + String(texts[k]))
	return "\n\n".join(parts) + "\n"


static func _head(title: String) -> String:
	return "==== %s ====\n\n" % title


static func _read(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return f.get_as_text() if f else ""
