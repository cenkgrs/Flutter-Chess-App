# App Store — canlı mağaza metinleri

Bu dosya App Store Connect'te **şu an duran** metinleri tutar. Uygulamanın ne
topladığı değiştiğinde App Privacy bölümü de güncellenmeli.

28 Aralık 2026'da 1.3'te girilen metinlerle eşitlendi. 1.4 ile girilecekler de
işlendi: App Privacy tablosu, inceleme notu, Premium paragrafındaki reklam
cümlesi ve anahtar kelimelerde `stockfish` yerine `offline`.

8 Aralık 2026'da gerçek ASC içeriğiyle eşitlenmişti: buradaki 1.0 açıklaması hiç
yayına girmemiş bir taslaktı ve 1.1 hazırlanırken karışıklığa yol açtı. Bir
alanı ASC'de değiştirirsen burayı da değiştir; ayrışırlarsa ASC doğrudur.

## App Privacy

1.3 ve öncesinde izleme yoktu. **1.4 ile değişiyor, build gönderilmeden önce
App Privacy güncellenmeli.** Kalemler Google'ın AdMob için yayımladığı listeden
çıkarıldı; göndermeden önce güncel hâline bak:
https://developers.google.com/admob/ios/privacy/data-disclosure

| Kategori | Kalem | Amaç | Bağlı mı | İzleme |
|---|---|---|---|---|
| Contact Info | Email Address | App Functionality | Evet | Hayır |
| Identifiers | User ID | App Functionality, Analytics | Evet | Hayır |
| Identifiers | Device ID | Third-Party Advertising, Analytics | Evet | **Evet** |
| Location | Coarse Location | Third-Party Advertising | Evet | **Evet** |
| Usage Data | Product Interaction | Analytics, Third-Party Advertising | Evet | **Evet** |
| Usage Data | Advertising Data | Third-Party Advertising | Evet | **Evet** |
| Diagnostics | Crash Data, Performance Data | Analytics, Third-Party Advertising | Evet | Hayır |
| User Content | Gameplay Content | App Functionality | Evet | Hayır |
| Purchases | Purchase History | Analytics | Evet | Hayır |

Neyin nereden geldiği:

- **Email Address** — yalnızca hesap açarken; Supabase `auth.users`. Misafir
  oynayan hiçbir şey vermiyor.
- **User ID** — `profiles.id`, oyun ve analitik satırlarının sahibi.
- **Product Interaction** — `analytics_events`: uygulama açılışı, oyun başlama
  ve bitişi, asistan ve analiz kullanımı, tema değişimi. Olay adı ve zaman
  dışında içerik tutulmuyor.
- **Gameplay Content** — oyunlar, hamleler, bulmaca denemeleri, düello
  sonuçları, puanlar.
- **Purchases** — abonelik başladığında/geri yüklendiğinde bir olay satırı
  yazılıyor. Fiyat, kart veya makbuz bilgisi tutulmuyor; ödemeyi Apple işliyor.

Toplanmayanlar — bu kalemlerde **hayır** işaretle: kesin konum, kişiler,
fotoğraf, sağlık, finans bilgisi, hassas veri, arama geçmişi.

## App Review Information

Build yüklenip işlenmeden bu bölüm görünmez. Göründüğünde:

- İletişim: ad, soyad, telefon, e-posta.
- **Sign-in required: evet.** Demo hesabı ver — online oyun, arkadaş odası ve
  bulmaca düellosu giriş istiyor.
- Notes:

```
ROK is a chess app. Most of it works without an account: play against the
engine, the in-game assistant, post-game analysis, and board and piece themes.

An account is required for rated puzzles, the daily puzzle, online play,
friend rooms, puzzle duels and the rating boards. Please use the demo account
above. Without one, the Puzzles tab offers three sample puzzles.

New in 1.4: the app shows ads through Google AdMob to players without ROK
Premium. One may appear after a finished game against the computer, starting
from the third game. The App Tracking Transparency prompt appears once, after
the second finished game. To see it quickly, start a game against the computer,
tap Review, then Resign, and return to the menu, twice. The app works the same if tracking is refused.

Without Premium, every user gets one assisted game and one analysis per day,
and can watch a rewarded ad for one more. ROK Premium removes the ads and the
daily limit, and unlocks four of the nine boards and four of the nine piece
sets. It is reached from the Profile tab at the bottom right, then
"ROK Premium".

The chess engine is Patricia, used under the MIT license. Notices are in the
app under Profile > Settings > Licenses.
```

