# Patricia, ROK içinde

[Patricia](https://github.com/Adam-Kulju/Patricia) 5.1, commit
`a2169f30ed4bb53a1d7ad98b2a105f09ffa2ecb8`, MIT (`LICENSE`). İçindeki Fathom da
MIT (`src/engine/fathom/LICENSE.txt`). Sinir ağları `src/nets` altında, toplam
4,7 MB, derlemede kütüphaneye gömülür; hiçbir şey indirilmez.

`src/rok_engine.cpp`, `src/rok_tablebase.cpp` ve `lib/patricia.dart` ROK'a
aittir. Motorun kendi dosyalarında yapılan değişiklikler:

- `uci.h`: komutlar `std::cin` yerine `rok_read_line` ile okunur, `setvbuf`
  satırları çıkarıldı, arama iş parçacığı `RokThread` (8 MB yığın).
- `position.h`, `bitboard.h`: okunamayan konumda `exit(1)` yerine
  `rok_fatal()`; uygulamayı kapatmaz.

Dikkat: bu motor `UCI_LimitStrength true` komutunu Chess960 açma komutu sayar,
`Skill_Level` ise hamle geçmişi ister. ROK ikisini de göndermez; güç ayarı
`lib/prototype/engine_strength.dart` içindedir.
