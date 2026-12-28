# Sürüm notları

8 Aralık 2026'da App Store Connect'e girilen sürüm notu. Diğer bütün mağaza
alanları (açıklama, anahtar kelimeler, App Review notu) `app_store_submission.md`
içinde, canlı hâlleriyle duruyor — ikisini karıştırma.

### What's New in This Version

1.0'da bu alan boştu (ilk sürüm), 1.1'de zorunlu.

**English (U.S.):**

```
A board that is painted, not drawn. Every square is now rendered as the
material its skin names — wood grain, marble veining, slate, ice — and the
pieces no longer repeat the silhouette of the square they stand on.

RANKINGS
A rating board for every pool: bullet, blitz, rapid and classical. Find a
player on it and challenge them at whichever clock you like.

SHARE THE GAME
A finished game leaves ROK as a picture of the final position, with the
moves attached in PGN.

PROMOTION, SHOWN
When a pawn reaches the last rank you now pick the piece itself, drawn in
your own set on your own board, instead of reading four words.

ALSO
A settings page of its own, so the profile is a profile again. An opening
tour that says what the app is before leaving you with it. An evening
reminder while the day's puzzle is still open. Four boards and four piece
sets added to ROK Premium.
```

**Türkçe:**

```
Çizilen değil, boyanan bir tahta. Her kare artık skininin adını taşıdığı
malzeme olarak işleniyor — ahşap damarı, mermer deseni, arduvaz, buz — ve
taşlar üstünde durdukları karenin siluetini tekrarlamıyor.

SIRALAMA
Her havuz için ayrı puan tablosu: bullet, blitz, rapid ve klasik. Tablodan
bir oyuncu seç, istediğin saatle meydan oku.

MAÇI PAYLAŞ
Biten oyun, son konumun resmi olarak ve hamleleri PGN hâlinde ekli şekilde
uygulamadan çıkıyor.

TERFİ, GÖSTEREREK
Piyon son sıraya ulaştığında artık dört kelime okumuyorsun; taşın kendisini,
kendi setinde ve kendi tahtanda görerek seçiyorsun.

AYRICA
Kendine ait bir ayarlar sayfası, profil yeniden profil olsun diye. Seni
uygulamayla baş başa bırakmadan önce ne olduğunu anlatan bir tanıtım turu.
Günün bulmacası hâlâ açıkken gelen akşam hatırlatması. ROK Premium'a eklenen
dört tahta ve dört taş seti.
```

---

## 1.1 gönderilirken çıkan dersler

- Dosyadaki açıklama metni ASC'dekiyle aynı değildi; dosyadaki hiç yayına
  girmemiş bir taslaktı. Artık `app_store_submission.md` canlı metni tutuyor.
- Türkçe yerelleştirme 1.1 ile açıldı. Ekran görüntüleri ve adlar birincil
  dilden türetiliyor, ayrıca yüklemek gerekmedi; dile özel girilen yalnızca
  description ve keywords.
- Açıklamada abonelikten hiç bahsedilmiyordu. Abonelik satan bir uygulamada
  bu 3.1.2 üzerinden ret sebebi; ROK PREMIUM paragrafı o yüzden eklendi.
- Yaş derecelendirmedeki Location Sharing / Dating soruları 15 Ocak 2027'ye
  kadar zorunlu değil, gönderimi engellemiyor.
- Xcode 26.2 SDK ile yüklemede uyarı çıkıyor: Nisan 2027'den sonra iOS 27 SDK
  zorunlu olacak. O tarihe kadar sorun değil.

---

## 1.2 — What's New

**English (U.S.):**

```
FOUR NEW LEVELS FOR BEGINNERS
Stockfish does not go below 1320, and 1320 is no beginner — it plays sound
chess and beats a new player every time. The four levels now below it work
differently: the engine ranks its best moves and then plays one from further
down the list, so the move is a real move that happens to be bad. They carry
no rating, because they are not rated.
```

**Türkçe:**

```
YENİ BAŞLAYANLAR İÇİN DÖRT SEVİYE
Stockfish 1320'nin altına inmiyor ve 1320 bir başlangıç seviyesi değil —
sağlam oynuyor ve yeni bir oyuncuyu her seferinde yeniyor. Artık onun altında
duran dört seviye farklı çalışıyor: motor en iyi hamleleri sıralıyor, sonra
listenin altından birini oynuyor. Yani oynadığı hamle gerçek bir hamle,
sadece kötü bir hamle. Bu seviyelerin derecesi yok, çünkü derecelendirilmiş
değiller.
```

### Nereden çıktı

14.12.2026'da bir kullanıcı 1800'den 1500'e, oradan 1320'ye indi ve en altta
üst üste yedi oyun kaybetti; biri 112 hamle sürdü. Kayıt olmadan çıktı.
Analitikteki bu tek oturum, "Başlangıç" etiketinin tutamadığı bir söz
verdiğini gösterdi.

İlk denenen çözüm sığ aramaydı ve işe yaramadı: Stockfish bir plilik aramada
bile taş alışverişlerini sonuna kadar hesapladığı için taş bırakmıyor.
Telefonda oynanınca fark edildi, testlerle değil.

---

## 1.3 — What's New

**English (U.S.):**

```
Lost a game? Tap "Show my mistakes" and see where it went wrong, move by
move.

Small fixes.
```

**Türkçe:**

```
Oyunu mu kaybettin? "Hatalarımı göster"e dokun, nerede hata yaptığını
hamle hamle gör.

Küçük düzeltmeler.
```

Mağaza görselleri de bu sürümle değişiyor: `store/marketing/01`–`05`,
İngilizce (U.S.) altında iPhone 6.9" alanına, bu sırayla.

### Nereden çıktı

13–19.12.2026 arasında 70 oyun bitti, hiç analiz yapılmadı. Oyun sonundaki
"Motor analizi" iki satırın arasında düz bir yazıydı ve basınca analiz
başlamıyordu: açılan ekranda aynı isimli düğmeye bir daha basmak gerekiyordu.
İlk dokunuş kaydedilmediği için kaç kişinin orada vazgeçtiği bilinmiyor.

Aynı hafta biten oyunların dikkat çeken bir kısmı berabereydi. `game_finished`
artık sebebi (`reason`) ve patı kimin yaptığını (`by`) da yazıyor.

## 1.4 — What's New

**English (U.S.):**

```
A new look. Home, Puzzles, Play, Rankings and Profile are now one tap away
at the bottom of the screen.

Out of analysis or assisted games for today? Watch a short ad and get one
more.

Games against the computer now show an ad from time to time. Premium has no
ads.
```

**Türkçe:**

```
Yeni görünüm. Ana sayfa, Bulmaca, Oyna, Sıralama ve Profil artık ekranın
altında, tek dokunuş uzağında.

Günlük analiz ya da asistan hakkın bitti mi? Kısa bir reklam izle, bir hak
daha kazan.

Bilgisayara karşı maçların arasında artık zaman zaman reklam çıkıyor.
Premium'da reklam yok.
```

29.12.2026'da derleme 7 ile incelemeye gönderildi. App Privacy aynı gün
güncellendi: izleme evet, yaş anketinde Advertising evet, derece 4+ kaldı.