Notun içindeki yol tarifleri arayüz değiştikçe eskiyor. 1.1'de ikisi birden
eskimişti: Premium artık profil ikonundan değil sağ üstteki menü düğmesinden
açılıyor, açık kaynak bildirimi de Profile'dan Settings'e taşındı. Arayüzde
bir giriş noktası taşındığında bu notu da güncelle — reviewer tarifi takip
edip bulamazsa ret geliyor.

## Metadata

Birincil dil **İngilizce (U.S.)**, hedef kitle yurt dışı. Türkçe yerelleştirme
aynı alanların altında. Almanca ve Rusça uygulama içinde çevrili ama mağaza
metni girilmedi; girilmezse Apple İngilizce'yi gösterir.

### English (U.S.) — primary

**Name (30):** ROK Chess
**Subtitle (30):** Play, Solve, Improve

**Promotional Text (170):**
```
An in-game assistant that names the move and says why. Rated boards for every
clock, daily puzzles, puzzle duels, and nine board and piece sets to play on.
```

**Description:**
```
Play chess your way with ROK Chess.

Challenge players online and improve your game through puzzles and
competitive puzzle duels.

FEATURES

• Play rated games online
• Solve chess puzzles and compete in puzzle duels
• Play the computer at any level, from your first game to full strength
• Get guidance from the built-in chess assistant
• Use premoves for faster online play
• Draw arrows and mark squares on the board
• Climb rating boards in bullet, blitz, rapid and classical
• Play on nine boards and nine piece sets
• Share a finished game as a picture with its moves
• Choose from English, Turkish, German, and Russian
• See your mistakes after every game, move by move

Whether you want a quick match, focused puzzle practice, or a deeper look at
your position, ROK Chess keeps everything in one clean chess experience.

ROK PREMIUM
Without Premium you get one assisted game and one game review per day. ROK
Premium makes both unlimited, removes the ads and unlocks four of the nine
boards and four of the nine piece sets. Available monthly or yearly. Payment is charged to your Apple
Account at confirmation of purchase. The subscription renews automatically
unless cancelled at least 24 hours before the end of the current period;
manage or cancel it in your Apple Account settings.

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://cenkgrs.github.io/rok-site/privacy.html
```

**Keywords (100):**
```
puzzle,tactics,board game,strategy,online,duel,offline,endgame,coach,blitz,elo,rating
```

`chess` bilerek yok: Apple uygulama adını zaten indeksliyor ve ad "ROK Chess".
Türkçe tarafta `satranç` duruyor, çünkü o ada dahil değil.

### Neden EULA açıklamanın içinde

4 Kasım 2026'da 1.0 bu yüzden reddedildi: abonelik satan bir uygulamanın
EULA bağlantısı **App Store ürün sayfasında** görünmek zorunda; uygulamanın
içinde olması yetmiyor. Apple'ın standart EULA'sını kullandığımız için
bağlantıyı her yerelleştirmenin açıklamasına koymak yeterli — App Store
Connect'e ayrı bir custom EULA yüklemeye gerek yok.

Yeni dil eklenirse bu iki satır da eklenmeli.

### Türkçe

8 Aralık 2026'da, 1.1 ile birlikte açıldı. Ekran görüntüleri ve adlar birincil
dilden türetiliyor; dile özel girilen yalnızca description ve keywords.

**Subtitle (30):** Satranç, bulmaca ve düello

**Promotional Text (170):**
```
Oyunda hangi hamleyi neden oynaman gerektiğini söyleyen bir asistan. Her tempo
için ayrı sıralama, günlük bulmaca, bulmaca düellosu, dokuz tahta ve dokuz taş
seti.
```

