# 1.1 — What's New metni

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
