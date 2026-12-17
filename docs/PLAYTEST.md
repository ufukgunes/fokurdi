# Kapalı test rehberi (5–10 çocuk)

Oturumu yürütecek kişi için. Amaç spec 12'deki hedefleri ölçmek ve çocukların nerede takıldığını görmek.
Hedefler: ilk keşfe kadar 20 sn'den az, ilk oturumda en az 8 keşif. Ayrıca spec 16'daki paket sorusu da sorulur:
çocuklar en çok hangi ücretli laboratuvarı merak ediyor (Uzay, Okyanus, Dinozor, Tatlı Mutfağı, Kış, Sihirli Orman)?
Altısı da açılışta var (karar #48, #66, #70);
cevap mağaza görsellerinde ve haritada hangisinin öne çıkacağını belirler.

## Hazırlık

- **Sürüm:** web deneme sürümü (`Web (deneme)`, README) ya da tablete kurulan hata ayıklama derlemesi.
  İkisinde de bütün paketler açıktır ve Ebeveyn Alanı'nın en altında **Deneme ölçümleri** görünür.
  Mağaza sürümünde bu bölüm yoktur.
  Paketler açık olsa da yeni çocuğun Ev rafı dört elementle (💧🔥🟫💨) başlar; 🌌 ve 🦴 ilk sipariş
  teslim edilince rafa gelir (öğretici sade kalsın diye). Bu beklenen davranıştır.
- **Cihaz:** şarjlı, ses açık (seslendirme kaydı yoksa sözler cihazın sesiyle okunur), bildirimler kapalı.
  Tablet tercih edin; çocukların çoğu evde tablet kullanır.
- **Her çocuk sıfırdan başlar.** Bir cihazda en çok 3 profil olur. Her çocuktan sonra ölçümleri kaydedin
  (aşağıda), sonra *Ebeveyn Alanı > İlerlemeyi sıfırla* yapın. Ölçümler oyun ilk açıldığında başlar.
- **İzin:** veliden sözlü ya da yazılı izin alın. Çocuğun yüzünü çekmeyin; gerekirse yalnız ekranı ve elleri çekin.
  Ölçümler cihazda kalır, hiçbir yere gönderilmez.

## Oturum (15–20 dakika)

1. **Giriş (1 dk).** Çocuğa yalnız şunu söyleyin: "Bu bir oyun. İstediğin gibi oyna, ben de seni izleyeceğim."
   Nasıl oynanacağını anlatmayın; ilk dakikayı oyunun öğreticisi yönetmeli.
2. **Serbest oyun (10 dk).** Yardım etmeyin. Çocuk 60 saniyeden uzun takılırsa önce "Fokurdi ne istiyor sence?" diye
   sorun. Hâlâ takılıyorsa ampul (ipucu) düğmesini gösterin. Her müdahaleyi forma yazın.
3. **Renk Kazanı (3 dk).** Haritadan Renk Kazanı'na geçmesini bekleyin; 5 dakikada kendisi bulamazsa gösterin.
4. **Paket sorusu (1 dk).** Haritayı açıp altı ücretli laboratuvarın kapılarını gösterin: "Hangisine gitmek isterdin?"
   Cevabı ve nedenini yazın.
5. **Bitiş.** "Teşekkürler, çok yardımcı oldun!" Ölçümleri kaydedin (aşağıda).

## Gözlem formu (çocuk başına)

| Alan | Not |
|---|---|
| Yaş, okuma biliyor mu | |
| İlk keşfe kadar (sn) | Deneme ölçümleri'nden |
| İlk 10 dakikada keşif | Deneme ölçümleri'nden |
| Karışım / hapşırık / ipucu | Deneme ölçümleri'nden |
| Takıldığı yerler (ne zaman, nerede, ne kadar) | |
| Güldüğü, sevindiği anlar | |
| Anlamadığı düğme ya da ekran | |
| Okuma gerektiren bir yerde durdu mu | |
| Sürükle-bırakta zorlandı mı (bırakamadı, yanlış yere attı) | |
| Sesi anladı mı (öğe adları, Fokurdi) | |
| Müdahaleler (ne söylendi, ne zaman) | |
| Hangi laboratuvar (Uzay, Okyanus, Dinozor, Tatlı Mutfağı, Kış, Sihirli Orman), neden | |

**Ölçümleri kaydetmek:** kilit düğmesi → ebeveyn kilidi → Ebeveyn Alanı'nı en alta kaydırın → **Deneme ölçümleri**
bölümünün fotoğrafını çekin ya da değerleri forma yazın.

## Veli soruları (2 dk)

1. Bu oyunu çocuğunuz için satın alır mıydınız? Ücretsiz bölüm yeterli mi, ek laboratuvar alır mısınız?
2. Ek laboratuvar için ne kadar ödemeyi makul bulursunuz?
3. Süre sınırını (Fokurdi'nin uyuması) kullanır mıydınız? Kaç dakika?
4. Ebeveyn Alanı'ndaki "Evde Deneyin" kartlarından birini yapar mıydınız?
5. "Reklamsız ve internetsiz" olması seçiminizi etkiler mi?

## Sonuçları değerlendirme

| Görülen | Olası değişiklik |
|---|---|
| İlk keşif 20 sn'den uzun | Öğretici el daha erken ve daha belirgin; ilk iki malzeme daha büyük parlasın |
| 10 dakikada 8'den az keşif | İlk 10 keşfin tariflerini kolaylaştır (`tools/Balance.tscn`), takılınca malzeme gösterme daha erken |
| Çok hapşırık, az keşif | Raf sırası: işe yarayan malzemeler öne (karar #54) |
| Okuma gerektiren yerde durma | O metni ikonla ya da sesle değiştir |
| Sürükle-bırak zorluğu | Bırakma alanını büyüt, kısa dokunuşla atma zaten var; öğreticide göster |
| Paket sorusunda açık tercih | O paketi mağaza görsellerinde ve haritada öne al (`packs.csv` `sort`) |

Sonuçları ve kararları `docs/DECISIONS.md`'ye yeni satır olarak yazın.