**Description:**
```
ROK Chess ile satrancı kendi tarzında oyna.

Çevrimiçi rakiplere meydan oku, bulmacalar ve bulmaca düellolarıyla oyununu
geliştir.

ÖZELLİKLER

• Çevrimiçi dereceli oyunlar
• Satranç bulmacaları ve bulmaca düelloları
• İlk oyunundan motorun tam gücüne kadar her seviyede bilgisayara karşı oyna
• Yerleşik satranç asistanından yol gösterme
• Çevrimiçi oyunda hız kazandıran ön hamle
• Tahtaya ok çizme ve kare işaretleme
• Bullet, blitz, rapid ve klasik için ayrı puan tabloları
• Dokuz tahta ve dokuz taş seti
• Biten maçı resim olarak ve hamleleriyle paylaşma
• Türkçe, İngilizce, Almanca ve Rusça
• Her oyundan sonra hatalarını hamle hamle gör

Hızlı bir maç, odaklı bir bulmaca çalışması ya da konumuna daha derin bir
bakış — ROK Chess hepsini tek bir sade satranç deneyiminde tutuyor.

ROK PREMIUM
Premium olmadan günde bir asistanlı maç ve bir maç incelemesi yapabilirsin.
ROK Premium ikisini de sınırsız yapar, reklamları kaldırır, ayrıca dokuz
tahtanın dördünü ve dokuz taş setinin dördünü açar. Aylık ve yıllık seçenekler var. Ödeme, satın alma
onaylandığında Apple Hesabından tahsil edilir. Abonelik, dönem bitiminden en
az 24 saat önce iptal edilmedikçe otomatik yenilenir; Apple Hesap ayarlarından
yönetebilir veya iptal edebilirsin.

Kullanım Koşulları (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Gizlilik Politikası: https://cenkgrs.github.io/rok-site/privacy.html
```

**Keywords (100):**
```
satranç,chess,bulmaca,puzzle,online,düello,strateji,tahta oyunu,taktik,zeka,açılış,elo
```

### Her iki dilde ortak

**Category:** Primary Games → Board. Secondary Games → Strategy.
**Age rating:** 4+ (şiddet, kumar ve kullanıcı içeriği yok; sohbet yok).
**Copyright:** 2026 Cenk Gürses
**Support URL:** https://cenkgrs.github.io/rok-site/support.html
**Privacy Policy URL:** https://cenkgrs.github.io/rok-site/privacy.html

## Ekran görüntüleri

**Yüklenecek klasör: `store/marketing/1206x2622/`.** 1.3'te kabul edilen ve
mağazada duran görseller 1206 × 2622. App Store Connect'teki alan 1320, 1290,
1284 ve 1242 genişliklerini "File dimensions are invalid" diye reddetti
(29.12.2026). Başka boyut deneme.

Zorunlu set: **iPhone with Dynamic Island (medium display)**, 1179 × 2556.
iPhone 14 Pro tam bu ölçüyü verir, yani görüntüler doğrudan telefondan
alınabilir. App Store Connect bu kareleri küçük cihazlara kendisi ölçekler, o
yüzden başka boyut yüklemek gerekmez. Alfa kanalı olmamalı — telefonun kendi
ekran görüntüsü zaten PNG/opak.

Çekilmiş hâlleri `store/screenshots/` altında, yükleme sırasına göre
adlandırılmış (klasör `.gitignore`'da; repo public ve kareler birkaç MB):

1. `01-assistant.png` — asistanlı maç, balon açık, ok tahtada
2. `02-game-review.png` — motor analizi, değerlendirme çubuğu, rozetler
3. `03-daily-puzzle.png` — seri, süre ve seviye rozetleri
4. `04-home-menu.png` — menü, dört mod birden
5. `05-board-appearance.png` — tahta ve taş seçimi

`06-play-modes.png` de var ama arkası karartılmış bir popup olduğu için
galeride sönük duruyor; yüklenmedi.

Premium ekranı Paid Apps sözleşmesi aktifleşip fiyatlar görünmeden
çekilemiyor. Apple review için zorunlu değil, abonelik ürünlerinin kendi
ekran görüntüsü alanı için gerekiyor.

Kişisel e-posta, test kullanıcı adı veya hata mesajı görünmemeli.
