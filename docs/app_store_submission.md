# App Store — canlı mağaza metinleri

Bu dosya App Store Connect'te **şu an duran** metinleri tutar. Uygulamanın ne
topladığı değiştiğinde App Privacy bölümü de güncellenmeli.

8 Aralık 2026'da gerçek ASC içeriğiyle eşitlendi: buradaki 1.0 açıklaması hiç
yayına girmemiş bir taslaktı ve 1.1 hazırlanırken karışıklığa yol açtı. Bir
alanı ASC'de değiştirirsen burayı da değiştir; ayrışırlarsa ASC doğrudur.

## App Privacy

Apple'ın sorduğu her kalem, uygulamanın gerçekten yazdığı veriden çıkarıldı.
Hepsi hesaba bağlı (**Linked to You**), çünkü satırlar `auth.uid()` ile
ilişkilendiriliyor. Hiçbiri izleme (**Tracking**) için kullanılmıyor — üçüncü
tarafa veri verilmiyor, reklam ağı yok. "Used for Tracking" sorusuna her
kalemde **hayır**.

| Kategori | Kalem | Amaç | Bağlı mı |
|---|---|---|---|
| Contact Info | Email Address | App Functionality | Evet |
| Identifiers | User ID | App Functionality, Analytics | Evet |
| Usage Data | Product Interaction | Analytics | Evet |
| User Content | Gameplay Content | App Functionality | Evet |
| Purchases | Purchase History | Analytics | Evet |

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

Toplanmayanlar — bu kalemlerde **hayır** işaretle: konum, kişiler, fotoğraf,
sağlık, finans bilgisi, hassas veri, arama geçmişi, tanılama/çökme kaydı,
reklam verisi. Uygulamada reklam SDK'sı ve çökme raporlama aracı yok.

## App Review Information

Build yüklenip işlenmeden bu bölüm görünmez. Göründüğünde:

- İletişim: ad, soyad, telefon, e-posta.
- **Sign-in required: evet.** Demo hesabı ver — online oyun, arkadaş odası ve
  bulmaca düellosu giriş istiyor.
- Notes:

```
ROK is a chess app. Most of it works without an account: play against the
engine, puzzles, daily puzzle, board and piece themes.

An account is required for online play, friend rooms, puzzle duels and the
rating boards. Please use the demo account above.

ROK Premium removes the daily limit on the in-game assistant and on post-game
analysis, and unlocks four of the nine boards and four of the nine piece
sets. A signed-in free user gets one assisted game and one analysis per day;
guests are not limited. The subscription is reached from the menu button at
the top right of the home screen, then "ROK Premium".

The chess engine is Stockfish, licensed under GPL-3.0-or-later. The licence
notice and a link to the exact source revision of this build are in the app
under Settings > Open source.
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
**Subtitle (30):** Play, learn, solve, duel

**Promotional Text (170):**
```
An in-game assistant that names the move and says why. Rated boards for every
clock, daily puzzles, puzzle duels, and nine board and piece sets to play on.
```

**Description:**
```
Play chess your way with ROK Chess.

Challenge players online, continue interrupted matches without losing your
position, and improve your game through puzzles and competitive puzzle duels.

FEATURES

• Play online chess with reliable match recovery
• Continue active games after reconnecting
• Solve chess puzzles and compete in puzzle duels
• Practice against the computer
• Get guidance from the built-in chess assistant
• Use premoves for faster online play
• Draw arrows and mark squares on the board
• Climb rating boards in bullet, blitz, rapid and classical
• Play on nine boards and nine piece sets
• Share a finished game as a picture with its moves
• Choose from English, Turkish, German, and Russian
• Review your games and track your progress

Whether you want a quick match, focused puzzle practice, or a deeper look at
your position, ROK Chess keeps everything in one clean chess experience.

ROK PREMIUM
Free accounts get one assisted game and one game review per day. ROK Premium
makes both unlimited and unlocks four of the nine boards and four of the nine
piece sets. Available monthly or yearly. Payment is charged to your Apple
Account at confirmation of purchase. The subscription renews automatically
unless cancelled at least 24 hours before the end of the current period;
manage or cancel it in your Apple Account settings.

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://cenkgrs.github.io/rok-site/privacy.html
```

**Keywords (100):**
```
puzzle,tactics,board game,strategy,online,duel,stockfish,endgame,coach,blitz,elo,rating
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
Hamleyi adıyla söyleyen bir oyun içi asistan. Her saat için puan tablosu,
günlük bulmacalar, bulmaca düellosu ve dokuz tahta ile taş seti.
```

**Description:**
```
ROK Chess ile satrancı kendi tarzında oyna.

Çevrimiçi rakiplere meydan oku, kesilen maçlara konumunu kaybetmeden devam
et, bulmacalar ve bulmaca düellolarıyla oyununu geliştir.

ÖZELLİKLER

• Bağlantı koptuğunda maçı kaybettirmeyen çevrimiçi satranç
• Yeniden bağlandığında kaldığı yerden süren oyunlar
• Satranç bulmacaları ve bulmaca düelloları
• Bilgisayara karşı alıştırma
• Yerleşik satranç asistanından yol gösterme
• Çevrimiçi oyunda hız kazandıran ön hamle
• Tahtaya ok çizme ve kare işaretleme
• Bullet, blitz, rapid ve klasik için ayrı puan tabloları
• Dokuz tahta ve dokuz taş seti
• Biten maçı resim olarak ve hamleleriyle paylaşma
• Türkçe, İngilizce, Almanca ve Rusça
• Maçlarını inceleme ve gelişimini takip etme

Hızlı bir maç, odaklı bir bulmaca çalışması ya da konumuna daha derin bir
bakış — ROK Chess hepsini tek bir sade satranç deneyiminde tutuyor.

ROK PREMIUM
Ücretsiz hesaplar günde bir asistanlı maç ve bir maç incelemesi yapabilir.
ROK Premium ikisini de sınırsız yapar, ayrıca dokuz tahtanın dördünü ve dokuz
taş setinin dördünü açar. Aylık ve yıllık seçenekler var. Ödeme, satın alma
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
