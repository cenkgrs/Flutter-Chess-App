// English, German, Russian. Turkish source keys keep the existing copy auditable.
const translations = <String, List<String>>{
  'Tur başına 30 saniye\nHız puan kazandırır, yanlışlar puanı azaltır.': [
    'Thirty seconds a turn\nSpeed earns points; mistakes reduce them.',
    'Dreißig Sekunden pro Zug\nTempo bringt Punkte, Fehler kosten welche.',
    'Тридцать секунд на ход\nСкорость даёт очки, ошибки их снимают.'
  ],
  'Davet gönderildi · 5 dakika geçerli': [
    'Invite sent · valid for 5 minutes',
    'Einladung gesendet · 5 Minuten gültig',
    'Приглашение отправлено · действует 5 минут'
  ],
  'OYUNA BAŞLA': ['START A GAME', 'SPIEL STARTEN', 'НАЧАТЬ ИГРУ'],
  'Çevrimiçi · arkadaş · bilgisayar': [
    'Online · a friend · the computer',
    'Online · Freund · Computer',
    'Онлайн · друг · компьютер'
  ],
  'ARKADAŞLA OYNA': ['PLAY A FRIEND', 'MIT FREUND SPIELEN', 'ИГРА С ДРУГОМ'],
  'Zorluk + hız bonusu · İpucu puan kazandırmaz\nYanlış denemeler puanı azaltır.':
      [
    'Difficulty + speed bonus · Hints earn no points\nWrong tries reduce your score.',
    'Schwierigkeit + Tempobonus · Tipps bringen keine Punkte\nFalsche Versuche verringern die Punkte.',
    'Сложность + бонус за скорость · Подсказки не дают очков\nОшибки уменьшают счёт.'
  ],
  '10 bulmaca · 30 saniyelik turlar': [
    '10 puzzles · 30-second turns',
    '10 Rätsel · 30-Sekunden-Züge',
    '10 задач · ходы по 30 секунд'
  ],
  'ARKADAŞLAR': ['FRIENDS', 'FREUNDE', 'ДРУЗЬЯ'],
  'Abonelikler yüklenemedi': [
    'Could not load subscriptions',
    'Abos konnten nicht geladen werden',
    'Не удалось загрузить подписки'
  ],
  'Bu maç kaydedilmeyecek. Çıkmak istiyor musun?': [
    'This game will not be saved. Leave it?',
    'Diese Partie wird nicht gespeichert. Verlassen?',
    'Эта партия не сохранится. Выйти?'
  ],
  'CANLI · Rakibin tahtası': [
    'LIVE · Opponent’s board',
    'LIVE · Brett des Gegners',
    'ПРЯМОЙ ЭФИР · доска соперника'
  ],
  'DAVET KODU OLUŞTUR': [
    'CREATE INVITE CODE',
    'EINLADUNGSCODE ERSTELLEN',
    'СОЗДАТЬ КОД'
  ],
  'DAVET KODUN': ['YOUR INVITE CODE', 'DEIN EINLADUNGSCODE', 'ВАШ КОД'],
  'HESAP': ['ACCOUNT', 'KONTO', 'АККАУНТ'],
  'MENÜYE DÖN': ['BACK TO MENU', 'ZURÜCK ZUM MENÜ', 'В МЕНЮ'],
  'Maçtan çık': ['Leave the game', 'Partie verlassen', 'Выйти из партии'],
  'ODAYA KATIL': ['JOIN ROOM', 'RAUM BEITRETEN', 'ВОЙТИ В КОМНАТУ'],
  'OYUN TAMAMLANDI': ['GAME OVER', 'PARTIE BEENDET', 'ПАРТИЯ ОКОНЧЕНА'],
  'OYUNA DAVET ET': [
    'INVITE TO A GAME',
    'ZUM SPIEL EINLADEN',
    'ПРИГЛАСИТЬ В ИГРУ'
  ],
  'PROFİLİM': ['MY PROFILE', 'MEIN PROFIL', 'МОЙ ПРОФИЛЬ'],
  'SON MAÇLAR': ['RECENT GAMES', 'LETZTE PARTIEN', 'ПОСЛЕДНИЕ ПАРТИИ'],
  'TUR ÖZETİ': ['ROUND SUMMARY', 'RUNDENÜBERSICHT', 'ИТОГИ РАУНДА'],
  'Tamam': ['OK', 'OK', 'ОК'],
  'TÜM ZAMANLAR · İLK 100': [
    'ALL TIME · TOP 100',
    'ALLE ZEITEN · TOP 100',
    'ЗА ВСЁ ВРЕМЯ · ТОП-100'
  ],
  'ÇEVRİMİÇİ OYUN': ['ONLINE PLAY', 'ONLINE SPIELEN', 'ОНЛАЙН-ИГРА'],
  'RAKİP GÜCÜ': ['OPPONENT STRENGTH', 'GEGNERSTÄRKE', 'СИЛА СОПЕРНИКА'],
  'Taşları yeni öğrenenler için': [
    'For players learning the pieces',
    'Für alle, die die Figuren lernen',
    'Для тех, кто учит фигуры'
  ],
  'Acemi': ['Novice', 'Neuling', 'Новичок'],
  'Basit taktikleri görür': [
    'Spots simple tactics',
    'Erkennt einfache Taktiken',
    'Видит простые тактики'
  ],
  'Kulüp oyuncusu': ['Club player', 'Vereinsspieler', 'Клубный игрок'],
  'Açılışları bilir, hatayı affetmez': [
    'Knows openings, punishes slips',
    'Kennt Eröffnungen, verzeiht nichts',
    'Знает дебюты, не прощает ошибок'
  ],
  'Usta adayı': [
    'Candidate master',
    'Anwärter auf den Meister',
    'Кандидат в мастера'
  ],
  'Planlı oynar, baskı kurar': [
    'Plays with a plan and presses',
    'Spielt planvoll und setzt unter Druck',
    'Играет по плану и давит'
  ],
  'Usta': ['Master', 'Meister', 'Мастер'],
  'Küçük hataları cezalandırır': [
    'Punishes small mistakes',
    'Bestraft kleine Fehler',
    'Наказывает за мелкие ошибки'
  ],
  'Büyükusta': ['Grandmaster', 'Großmeister', 'Гроссмейстер'],
  'Neredeyse kusursuz': [
    'Close to flawless',
    'Nahezu fehlerfrei',
    'Почти безупречно'
  ],
  'Sınırsız': ['Unlimited', 'Unbegrenzt', 'Без ограничений'],
  'Motorun tam gücü': [
    'The engine at full strength',
    'Die Engine mit voller Stärke',
    'Движок на полной силе'
  ],
  "Tahta": ["Board", "Brett", "Доска"],
  "Taşlar": ["Pieces", "Figuren", "Фигуры"],
  "Giriş yap veya hesap oluştur": [
    "Sign in or create an account",
    "Anmelden oder Konto erstellen",
    "Войти или создать аккаунт"
  ],
  "Abonelik seçenekleri": [
    "Subscription options",
    "Abonnementoptionen",
    "Варианты подписки"
  ],
  "Bugünlük ücretsiz asistanlı maç hakkını kullandın. Abonelikle sınırsız asistanlı maç oynayabilirsin.":
      [
    "You have used today’s free assisted game. Subscribe for unlimited assisted games.",
    "Du hast dein heutiges kostenloses Spiel mit Assistent genutzt. Mit einem Abonnement spielst du unbegrenzt mit Assistent.",
    "Вы использовали сегодняшнюю бесплатную игру с помощником. Оформите подписку для неограниченных игр с помощником."
  ],
  "Bugünlük ücretsiz analiz hakkını kullandın. Abonelikle sınırsız maç analizi yapabilirsin.":
      [
    "You have used today’s free analysis. Subscribe for unlimited game analysis.",
    "Du hast deine heutige kostenlose Analyse genutzt. Mit einem Abonnement kannst du unbegrenzt Partien analysieren.",
    "Вы использовали сегодняшний бесплатный анализ. Оформите подписку для неограниченного анализа партий."
  ],
  "ROK Premium": ["ROK Premium", "ROK Premium", "ROK Premium"],
  "Sınırsız asistanlı maç ve analiz": [
    "Unlimited assisted games and analysis",
    "Unbegrenzte Spiele mit Assistent und Analysen",
    "Неограниченные игры с помощником и анализ"
  ],
  "Misafirler ve ücretsiz üyeler günde bir asistanlı maç ve bir analiz yapabilir.":
      [
    "Guests and free members get one assisted game and one analysis per day.",
    "Gäste und kostenlose Mitglieder erhalten täglich ein Spiel mit Assistent und eine Analyse.",
    "Гостям и бесплатным участникам доступны одна игра с помощником и один анализ в день."
  ],
  "Aboneliğin etkin. Sınırsız kullanımın hazır.": [
    "Your subscription is active. Unlimited access is ready.",
    "Dein Abonnement ist aktiv. Unbegrenzter Zugriff ist verfügbar.",
    "Подписка активна. Неограниченный доступ открыт."
  ],
  "Aylık": ["Monthly", "Monatlich", "Ежемесячно"],
  "Yıllık": ["Yearly", "Jährlich", "Ежегодно"],
  "Abonelikler şu anda satışa açık değil.": [
    "Subscriptions are not available for purchase yet.",
    "Abonnements sind derzeit noch nicht erhältlich.",
    "Подписки пока недоступны для покупки."
  ],
  "Mağazaya bağlanılamadı. Tekrar dene.": [
    "Could not connect to the store. Try again.",
    "Verbindung zum Store fehlgeschlagen. Versuche es erneut.",
    "Не удалось подключиться к магазину. Попробуйте ещё раз."
  ],
  "Satın alma onayı bekleniyor.": [
    "Purchase approval is pending.",
    "Die Kaufgenehmigung steht noch aus.",
    "Ожидается подтверждение покупки."
  ],
  "Satın alma tamamlanamadı. Tekrar dene.": [
    "The purchase could not be completed. Try again.",
    "Der Kauf konnte nicht abgeschlossen werden. Versuche es erneut.",
    "Не удалось завершить покупку. Попробуйте ещё раз."
  ],
  "Etkin abonelik bulunamadı.": [
    "No active subscription was found.",
    "Kein aktives Abonnement gefunden.",
    "Активная подписка не найдена."
  ],
  "Satın alımlar geri yüklenemedi. Tekrar dene.": [
    "Purchases could not be restored. Try again.",
    "Käufe konnten nicht wiederhergestellt werden. Versuche es erneut.",
    "Не удалось восстановить покупки. Попробуйте ещё раз."
  ],
  "Satın alımları geri yükle": [
    "Restore purchases",
    "Käufe wiederherstellen",
    "Восстановить покупки"
  ],
  "Aboneliği yönet": [
    "Manage subscription",
    "Abonnement verwalten",
    "Управление подпиской"
  ],
  "Ödeme Apple hesabından alınır. Abonelik iptal edilmedikçe otomatik yenilenir. Aboneliğini Apple hesap ayarlarından yönetebilir veya iptal edebilirsin.":
      [
    "Payment is charged to your Apple Account. The subscription renews automatically unless cancelled. Manage or cancel it in your Apple account settings.",
    "Die Zahlung erfolgt über deinen Apple Account. Das Abonnement verlängert sich automatisch, sofern es nicht gekündigt wird. Verwalte oder kündige es in deinen Apple-Accounteinstellungen.",
    "Оплата списывается с аккаунта Apple. Подписка продлевается автоматически до отмены. Управлять подпиской или отменить её можно в настройках аккаунта Apple."
  ],
  "Kullanım koşulları": [
    "Terms of use",
    "Nutzungsbedingungen",
    "Условия использования"
  ],
  "Sınırsız kullanım": [
    "Unlimited access",
    "Unbegrenzter Zugriff",
    "Неограниченный доступ"
  ],
  "Günde bir maç ücretsiz asistanla oynanır.": [
    "One assisted game is free each day.",
    "Ein Spiel mit Assistent ist täglich kostenlos.",
    "Одна игра с помощником в день доступна бесплатно."
  ],
  "Günde bir maç ücretsiz analiz edilir.": [
    "One game analysis is free each day.",
    "Eine Spielanalyse ist täglich kostenlos.",
    "Один анализ партии в день доступен бесплатно."
  ],
  'Gizlilik Politikası': [
    'Privacy Policy',
    'Datenschutzerklärung',
    'Политика конфиденциальности'
  ],
  'Verilerinin nasıl işlendiğini incele': [
    'See how your data is handled',
    'Erfahre, wie deine Daten verarbeitet werden',
    'Узнайте, как обрабатываются ваши данные'
  ],
  'Destek': ['Support', 'Support', 'Поддержка'],
  'Yardım ve iletişim seçenekleri': [
    'Help and contact options',
    'Hilfe und Kontaktmöglichkeiten',
    'Помощь и способы связи'
  ],
  'Ses efektleri': ['Sound effects', 'Soundeffekte', 'Звуковые эффекты'],
  'Hamle, oyun başlangıcı ve zafer sesleri': [
    'Move, game start, and victory sounds',
    'Züge, Partiebeginn und Sieg',
    'Звуки хода, начала игры и победы'
  ],
  'Bağlantı açılamadı. Tekrar dene.': [
    'Could not open the link. Try again.',
    'Link konnte nicht geöffnet werden. Erneut versuchen.',
    'Не удалось открыть ссылку. Повторите попытку.'
  ],
  'DEVAM EDEN MAÇ': ['ONGOING GAME', 'LAUFENDE PARTIE', 'ТЕКУЩАЯ ПАРТИЯ'],
  'Tahtaya dön ve güncel konumdan devam et': [
    'Return to the board and continue from the current position',
    'Zum Brett zurückkehren und aus der aktuellen Stellung weiterspielen',
    'Вернуться к доске и продолжить с текущей позиции'
  ],
  'Oyuna bağlanılamadı. Yeniden deneniyor…': [
    'Could not connect to the game. Retrying…',
    'Verbindung zur Partie fehlgeschlagen. Neuer Versuch…',
    'Не удалось подключиться к партии. Повторная попытка…'
  ],
  'Bağlantı kesildi. Oyun yeniden eşitleniyor…': [
    'Connection lost. Resyncing the game…',
    'Verbindung unterbrochen. Partie wird synchronisiert…',
    'Соединение потеряно. Партия синхронизируется…'
  ],
  'Düellodan çıkmak istiyor musun?': [
    'Leave the duel?',
    'Duell verlassen?',
    'Выйти из дуэли?'
  ],
  'Devam eden düellodan çıkarsan rakibin kazanır.': [
    'If you leave an active duel, your opponent wins.',
    'Wenn du ein laufendes Duell verlässt, gewinnt dein Gegner.',
    'Если выйти из активной дуэли, соперник победит.'
  ],
  'Düellodan çık': ['Leave duel', 'Duell verlassen', 'Выйти из дуэли'],
  'Düellodan çıkış doğrulanamadı. Tekrar dene.': [
    'Could not confirm leaving the duel. Try again.',
    'Das Verlassen des Duells konnte nicht bestätigt werden. Erneut versuchen.',
    'Не удалось подтвердить выход из дуэли. Повторите попытку.'
  ],
  'Maçtan ayrıldı': ['Left the match', 'Partie verlassen', 'Вышел из матча'],
  'Uygulamayı arka plana alırsan süre işlemeye devam eder. Geri düğmesiyle ayrılmak hükmen yenilgidir.':
      [
    'The clock keeps running in the background. Leaving with the back button is a forfeit.',
    'Im Hintergrund läuft die Uhr weiter. Verlassen per Zurück-Taste gilt als Aufgabe.',
    'В фоне время продолжает идти. Выход кнопкой «Назад» считается поражением.'
  ],
  'Hesabımı sil': [
    'Delete my account',
    'Mein Konto löschen',
    'Удалить аккаунт'
  ],
  'Hesabını ve ilişkili verilerini kalıcı olarak kaldır': [
    'Permanently remove your account and related data',
    'Konto und zugehörige Daten dauerhaft entfernen',
    'Безвозвратно удалить аккаунт и связанные данные'
  ],
  'Hesabını kalıcı olarak sil?': [
    'Permanently delete your account?',
    'Konto dauerhaft löschen?',
    'Удалить аккаунт навсегда?'
  ],
  'Bu işlem geri alınamaz. Devam etmek istediğinden emin misin?': [
    'This cannot be undone. Are you sure you want to continue?',
    'Dies kann nicht rückgängig gemacht werden. Wirklich fortfahren?',
    'Это действие нельзя отменить. Продолжить?'
  ],
  'Kalıcı olarak sil': [
    'Delete permanently',
    'Dauerhaft löschen',
    'Удалить навсегда'
  ],
  'Bu işlem geri alınamaz.': [
    'This cannot be undone.',
    'Dies kann nicht rückgängig gemacht werden.',
    'Это действие нельзя отменить.'
  ],
  'Hesabın, profilin, ratinglerin, bulmaca ilerlemen, arkadaşlıkların ve davetlerin kalıcı olarak silinir.':
      [
    'Your account, profile, ratings, puzzle progress, friendships and invitations will be permanently deleted.',
    'Dein Konto, Profil, deine Wertungen, Aufgabenfortschritte, Freundschaften und Einladungen werden dauerhaft gelöscht.',
    'Аккаунт, профиль, рейтинги, прогресс задач, друзья и приглашения будут удалены навсегда.'
  ],
  'Sana ait maç ve düello kayıtları rakiplerinin geçmişinden de kaldırılır. Devam eden oyunların sona erer; rakiplerin hesapları ve mevcut ratingleri korunur.':
      [
    'Your match and duel records will also disappear from opponents’ histories. Active games will end; opponents’ accounts and current ratings are preserved.',
    'Deine Partien und Duelle verschwinden auch aus dem Verlauf deiner Gegner. Laufende Spiele enden; gegnerische Konten und Wertungen bleiben erhalten.',
    'Ваши партии и дуэли исчезнут также из истории соперников. Текущие игры завершатся; аккаунты и рейтинги соперников сохранятся.'
  ],
  'Silme işlemi sunucuda tamamlandığında onay gösterilir ve oturumun kapatılır.':
      [
    'Once deletion completes on the server, confirmation is shown and you are signed out.',
    'Nach der Löschung auf dem Server wird eine Bestätigung angezeigt und du wirst abgemeldet.',
    'После удаления на сервере появится подтверждение, и вы выйдете из аккаунта.'
  ],
  'Verilerimin kalıcı olarak silineceğini anlıyorum.': [
    'I understand my data will be permanently deleted.',
    'Ich verstehe, dass meine Daten dauerhaft gelöscht werden.',
    'Я понимаю, что мои данные будут удалены навсегда.'
  ],
  'Siliniyor…': ['Deleting…', 'Wird gelöscht…', 'Удаление…'],
  'Hesabın silindi': ['Account deleted', 'Konto gelöscht', 'Аккаунт удалён'],
  'Hesabın ve ilişkili oyun verilerin kaldırıldı. Oturumun kapatıldı.': [
    'Your account and related game data have been removed. You have been signed out.',
    'Dein Konto und zugehörige Spieldaten wurden entfernt. Du bist abgemeldet.',
    'Аккаунт и связанные игровые данные удалены. Вы вышли из аккаунта.'
  ],
  'Silme işlemi doğrulanamadı. Bağlantını kontrol edip tekrar dene. Sorun sürerse destekle iletişime geç.':
      [
    'Deletion could not be confirmed. Check your connection and retry. Contact support if the problem persists.',
    'Die Löschung konnte nicht bestätigt werden. Verbindung prüfen und erneut versuchen. Bei weiteren Problemen den Support kontaktieren.',
    'Не удалось подтвердить удаление. Проверьте соединение и повторите попытку. Если проблема сохраняется, обратитесь в поддержку.'
  ],
  'Misafir': ['Guest', 'Gast', 'Гость'],
  'Oyuncu': ['Player', 'Spieler', 'Игрок'],
  'ROK Oyuncusu': ['ROK Player', 'ROK-Spieler', 'Игрок ROK'],
  'Yeni oyun': ['New game', 'Neue Partie', 'Новая партия'],
  'PGN kopyala': ['Copy PGN', 'PGN kopieren', 'Копировать PGN'],
  'Hamlelerini stratejistinle planla': [
    'Plan moves with a strategist',
    'Züge mit dem Strategen planen',
    'Ходы вместе со стратегом'
  ],
  'En az 3 karakter yaz.': [
    'Enter at least 3 characters.',
    'Mindestens 3 Zeichen eingeben.',
    'Введите не менее 3 символов.'
  ],
  'Oyuna davet et': [
    'Invite to play',
    'Zum Spiel einladen',
    'Пригласить в игру'
  ],
  'Daveti kabul et': [
    'Accept invitation',
    'Einladung annehmen',
    'Принять приглашение'
  ],
  'Daveti reddet': [
    'Decline invitation',
    'Einladung ablehnen',
    'Отклонить приглашение'
  ],
  '30 saniyelik turlar': [
    '30-second turns',
    '30-Sekunden-Runden',
    'Ходы по 30 секунд'
  ],
  'Eksik hamle geçmişi': [
    'Incomplete move history',
    'Unvollständige Zugliste',
    'Неполная история ходов'
  ],
  'Motor değerlendirmesi alınamadı': [
    'Engine evaluation unavailable',
    'Engine-Bewertung nicht verfügbar',
    'Оценка движка недоступна'
  ],
  'Kısa motor analizi tahminidir. “En iyi” motorun ilk tercihidir; parlak hamle/feda tespiti değildir.':
      [
    'Short engine analysis is an estimate. “Best” is the engine’s top choice, not a brilliant-move or sacrifice detector.',
    'Kurze Engine-Analyse ist eine Schätzung. „Bester“ bezeichnet die erste Wahl der Engine, keine Erkennung brillanter Züge oder Opfer.',
    'Короткий анализ приблизителен. «Лучший» — первый выбор движка, а не оценка блестящих ходов или жертв.'
  ],
  'Davet odası veritabanı kurulumu eksik. Yeni Supabase migration dosyasını çalıştır.':
      [
    'Invitation rooms are not configured on the server.',
    'Einladungsräume sind auf dem Server nicht eingerichtet.',
    'Комнаты приглашений не настроены на сервере.'
  ],
  'Bağlantı kurulamadı. Havuz ve migration kurulumunu kontrol et; yeniden denenecek.':
      [
    'Connection failed. Check server setup; retrying.',
    'Verbindung fehlgeschlagen. Servereinrichtung prüfen; neuer Versuch folgt.',
    'Нет соединения. Проверьте настройки сервера; повторяем попытку.'
  ],
  'Tur başına 30 saniye': [
    '30 seconds per turn',
    '30 Sekunden pro Zug',
    '30 секунд на ход'
  ],
  'Hız puan kazandırır, yanlışlar puanı azaltır.': [
    'Speed earns points; mistakes reduce them.',
    'Tempo bringt Punkte, Fehler kosten Punkte.',
    'Скорость приносит очки, ошибки их уменьшают.'
  ],
  'İşaretli taşla oyna': [
    'Move the marked piece',
    'Ziehe die markierte Figur',
    'Ходите отмеченной фигурой'
  ],
  'Yardımlı çözüm puan kazandırmaz': [
    'Assisted solutions earn no points',
    'Mit Hilfe gibt es keine Punkte',
    'За решение с помощью очки не начисляются'
  ],
  'Zorluk + hız bonusu': [
    'Difficulty + speed bonus',
    'Schwierigkeit + Tempobonus',
    'Бонус за сложность и скорость'
  ],
  'İpucu puan kazandırmaz': [
    'Hints disable points',
    'Mit Tipp gibt es keine Punkte',
    'Подсказка отключает начисление очков'
  ],
  'Yanlış denemeler puanı azaltır.': [
    'Mistakes reduce points.',
    'Fehlversuche kosten Punkte.',
    'Ошибки уменьшают очки.'
  ],
  'TÜM ZAMANLAR': ['ALL TIME', 'GESAMT', 'ЗА ВСЁ ВРЕМЯ'],
  'İLK 100': ['TOP 100', 'TOP 100', 'ТОП-100'],
  'PUAN': ['POINTS', 'PUNKTE', 'ОЧКИ'],
  'Matı bul': ['Find checkmate', 'Finde das Matt', 'Найдите мат'],
  'Puan verilmedi': [
    'No points awarded',
    'Keine Punkte vergeben',
    'Очки не начислены'
  ],
  'Şah!': ['Check!', 'Schach!', 'Шах!'],
  'En az 3 karakter': [
    'At least 3 characters',
    'Mindestens 3 Zeichen',
    'Не менее 3 символов'
  ],
  'Giriş': ['Sign in', 'Anmelden', 'Войти'],
  'Çıkış': ['Sign out', 'Abmelden', 'Выйти'],
  'Sen': ['You', 'Du', 'Вы'],
  'Rakip': ['Opponent', 'Gegner', 'Соперник'],
  'Klasik': ['Classical', 'Klassisch', 'Классика'],
  'Doğrulama bağlantısını e-posta adresine gönderdik.': [
    'Verification link sent to your email.',
    'Bestätigungslink per E-Mail gesendet.',
    'Ссылка подтверждения отправлена на почту.'
  ],
  'Bağlantı kurulamadı. Tekrar deneyin.': [
    'Connection failed. Try again.',
    'Verbindung fehlgeschlagen. Erneut versuchen.',
    'Нет соединения. Повторите попытку.'
  ],
  'E-posta veya şifre hatalı.': [
    'Incorrect email or password.',
    'E-Mail oder Passwort falsch.',
    'Неверная почта или пароль.'
  ],
  'Bu e-posta adresi zaten kayıtlı.': [
    'Email already registered.',
    'E-Mail bereits registriert.',
    'Эта почта уже зарегистрирована.'
  ],
  '3–20 karakter arasında olmalı.': [
    'Use 3–20 characters.',
    '3–20 Zeichen verwenden.',
    'От 3 до 20 символов.'
  ],
  'Yalnızca harf, rakam ve alt çizgi kullanın.': [
    'Use letters, numbers and underscores only.',
    'Nur Buchstaben, Zahlen und Unterstriche.',
    'Только буквы, цифры и подчёркивания.'
  ],
  'Sunucuya ulaşılamadı. Bağlantını kontrol et.': [
    'Server unavailable. Check connection.',
    'Server nicht erreichbar. Verbindung prüfen.',
    'Сервер недоступен. Проверьте соединение.'
  ],
  'Kod geçersiz veya odanın süresi dolmuş.': [
    'Invalid code or expired room.',
    'Code ungültig oder Raum abgelaufen.',
    'Неверный код или комната закрыта.'
  ],
  'Oda oluşturulamadı.': [
    'Could not create room.',
    'Raum konnte nicht erstellt werden.',
    'Не удалось создать комнату.'
  ],
  'Oyun süresi': ['Time control', 'Bedenkzeit', 'Контроль времени'],
  'Arkadaşın katıldığında oyun otomatik açılır.': [
    'The game starts when your friend joins.',
    'Das Spiel startet, sobald dein Freund beitritt.',
    'Игра начнётся, когда друг присоединится.'
  ],
  'Arkadaş listesi yüklenemedi. Yenilemeyi dene.': [
    'Could not load friends. Refresh.',
    'Freunde nicht geladen. Aktualisieren.',
    'Список друзей не загружен. Обновите.'
  ],
  'Oyuncu bulunamadı.': [
    'No player found.',
    'Kein Spieler gefunden.',
    'Игрок не найден.'
  ],
  'Arama yapılamadı. Tekrar dene.': [
    'Search failed. Try again.',
    'Suche fehlgeschlagen. Erneut versuchen.',
    'Ошибка поиска. Повторите.'
  ],
  'Arkadaşlık isteği kabul edildi.': [
    'Friend request accepted.',
    'Freundschaftsanfrage angenommen.',
    'Запрос в друзья принят.'
  ],
  'İstek kaldırıldı.': [
    'Request removed.',
    'Anfrage entfernt.',
    'Запрос удалён.'
  ],
  'İşlem tamamlanamadı. Tekrar dene.': [
    'Action failed. Try again.',
    'Aktion fehlgeschlagen. Erneut versuchen.',
    'Не удалось выполнить действие. Повторите.'
  ],
  'İstek gönder': ['Send request', 'Anfrage senden', 'Отправить запрос'],
  'Satranç': ['Chess', 'Schach', 'Шахматы'],
  'Düello daveti gönderilemedi.': [
    'Duel invite failed.',
    'Duelleinladung fehlgeschlagen.',
    'Не удалось пригласить на дуэль.'
  ],
  'Oyun süresi seç': [
    'Choose time control',
    'Bedenkzeit wählen',
    'Выберите контроль времени'
  ],
  'Davet gönderilemedi. Tekrar dene.': [
    'Invite failed. Try again.',
    'Einladung fehlgeschlagen. Erneut versuchen.',
    'Приглашение не отправлено. Повторите.'
  ],
  'Davet açılamadı. Süresi dolmuş olabilir veya oyunculardan biri maçta.': [
    'Invite unavailable: expired or a player is busy.',
    'Einladung abgelaufen oder Spieler beschäftigt.',
    'Приглашение истекло или игрок занят.'
  ],
  'Maça katıl': ['Join game', 'Partie beitreten', 'Присоединиться'],
  'Davet gönderildi': [
    'Invite sent',
    'Einladung gesendet',
    'Приглашение отправлено'
  ],
  '5 dakika geçerli': [
    'Valid for 5 minutes',
    '5 Minuten gültig',
    'Действует 5 минут'
  ],
  'Henüz arkadaşın veya bekleyen isteğin yok.': [
    'No friends or pending requests yet.',
    'Noch keine Freunde oder offenen Anfragen.',
    'Нет друзей или ожидающих запросов.'
  ],
  '10 bulmaca': ['10 puzzles', '10 Aufgaben', '10 задач'],
  'Sıra tabanlı rekabet': ['head to head', 'Duell Zug um Zug', 'ход за ходом'],
  'Dereceli çevrimiçi eşleşme': [
    'Rated online matchmaking',
    'Gewertete Online-Partie',
    'Рейтинговая игра онлайн'
  ],
  'Eşleştirme servisine bağlanılamadı.': [
    'Matchmaking unavailable.',
    'Spielersuche nicht erreichbar.',
    'Подбор соперников недоступен.'
  ],
  'Bağlantı kurulamadı': [
    'Connection failed',
    'Verbindung fehlgeschlagen',
    'Нет соединения'
  ],
  'Rakip bulundu': ['Opponent found', 'Gegner gefunden', 'Соперник найден'],
  'Çevrimiçi tahta bağlantısı hazırlanıyor.': [
    'Preparing online board.',
    'Online-Brett wird vorbereitet.',
    'Подготовка онлайн-доски.'
  ],
  'Oyuncu sayısı güncelleniyor…': [
    'Updating player count…',
    'Spielerzahl wird aktualisiert…',
    'Обновление числа игроков…'
  ],
  'Oyun bağlantısı kesildi.': [
    'Game connection lost.',
    'Spielverbindung unterbrochen.',
    'Соединение с игрой потеряно.'
  ],
  'Sunucudan geçersiz oyun konumu geldi.': [
    'Invalid server position.',
    'Ungültige Serverstellung.',
    'Сервер прислал неверную позицию.'
  ],
  'Hamle gönderilemedi; konum yenileniyor.': [
    'Move failed; refreshing position.',
    'Zug fehlgeschlagen; Stellung wird aktualisiert.',
    'Ход не отправлен; обновляем позицию.'
  ],
  'Oyundan çıkmak istiyor musun?': [
    'Leave the game?',
    'Partie verlassen?',
    'Выйти из игры?'
  ],
  'Devam eden oyundan çıkmak teslim olmak sayılır.': [
    'Leaving an active game counts as resignation.',
    'Verlassen gilt als Aufgabe.',
    'Выход из текущей игры считается сдачей.'
  ],
  'Teslim işlemi gönderilemedi.': [
    'Could not submit resignation.',
    'Aufgabe konnte nicht gesendet werden.',
    'Не удалось отправить сдачу.'
  ],
  'Oyundan çık': ['Leave game', 'Partie verlassen', 'Выйти из игры'],
  'Çevrimiçi oyun': ['Online game', 'Online-Partie', 'Онлайн-партия'],
  'Maç yüklenemedi. Tekrar dene.': [
    'Could not load game. Retry.',
    'Partie nicht geladen. Erneut versuchen.',
    'Партия не загружена. Повторите.'
  ],
  'Analiz tamamlanamadı. Tekrar deneyebilirsin.': [
    'Analysis failed. You can retry.',
    'Analyse fehlgeschlagen. Erneut versuchen.',
    'Анализ не завершён. Повторите попытку.'
  ],
  'Rekabetçi profil yüklenemedi.': [
    'Competitive profile unavailable.',
    'Wettkampfprofil nicht geladen.',
    'Профиль соревнований недоступен.'
  ],
  'Rövanş gönderilemedi. Tekrar dene.': [
    'Rematch request failed. Retry.',
    'Revanche fehlgeschlagen. Erneut versuchen.',
    'Запрос реванша не отправлен. Повторите.'
  ],
  'Rakibin kazandı': [
    'Opponent won',
    'Gegner hat gewonnen',
    'Соперник победил'
  ],
  'Berabere!': ['Draw!', 'Remis!', 'Ничья!'],
  'Rövanşı kabul et': ['Accept rematch', 'Revanche annehmen', 'Принять реванш'],
  'Rakibin yanıtı bekleniyor': [
    'Waiting for opponent',
    'Warte auf Gegner',
    'Ожидание соперника'
  ],
  'Rövanş': ['Rematch', 'Revanche', 'Реванш'],
  'Yanlış hamle': ['Wrong move', 'Falscher Zug', 'Неверный ход'],
  'Puan katsayısı azaldı.': [
    'Score multiplier reduced.',
    'Punktefaktor reduziert.',
    'Множитель очков уменьшен.'
  ],
  'Hamle doğrulanamadı. Yeniden dene.': [
    'Move could not be verified. Retry.',
    'Zug nicht bestätigt. Erneut versuchen.',
    'Ход не подтверждён. Повторите.'
  ],
  'Çıkış doğrulanamadı. Tekrar dene.': [
    'Exit not confirmed. Retry.',
    'Verlassen nicht bestätigt. Erneut versuchen.',
    'Выход не подтверждён. Повторите.'
  ],
  'Kişi başı 10 bulmaca': [
    '10 puzzles per player',
    '10 Aufgaben pro Spieler',
    '10 задач на игрока'
  ],
  '20 tur': ['20 turns', '20 Züge', '20 ходов'],
  'Rakip ara': ['Find opponent', 'Gegner suchen', 'Найти соперника'],
  'Rakibin bulmacayı çözüyor…': [
    'Opponent is solving…',
    'Gegner löst die Aufgabe…',
    'Соперник решает задачу…'
  ],
  'Çıkarsan süre işlemeye devam eder. Bu ekrandan maça geri dönebilirsin.': [
    'The clock keeps running if you leave. Return here to rejoin.',
    'Die Zeit läuft beim Verlassen weiter. Hier kannst du zurückkehren.',
    'После выхода время идёт. Вернуться можно здесь.'
  ],
  'Sıralama yüklenemedi. Tekrar dene': [
    'Leaderboard unavailable. Retry',
    'Rangliste nicht geladen. Erneut versuchen',
    'Рейтинг недоступен. Повторите'
  ],
  'Tüm zamanlar': ['All time', 'Gesamt', 'За всё время'],
  'İlk 100': ['Top 100', 'Top 100', 'Топ-100'],
  'İlk bulmacanı tamamla, sıralamaya katıl.': [
    'Solve your first puzzle to join.',
    'Löse deine erste Aufgabe und mach mit.',
    'Решите первую задачу для участия.'
  ],
  'Henüz sıralamada oyuncu yok.': [
    'No ranked players yet.',
    'Noch keine Spieler in der Rangliste.',
    'В рейтинге пока нет игроков.'
  ],
  'Bulmacalar yüklenemedi. Bağlantını kontrol edip tekrar dene.': [
    'Puzzles unavailable. Check connection and retry.',
    'Aufgaben nicht geladen. Verbindung prüfen.',
    'Задачи не загружены. Проверьте соединение.'
  ],
  'Konum güncellendi. Buradan devam et.': [
    'Position updated. Continue here.',
    'Stellung aktualisiert. Hier fortsetzen.',
    'Позиция обновлена. Продолжайте отсюда.'
  ],
  'Bu çözüm değil. Tekrar dene; yanlış deneme puanı azaltır.': [
    'Not the solution. Retry; mistakes reduce points.',
    'Nicht die Lösung. Fehler kosten Punkte.',
    'Это не решение. Ошибки уменьшают очки.'
  ],
  'Doğru! Rakip yanıtladı, devamını bul.': [
    'Correct! Find the continuation.',
    'Richtig! Finde die Fortsetzung.',
    'Верно! Найдите продолжение.'
  ],
  'İşlem doğrulanamadı. Tekrar dene.': [
    'Action not verified. Retry.',
    'Aktion nicht bestätigt. Erneut versuchen.',
    'Действие не подтверждено. Повторите.'
  ],
  'Bu seviyede yeni bulmaca havuzu hazırlanıyor. Daha sonra tekrar gel.': [
    'More puzzles are being prepared. Come back later.',
    'Weitere Aufgaben werden vorbereitet. Komm später wieder.',
    'Готовятся новые задачи. Вернитесь позже.'
  ],
  'Başlangıç': ['Beginner', 'Anfänger', 'Начальный'],
  'Orta': ['Intermediate', 'Mittel', 'Средний'],
  'İleri': ['Advanced', 'Fortgeschritten', 'Продвинутый'],
  'Bilgisayar kazandı': [
    'Computer won',
    'Computer hat gewonnen',
    'Компьютер победил'
  ],
  'Beraberlik': ['Draw', 'Remis', 'Ничья'],
  'Yetersiz taş': [
    'Insufficient material',
    'Ungenügendes Material',
    'Недостаточно материала'
  ],
  'Üç konum tekrarı': [
    'Threefold repetition',
    'Dreifache Wiederholung',
    'Троекратное повторение'
  ],
  '50 hamle kuralı': ['50-move rule', '50-Züge-Regel', 'Правило 50 ходов'],
  'Hamle hesaplanamadı. Tekrar deneyin.': [
    'Could not calculate move. Retry.',
    'Zug nicht berechnet. Erneut versuchen.',
    'Не удалось рассчитать ход. Повторите.'
  ],
  'İptal edildi': ['Cancelled', 'Abgebrochen', 'Отменено'],
  'Çok hızlı': ['Very fast', 'Sehr schnell', 'Очень быстро'],
  'Hızlı': ['Fast', 'Schnell', 'Быстро'],
  'Düşünerek': ['Thoughtful', 'Überlegt', 'Вдумчиво'],
  'Geçildi': ['Skipped', 'Übersprungen', 'Пропущено'],
  'Çözüldü': ['Solved', 'Gelöst', 'Решено'],
  'şah çekerek rakibi cevap vermeye zorluyor': [
    'forces a response with check',
    'erzwingt eine Antwort durch Schach',
    'вынуждает ответ на шах'
  ],
  'merkez kontrolünü güçlendiriyor': [
    'improves central control',
    'verbessert die Zentrumskontrolle',
    'усиливает контроль центра'
  ],
  'piyonu güçlü bir taşa dönüştürüyor': [
    'promotes the pawn',
    'wandelt den Bauern um',
    'превращает пешку'
  ],
  'taşlarının etkinliğini artırıp konumunu daha dengeli hale getiriyor': [
    'improves piece activity',
    'verbessert die Figurenaktivität',
    'улучшает активность фигур'
  ],
  'Oyuna başla': ['Play', 'Spielen', 'Играть'],
  'Çevrimiçi oyna': ['Play online', 'Online spielen', 'Играть онлайн'],
  'Arkadaşla oyna': [
    'Play a friend',
    'Mit Freunden spielen',
    'Играть с другом'
  ],
  'Bilgisayara karşı': ['Play computer', 'Gegen Computer', 'Против компьютера'],
  'Çevrimdışı antrenman': [
    'Offline practice',
    'Offline trainieren',
    'Тренировка офлайн'
  ],
  'Oda kur veya davet kodu gir': [
    'Create a room or enter a code',
    'Raum erstellen oder Code eingeben',
    'Создать комнату или ввести код'
  ],
  'Asistan': ['Assistant', 'Assistent', 'Помощник'],
  'Bulmacalar': ['Puzzles', 'Aufgaben', 'Задачи'],
  'Bulmaca Düellosu': ['Puzzle Duel', 'Aufgabenduell', 'Дуэль задач'],
  'Seviyene uygun taktikleri çöz': [
    'Solve tactics at your level',
    'Taktik auf deinem Niveau',
    'Тактика вашего уровня'
  ],
  'Giriş yap': ['Sign in', 'Anmelden', 'Войти'],
  'Kayıt ol': ['Register', 'Registrieren', 'Регистрация'],
  'Hesap oluştur': ['Create account', 'Konto erstellen', 'Создать аккаунт'],
  'E-posta': ['Email', 'E-Mail', 'Эл. почта'],
  'Şifre': ['Password', 'Passwort', 'Пароль'],
  'Kullanıcı adı': ['Username', 'Benutzername', 'Имя пользователя'],
  'Ratingin ve oyunların kaldığı yerden devam etsin.': [
    'Keep your ratings and games in sync.',
    'Setze deine Spiele und Wertungen fort.',
    'Сохраняйте рейтинг и продолжайте игры.'
  ],
  'Ratingini oluştur, çevrimiçi oynamaya başla.': [
    'Build your rating and play online.',
    'Starte deine Wertung und spiele online.',
    'Получите рейтинг и играйте онлайн.'
  ],
  'Hesabın yok mu? Kayıt ol': [
    'No account? Register',
    'Kein Konto? Registrieren',
    'Нет аккаунта? Регистрация'
  ],
  'Zaten hesabın var mı? Giriş yap': [
    'Have an account? Sign in',
    'Schon registriert? Anmelden',
    'Уже есть аккаунт? Войти'
  ],
  'Profilim': ['My profile', 'Mein Profil', 'Мой профиль'],
  'Hesap': ['Account', 'Konto', 'Аккаунт'],
  'Son Maçlar': ['Recent games', 'Letzte Partien', 'Последние партии'],
  'Arkadaşlar': ['Friends', 'Freunde', 'Друзья'],
  'Maç geçmişini ve hamlelerini incele': [
    'Review your games and moves',
    'Partien und Züge ansehen',
    'Просмотр партий и ходов'
  ],
  'Arkadaşlarını, istekleri ve davetleri yönet': [
    'Manage friends, requests and invitations',
    'Freunde, Anfragen und Einladungen verwalten',
    'Друзья, запросы и приглашения'
  ],
  'Dil': ['Language', 'Sprache', 'Язык'],
  'Cihaz dili': ['Device language', 'Gerätesprache', 'Язык устройства'],
  'Reklam gizlilik tercihleri': [
    'Ad privacy choices',
    'Werbedatenschutz',
    'Конфиденциальность рекламы'
  ],
  'İzinlerini yönet': [
    'Manage consent',
    'Einwilligung verwalten',
    'Управление согласием'
  ],
  'Motor güç ayarıdır; online rating ile eşdeğer değildir.': [
    'Engine strength, not an online rating.',
    'Motorstärke, keine Online-Wertung.',
    'Сила движка, а не онлайн-рейтинг.'
  ],
  'Motor güç ayarıdır; en alttaki seviyelerin derecesi yoktur.': [
    'Engine strength. The lowest levels have no rating.',
    'Motorstärke. Die untersten Stufen haben keine Wertung.',
    'Сила движка. У нижних уровней нет рейтинга.'
  ],
  'Motor güç ayarıdır; en alttaki seviyelerin derecesi yoktur. Mevcut oyun sıfırlanır.':
      [
    'Engine strength. The lowest levels have no rating. The current game is reset.',
    'Motorstärke. Die untersten Stufen haben keine Wertung. Die laufende Partie wird zurückgesetzt.',
    'Сила движка. У нижних уровней нет рейтинга. Текущая партия сбрасывается.'
  ],
  'Oynarken hamleni sorabilir, maç bitince partiyi hamle hamle motora inceletebilirsin.':
      [
    'Ask about a move while you play, and have the engine walk the finished game move by move.',
    'Frage während der Partie nach einem Zug und lass die Engine die fertige Partie Zug für Zug durchgehen.',
    'Спросите о ходе по ходу партии, а после разберите её движком ход за ходом.'
  ],
  'Bulmaca': ['Puzzles', 'Aufgaben', 'Задачи'],
  'Lisanslar': ['Licenses', 'Lizenzen', 'Лицензии'],
  'Sıralamayı görmek ve puan kazanmak için giriş yap.': [
    'Sign in to see the rankings and earn a rating.',
    'Melde dich an, um die Rangliste zu sehen und eine Wertung zu bekommen.',
    'Войдите, чтобы видеть рейтинг и получить свой.'
  ],
  'Arkadaş eklemek ve onları maça davet etmek için giriş yap.': [
    'Sign in to add friends and invite them to a game.',
    'Melde dich an, um Freunde hinzuzufügen und zu einer Partie einzuladen.',
    'Войдите, чтобы добавлять друзей и приглашать их на партию.'
  ],
  'Ana sayfa': ['Home', 'Start', 'Главная'],
  'Tüm süreler': ['All time controls', 'Alle Bedenkzeiten', 'Все контроли'],
  'Tek hamlede mat. Görebiliyor musun?': [
    'Mate in one. Can you see it?',
    'Matt in einem Zug. Siehst du es?',
    'Мат в один ход. Видите его?'
  ],
  'Vezirini ver, iki hamlede mat et.': [
    'Give up your queen and mate in two.',
    'Opfere die Dame und setze in zwei Zügen matt.',
    'Отдайте ферзя и поставьте мат в два хода.'
  ],
  'Morphy bu matı operada buldu. Sıra sende.': [
    'Morphy found this at the opera. Your turn.',
    'Morphy fand das in der Oper. Jetzt du.',
    'Морфи нашёл это в опере. Ваша очередь.'
  ],
  'Bu değil. Bir daha bak.': [
    'Not that one. Look again.',
    'Der ist es nicht. Schau noch mal hin.',
    'Не этот ход. Посмотрите ещё раз.'
  ],
  'İpucu: işaretli taşla oyna.': [
    'Hint: move the marked piece.',
    'Tipp: Zieh die markierte Figur.',
    'Подсказка: ходите отмеченной фигурой.'
  ],
  'Giriş yap, seviyene göre bulmacalar gelsin, çözdükçe puanın artsın.': [
    'Sign in for puzzles at your level and a rating that grows as you solve.',
    'Melde dich an: Aufgaben auf deinem Niveau und eine Wertung, die mitwächst.',
    'Войдите: задачи вашего уровня и рейтинг, который растёт с каждым решением.'
  ],
  'Bugünün bulmacası hazır. Giriş yap, her gün çözüp serini büyüt.': [
    'Today\'s puzzle is ready. Sign in, solve one a day and grow your streak.',
    'Die heutige Aufgabe ist da. Melde dich an und baue jeden Tag deine Serie aus.',
    'Задача дня готова. Войдите, решайте каждый день и растите серию.'
  ],
  'Beyaz oynar': ['White to move', 'Weiß am Zug', 'Ход белых'],
  'Şah mat!': ['Checkmate!', 'Schachmatt!', 'Мат!'],
  'Reklam izle, bir hak kazan': [
    'Watch an ad for one more',
    'Werbung ansehen, einmal mehr nutzen',
    'Посмотреть рекламу и получить ещё одну'
  ],
  'Şu an gösterilecek reklam yok. Biraz sonra tekrar dene.': [
    'No ad is available right now. Try again in a little while.',
    'Gerade ist keine Werbung verfügbar. Versuche es später noch einmal.',
    'Сейчас нет доступной рекламы. Попробуйте чуть позже.'
  ],
  'Reklamsız oyna': [
    'Play without ads',
    'Ohne Werbung spielen',
    'Играть без рекламы'
  ],
  'Maç aralarında reklam görmezsin.': [
    'No ads between games.',
    'Keine Werbung zwischen den Partien.',
    'Никакой рекламы между партиями.'
  ],
  'Reklamlar': ['Ads', 'Werbung', 'Реклама'],
  'var': ['yes', 'ja', 'есть'],
  'yok': ['none', 'keine', 'нет'],
  'Abonelik, ROK’un geliştirilmeye devam etmesini sağlar.': [
    'Your subscription keeps ROK in development.',
    'Dein Abo hält die Weiterentwicklung von ROK am Laufen.',
    'Подписка помогает развивать ROK.'
  ],
  // The rungs below the lowest rating. A word stands where a number
  // would be, so no language promises a rating we have not measured.
  'Kolay': ['Easy', 'Leicht', 'Лёгкий'],
  'Devam': ['Continue', 'Weiter', 'Далее'],
  'UYGULAMA': ['APP', 'APP', 'ПРИЛОЖЕНИЕ'],
  'HAKKINDA': ['ABOUT', 'ÜBER', 'О ПРИЛОЖЕНИИ'],
  'Başla': ['Start', 'Los geht’s', 'Начать'],
  'Yeni başlayan': ['Just starting', 'Blutiger Anfänger', 'Новичок'],
  'Öğrenen': ['Learning', 'Lernend', 'Обучающийся'],
  'Heveskâr': ['Keen', 'Eifrig', 'Увлечённый'],
  'Amatör': ['Amateur', 'Amateur', 'Любитель'],
  'Bedava taşı alır, tuzağı görmez': [
    'Takes a free piece, misses a trap',
    'Nimmt eine freie Figur, übersieht die Falle',
    'Возьмёт фигуру даром, ловушку не заметит'
  ],
  'Tek hamlelik tehditleri görür': [
    'Sees threats one move away',
    'Sieht Drohungen in einem Zug',
    'Видит угрозы на один ход'
  ],
  'Basit taktikleri kaçırmaz': [
    'Does not miss simple tactics',
    'Übersieht einfache Taktik nicht',
    'Не упустит простую тактику'
  ],
  'Motorun en düşük derecesi': [
    "The engine's lowest rating",
    'Die niedrigste Wertung der Engine',
    'Самый низкий рейтинг движка'
  ],
  'Vazgeç': ['Cancel', 'Abbrechen', 'Отмена'],
  'İptal': ['Cancel', 'Abbrechen', 'Отмена'],
  'Kapat': ['Close', 'Schließen', 'Закрыть'],
  'Çık': ['Exit', 'Verlassen', 'Выйти'],
  'Günün bulmacası seni bekliyor': [
    "Today's puzzle is waiting",
    'Das heutige Rätsel wartet',
    'Сегодняшняя задача ждёт'
  ],
  'Seriyi bozma — çözmek birkaç dakika sürer.': [
    'Keep your streak — it only takes a few minutes.',
    'Halte deine Serie — es dauert nur ein paar Minuten.',
    'Сохрани серию — это займёт пару минут.'
  ],
  'Seriyi unutma · Akşam hatırlatayım mı?': [
    'Mind your streak · Shall I remind you tonight?',
    'Denk an deine Serie · Soll ich dich abends erinnern?',
    'Не теряй серию · Напомнить вечером?'
  ],
  'Hatırlat': ['Remind me', 'Erinnern', 'Напомнить'],
  'Akşam hatırlat': [
    'Remind me tonight',
    'Abends erinnern',
    'Напомнить вечером'
  ],
  'Bulmaca hatırlatıcısı': [
    'Puzzle reminder',
    'Rätsel-Erinnerung',
    'Напоминание о задаче'
  ],
  'Günün bulmacası çözülmediyse akşam haber ver': [
    'An evening nudge while the day is still open',
    'Ein Hinweis am Abend, solange der Tag offen ist',
    'Вечернее напоминание, пока день не закрыт'
  ],
  'Oyuncu sıralaması': [
    'Player rankings',
    'Spielerrangliste',
    'Рейтинг игроков'
  ],
  'Sıralama': ['Rankings', 'Rangliste', 'Рейтинг'],
  'Her sürede kendi Elo puanın': [
    'Your Elo in every time control',
    'Dein Elo in jeder Bedenkzeit',
    'Твой Эло в каждом контроле'
  ],
  'Beklemede': ['Pending', 'Ausstehend', 'Ожидает'],
  'SEN': ['YOU', 'DU', 'ТЫ'],
  'Arkadaşlık isteği gönderildi.': [
    'Friend request sent.',
    'Freundschaftsanfrage gesendet.',
    'Запрос в друзья отправлен.'
  ],
  'İstek gönderilemedi. Tekrar dene.': [
    'The request could not be sent. Try again.',
    'Die Anfrage konnte nicht gesendet werden. Versuche es erneut.',
    'Запрос не отправлен. Попробуй ещё раз.'
  ],
  'Davet gönderildi.': [
    'Invitation sent.',
    'Einladung gesendet.',
    'Приглашение отправлено.'
  ],
  'Bu sürede dereceli bir maç oyna, sıralamaya katıl.': [
    'Play a rated game at this time control to join the board.',
    'Spiele eine gewertete Partie in dieser Bedenkzeit, um dabei zu sein.',
    'Сыграй рейтинговую партию в этом контроле, чтобы попасть в список.'
  ],
  'Menü': ['Menu', 'Menü', 'Меню'],
  'Profil': ['Profile', 'Profil', 'Профиль'],
  'Menüye dön': ['Back to menu', 'Zum Menü', 'В меню'],
  'Tahtaya dön': ['Back to board', 'Zum Brett', 'К доске'],
  'Tahtayı incele': ['Review board', 'Brett ansehen', 'Просмотреть доску'],
  'Hatalarımı göster': [
    'Show my mistakes',
    'Meine Fehler zeigen',
    'Показать мои ошибки'
  ],
  'Motor analizi': ['Engine analysis', 'Motoranalyse', 'Анализ движком'],
  'Maç inceleme': ['Game review', 'Partieanalyse', 'Анализ партии'],
  'Başlangıç konumu': [
    'Starting position',
    'Ausgangsstellung',
    'Начальная позиция'
  ],
  'Buradan bilgisayarla devam et': [
    'Play computer from here',
    'Ab hier gegen Computer',
    'Продолжить с компьютером'
  ],
  'En iyi': ['Best', 'Bester Zug', 'Лучший'],
  'En İyi': ['Best', 'Bester Zug', 'Лучший'],
  'İyi': ['Good', 'Gut', 'Хороший'],
  'İsabetsizlik': ['Inaccuracy', 'Ungenauigkeit', 'Неточность'],
  'Hata': ['Mistake', 'Fehler', 'Ошибка'],
  'Büyük hata': ['Blunder', 'Grober Fehler', 'Грубая ошибка'],
  'Oyun tamamlandı': ['Game finished', 'Partie beendet', 'Партия завершена'],
  'Kazandın!': ['You won!', 'Gewonnen!', 'Вы победили!'],
  'Kaybettin': ['You lost', 'Verloren', 'Вы проиграли'],
  'Kazandın': ['You won', 'Gewonnen', 'Вы победили'],
  'Berabere': ['Draw', 'Remis', 'Ничья'],
  'Sıra sende': ['Your turn', 'Du bist dran', 'Ваш ход'],
  'Bilgisayar düşünüyor…': [
    'Computer is thinking…',
    'Computer denkt…',
    'Компьютер думает…'
  ],
  'Bilgisayarın sırası': [
    'Computer’s turn',
    'Computer ist dran',
    'Ход компьютера'
  ],
  'Şah mat': ['Checkmate', 'Schachmatt', 'Мат'],
  'Süre doldu': ['Time out', 'Zeit abgelaufen', 'Время истекло'],
  'Teslim oldu': ['Resigned', 'Aufgegeben', 'Сдался'],
  'Teslim ol': ['Resign', 'Aufgeben', 'Сдаться'],
  'Devam et': ['Continue', 'Weiter', 'Продолжить'],
  'Teslim olmak istiyor musun?': [
    'Resign this game?',
    'Partie aufgeben?',
    'Сдаться в этой партии?'
  ],
  'Yeni bir oyun': ['New game', 'Neue Partie', 'Новая партия'],
  'Rakibin seviyesi': ['Opponent strength', 'Gegnerstärke', 'Сила соперника'],
  'Taş rengin': ['Your color', 'Deine Farbe', 'Ваш цвет'],
  'Beyaz · İlk hamle sende': [
    'White · You move first',
    'Weiß · Du beginnst',
    'Белые · Вы ходите первым'
  ],
  'Siyah · Bilgisayar başlar': [
    'Black · Computer starts',
    'Schwarz · Computer beginnt',
    'Чёрные · Компьютер начинает'
  ],
  'Beyaz': ['White', 'Weiß', 'Белые'],
  'Siyah': ['Black', 'Schwarz', 'Чёрные'],
  'Maçı paylaş': ['Share the game', 'Partie teilen', 'Поделиться партией'],
  // A name, the same in every language; it is here only because every
  // fixed string the app shows must be.
  'ROK Chess': ['ROK Chess', 'ROK Chess', 'ROK Chess'],
  'Piyonunu terfi ettir': [
    'Promote your pawn',
    'Bauern umwandeln',
    'Превращение пешки'
  ],
  'Terfi': ['Promotion', 'Umwandlung', 'Превращение'],
  'Vezir': ['Queen', 'Dame', 'Ферзь'],
  'Kale': ['Rook', 'Turm', 'Ладья'],
  'Fil': ['Bishop', 'Läufer', 'Слон'],
  'At': ['Knight', 'Springer', 'Конь'],
  'İnceleme': ['Review', 'Analyse', 'Просмотр'],
  'İNCELEME': ['REVIEW', 'ANALYSE', 'ПРОСМОТР'],
  'Hamle geçmişi': ['Move history', 'Zugverlauf', 'История ходов'],
  'Henüz hamle yapılmadı': [
    'No moves yet',
    'Noch keine Züge',
    'Ходов пока нет'
  ],
  'Geri al': ['Undo', 'Zurücknehmen', 'Отменить ход'],
  'Tahtayı çevir': ['Flip board', 'Brett drehen', 'Перевернуть доску'],
  'PGN panoya kopyalandı': ['PGN copied', 'PGN kopiert', 'PGN скопирован'],
  'Oda kur': ['Create room', 'Raum erstellen', 'Создать комнату'],
  'PSÇPCCP': ['MTWTFSS', 'MDMDFSS', 'ПВСЧПСВ'],
  'gün seri': ['day streak', 'Tage Serie', 'дней подряд'],
  'Seviyene göre taktik': [
    'Tactics at your level',
    'Taktik auf deinem Niveau',
    'Тактика вашего уровня'
  ],
  'Bire bir yarış': ['Head to head', 'Kopf an Kopf', 'Один на один'],
  'Devam eden maç': ['Game in progress', 'Laufende Partie', 'Текущая партия'],
  'Rakip gücü': ['Opponent strength', 'Gegnerstärke', 'Сила соперника'],
  'Nasıl oynayalım?': ['How shall we play?', 'Wie spielen wir?', 'Как играем?'],
  'Diğer modlar': ['More ways to play', 'Weitere Modi', 'Другие режимы'],
  'Seri kur': ['Build a streak', 'Serie aufbauen', 'Начните серию'],
  'Giriş yapmadın': ['Not signed in', 'Nicht angemeldet', 'Вход не выполнен'],
  'Uygulama': ['App', 'App', 'Приложение'],
  'Hakkında': ['About', 'Info', 'О приложении'],
  'Dil, tahta görünümü, ses ve hatırlatıcı': ['Language, board look, sound and reminder', 'Sprache, Brett, Ton und Erinnerung', 'Язык, доска, звук и напоминание'],
  'Seviyen': ['Your level', 'Dein Niveau', 'Ваш уровень'],
  'Puan': ['Points', 'Punkte', 'Очки'],
  'Kodla davet et': [
    'Invite with a code',
    'Per Code einladen',
    'Пригласить по коду'
  ],
  'Kodla katıl': ['Join with code', 'Mit Code beitreten', 'Войти по коду'],
  'Davet kodu oluştur': [
    'Create invite code',
    'Einladungscode erstellen',
    'Создать код приглашения'
  ],
  'Davet kodun': [
    'Your invite code',
    'Dein Einladungscode',
    'Ваш код приглашения'
  ],
  'Kodu kopyala': ['Copy code', 'Code kopieren', 'Копировать код'],
  'Odaya katıl': ['Join room', 'Raum beitreten', 'Войти в комнату'],
  'Süre': ['Time control', 'Bedenkzeit', 'Контроль времени'],
  '6 haneli davet kodu': [
    '6-character invite code',
    '6-stelliger Einladungscode',
    'Код приглашения из 6 символов'
  ],
  'Kullanıcı adı ara': ['Search username', 'Benutzer suchen', 'Найти игрока'],
  'Ara': ['Search', 'Suchen', 'Поиск'],
  'Yenile': ['Refresh', 'Aktualisieren', 'Обновить'],
  'Gelen istekler': [
    'Incoming requests',
    'Eingehende Anfragen',
    'Входящие запросы'
  ],
  'Gönderilen istekler': [
    'Sent requests',
    'Gesendete Anfragen',
    'Отправленные запросы'
  ],
  'Arkadaşlarım': ['My friends', 'Meine Freunde', 'Мои друзья'],
  'Kabul et': ['Accept', 'Annehmen', 'Принять'],
  'Reddet': ['Decline', 'Ablehnen', 'Отклонить'],
  'İsteği geri çek': [
    'Cancel request',
    'Anfrage zurückziehen',
    'Отменить запрос'
  ],
  'Arkadaş ekle': ['Add friend', 'Freund hinzufügen', 'Добавить в друзья'],
  'Davet et': ['Invite', 'Einladen', 'Пригласить'],
  'Oyna': ['Play', 'Spielen', 'Играть'],
  'Süre seç': ['Choose time control', 'Bedenkzeit wählen', 'Выбрать время'],
  'Aramayı iptal et': ['Cancel search', 'Suche abbrechen', 'Отменить поиск'],
  'Rakip aranıyor': [
    'Finding opponent',
    'Gegner wird gesucht',
    'Поиск соперника'
  ],
  'Bulmaca sıralaması': [
    'Puzzle leaderboard',
    'Aufgabenrangliste',
    'Рейтинг задач'
  ],
  'İpucu': ['Hint', 'Hinweis', 'Подсказка'],
  'Çözümü göster': ['Show solution', 'Lösung zeigen', 'Показать решение'],
  'Geç': ['Skip', 'Überspringen', 'Пропустить'],
  'Sonraki bulmaca': ['Next puzzle', 'Nächste Aufgabe', 'Следующая задача'],
  'Tur özeti': ['Round summary', 'Rundenübersicht', 'Итоги раундов'],
  'Bu turu geç (0 puan)': [
    'Skip round (0 points)',
    'Runde überspringen (0 Punkte)',
    'Пропустить (0 очков)'
  ],
  'Oturumu kapat': ['Sign out', 'Abmelden', 'Выйти из аккаунта'],
  'Çıkış yap': ['Sign out', 'Abmelden', 'Выйти'],
  'ROK hesabından çıkmak istiyor musun?': [
    'Sign out of ROK?',
    'Von ROK abmelden?',
    'Выйти из ROK?'
  ],
  'Rating yüklenemedi': [
    'Could not load rating',
    'Wertung nicht geladen',
    'Не удалось загрузить рейтинг'
  ],
  'Maç geçmişi yüklenemedi.': [
    'Could not load games.',
    'Partien nicht geladen.',
    'Не удалось загрузить партии.'
  ],
  'Henüz tamamlanmış maç yok.': [
    'No completed games yet.',
    'Noch keine beendeten Partien.',
    'Нет завершённых партий.'
  ],
  'Çizim modu': ['Drawing mode', 'Zeichenmodus', 'Режим рисования'],
  'Çizimleri temizle': [
    'Clear drawings',
    'Markierungen löschen',
    'Очистить рисунки'
  ],
  'Asistana sor': ['Ask assistant', 'Assistent fragen', 'Спросить помощника'],
  'Geçerli bir e-posta adresi girin.': [
    'Enter a valid email.',
    'Gültige E-Mail eingeben.',
    'Введите верный адрес почты.'
  ],
  'Şifre en az 8 karakter olmalı.': [
    'Password needs 8 characters.',
    'Passwort benötigt 8 Zeichen.',
    'Пароль должен содержать 8 символов.'
  ],
  // Daily puzzle.
  'Günlük bulmaca': ['Daily puzzle', 'Tagesaufgabe', 'Задача дня'],
  'Bugün çözüldü': ['Solved today', 'Heute gelöst', 'Решено сегодня'],
  'Bugün çözülmedi': [
    'Not solved yet today',
    'Heute noch nicht gelöst',
    'Сегодня ещё не решено'
  ],
  'Bugün kaçırıldı': ['Missed today', 'Heute verpasst', 'Сегодня пропущено'],
  'Her gün yeni bulmaca · Seri kur': [
    'A new puzzle every day · Build a streak',
    'Jeden Tag eine neue Aufgabe · Baue eine Serie auf',
    'Новая задача каждый день · Соберите серию'
  ],
  'Günlük bulmaca yüklenemedi. Bağlantını kontrol edip tekrar dene.': [
    'Could not load the daily puzzle. Check your connection and try again.',
    'Die Tagesaufgabe konnte nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.',
    'Не удалось загрузить задачу дня. Проверьте подключение и повторите попытку.'
  ],
  'Bugün için bulmaca hazırlanıyor. Daha sonra tekrar gel.': [
    'Today’s puzzle is being prepared. Check back later.',
    'Die heutige Aufgabe wird vorbereitet. Schau später wieder vorbei.',
    'Задача на сегодня готовится. Загляните позже.'
  ],
  'Bugünün bulmacası çözüldü!': [
    'Today’s puzzle solved!',
    'Tagesaufgabe gelöst!',
    'Задача дня решена!'
  ],
  'Yarın yeni bulmaca seni bekliyor.': [
    'A new puzzle awaits you tomorrow.',
    'Morgen wartet eine neue Aufgabe auf dich.',
    'Завтра вас ждёт новая задача.'
  ],
  'Gün değişti. Yeni bulmaca yükleniyor.': [
    'A new day has started. Loading the new puzzle.',
    'Ein neuer Tag hat begonnen. Die neue Aufgabe wird geladen.',
    'Наступил новый день. Загружаем новую задачу.'
  ],
  'Çözüm gösterilsin mi?': [
    'Show the solution?',
    'Lösung anzeigen?',
    'Показать решение?'
  ],
  'Çözümü görürsen bugünün bulmacası puansız biter ve serin sıfırlanır.': [
    'If you view the solution, today’s puzzle ends without points and your streak resets.',
    'Wenn du die Lösung ansiehst, endet die heutige Aufgabe ohne Punkte und deine Serie wird zurückgesetzt.',
    'Если открыть решение, задача дня завершится без очков, а серия обнулится.'
  ],
  'Göster': ['Show', 'Anzeigen', 'Показать'],
  'Tekrar dene': ['Try again', 'Erneut versuchen', 'Повторить'],
  'Herkese aynı bulmaca · Günde bir puanlı deneme': [
    'Same puzzle for everyone · One scored attempt per day',
    'Dieselbe Aufgabe für alle · Ein gewerteter Versuch pro Tag',
    'Одна задача для всех · Одна попытка на очки в день'
  ],
  'İpucu seriyi korur ama puan kazandırmaz.': [
    'Hints keep your streak but earn no points.',
    'Hinweise erhalten deine Serie, bringen aber keine Punkte.',
    'Подсказка сохраняет серию, но не приносит очков.'
  ],
  'Tahta görünümü': ['Board appearance', 'Brettdesign', 'Вид доски'],
  'Sınırsız asistan, sınırsız analiz': [
    'Unlimited assistant, unlimited analysis',
    'Unbegrenzter Assistent, unbegrenzte Analyse',
    'Безлимитный помощник и анализ'
  ],
  'Günlük sınır olmadan oyna, her maçını motorla incele ve gelişimini hızlandır.':
      [
    'Play without a daily limit, review every game with the engine, and improve faster.',
    'Spiele ohne Tageslimit, analysiere jede Partie mit der Engine und verbessere dich schneller.',
    'Играйте без дневного лимита, разбирайте каждую партию движком и растите быстрее.'
  ],
  'Sınırsız asistanlı maç': [
    'Unlimited assisted games',
    'Unbegrenzte Partien mit Assistent',
    'Безлимитные партии с помощником'
  ],
  'Her oyunda yanında, günde bir maçla sınırlı kalmadan.': [
    'With you in every game, not just one a day.',
    'In jeder Partie dabei, nicht nur einmal am Tag.',
    'С вами в каждой партии, а не раз в день.'
  ],
  'Sınırsız maç analizi': [
    'Unlimited game analysis',
    'Unbegrenzte Partieanalyse',
    'Безлимитный анализ партий'
  ],
  'Oynadığın her partiyi hamle hamle motora inceletebilirsin.': [
    'Have the engine walk through every game you play, move by move.',
    'Lass die Engine jede deiner Partien Zug für Zug durchgehen.',
    'Движок разберёт каждую вашу партию ход за ходом.'
  ],
  'Beklemeden devam': ['No waiting', 'Kein Warten', 'Без ожидания'],
  'Hakkın dolduğunda gece yarısını beklemene gerek kalmaz.': [
    'No waiting for midnight when the day\'s allowance runs out.',
    'Kein Warten auf Mitternacht, wenn das Tageskontingent aufgebraucht ist.',
    'Не нужно ждать полуночи, когда дневной лимит исчерпан.'
  ],
  'Geliştirmeyi destekle': [
    'Support development',
    'Entwicklung unterstützen',
    'Поддержите разработку'
  ],
  'Ücretsiz': ['Free', 'Kostenlos', 'Бесплатно'],
  'Premium': ['Premium', 'Premium', 'Premium'],
  'Asistanlı maç': [
    'Assisted games',
    'Partien mit Assistent',
    'Партии с помощником'
  ],
  'Maç analizi': ['Game analysis', 'Partieanalyse', 'Анализ партии'],
  'Tüm tahta ve taş temaları': [
    'All board and piece themes',
    'Alle Brett- und Figurendesigns',
    'Все темы доски и фигур'
  ],
  'günde 1': ['1 a day', '1 pro Tag', '1 в день'],
  'sınırsız': ['unlimited', 'unbegrenzt', 'без лимита'],
  'açık': ['included', 'enthalten', 'включено'],
  '12 ay, tek ödeme': [
    '12 months, one payment',
    '12 Monate, eine Zahlung',
    '12 месяцев, один платёж'
  ],
  '1 ay, her ay yenilenir': [
    '1 month, renews monthly',
    '1 Monat, monatliche Verlängerung',
    '1 месяц, продление ежемесячно'
  ],
  'Konumu inceliyorum…': [
    'Reading the position…',
    'Ich lese die Stellung…',
    'Изучаю позицию…'
  ],
  'Rakip düşünüyor…': [
    'Your opponent is thinking…',
    'Dein Gegner denkt nach…',
    'Соперник думает…'
  ],
  'Bugünlük asistan hakkın doldu.': [
    'No assistant games left today.',
    'Heute keine Assistenz-Partien mehr.',
    'На сегодня игры с помощником закончились.'
  ],
  'önerilen hamle': ['suggested move', 'Zugvorschlag', 'рекомендуемый ход'],
  'Devamı:': ['Then:', 'Danach:', 'Далее:'],
  'Bugünlük asistan hakkın doldu': [
    'No assistant games left today',
    'Heute keine Assistenz-Partien mehr',
    'На сегодня игры с помощником закончились'
  ],
  'Bugünlük analiz hakkın doldu': [
    'No analyses left today',
    'Heute keine Analysen mehr',
    'На сегодня анализы закончились'
  ],
  'Ücretsiz hesapta günde bir maç asistanla oynanır.': [
    'A free account plays one game a day with the assistant.',
    'Mit einem kostenlosen Konto spielst du eine Partie pro Tag mit dem Assistenten.',
    'На бесплатном аккаунте доступна одна игра с помощником в день.'
  ],
  'Ücretsiz hesapta günde bir maç analiz edilir.': [
    'A free account analyses one game a day.',
    'Mit einem kostenlosen Konto wird eine Partie pro Tag analysiert.',
    'На бесплатном аккаунте анализируется одна партия в день.'
  ],
  'Hakkın gece yarısı yenilenir.': [
    'Your allowance renews at midnight.',
    'Dein Kontingent wird um Mitternacht erneuert.',
    'Лимит обновится в полночь.'
  ],
  'Hakkın birazdan yenilenir.': [
    'Your allowance renews shortly.',
    'Dein Kontingent wird in Kürze erneuert.',
    'Лимит скоро обновится.'
  ],
  'Tahta ve taş stilini seç': [
    'Pick your board and piece style',
    'Brett- und Figurenstil wählen',
    'Выберите стиль доски и фигур'
  ],
  'TAHTA': ['BOARD', 'BRETT', 'ДОСКА'],
  'TAŞLAR': ['PIECES', 'FIGUREN', 'ФИГУРЫ'],
  'Ahşap': ['Wood', 'Holz', 'Дерево'],
  'Mermer': ['Marble', 'Marmor', 'Мрамор'],
  'Arduvaz': ['Slate', 'Schiefer', 'Сланец'],
  'Obsidyen': ['Obsidian', 'Obsidian', 'Обсидиан'],
  'Ayarlar': ['Settings', 'Einstellungen', 'Настройки'],
  'Atla': ['Skip', 'Überspringen', 'Пропустить'],
  'Hoş geldin': ['Welcome', 'Willkommen', 'Добро пожаловать'],
  'Satranç oyna, çalış ve gelişimini takip et.': [
    'Play chess, study it, and watch yourself improve.',
    'Schach spielen, üben und besser werden.',
    'Играйте в шахматы, занимайтесь и растите.'
  ],
  'Yanında bir asistan': [
    'An assistant at your side',
    'Ein Assistent an deiner Seite',
    'Помощник рядом с вами'
  ],
  'Her gün yeni bulmaca': [
    'A new puzzle every day',
    'Jeden Tag ein neues Rätsel',
    'Новая задача каждый день'
  ],
  'Günlük bulmacayı çöz, serini büyüt. Arkadaşınla bulmaca düellosu da yapabilirsin.':
      [
    'Solve the daily puzzle and build your streak. You can duel a friend at puzzles too.',
    'Löse das Tagesrätsel und baue deine Serie aus. Du kannst dich auch mit Freunden im Rätselduell messen.',
    'Решайте задачу дня и наращивайте серию. А ещё можно устроить дуэль с другом.'
  ],
  'Hazır olduğunda çevrimiçi': [
    'Online when you are ready',
    'Online, wenn du so weit bist',
    'Онлайн, когда захотите'
  ],
  'Bilgisayara karşı oynamak ve bulmacalar için hesap gerekmez. Hesap, çevrimiçi maç ve arkadaşlar için.':
      [
    'Playing the engine and solving puzzles need no account. One is for online games and friends.',
    'Für Partien gegen die Engine und für Rätsel brauchst du kein Konto. Eines ist für Online-Partien und Freunde.',
    'Для игры с движком и задач аккаунт не нужен. Он нужен для онлайн-партий и друзей.'
  ],
  'AYARLAR': ['SETTINGS', 'EINSTELLUNGEN', 'НАСТРОЙКИ'],
  'Bütün tahtalar ve taşlar': [
    'Every board and every set',
    'Alle Bretter und alle Figuren',
    'Все доски и все фигуры'
  ],
  'Obsidyen, lav, art deco ve dövme metal tahtalar ile eşlik eden taş takımları.':
      [
    'Obsidian, lava, art deco and brushed metal boards, with the sets that match them.',
    'Obsidian, Lava, Art déco und gebürstetes Metall — mit den passenden Figuren.',
    'Обсидиан, лава, ар-деко и шлифованный металл — с подходящими фигурами.'
  ],
  'Tahta ve taş temaları': [
    'Board and piece themes',
    'Brett- und Figurenthemen',
    'Темы досок и фигур'
  ],
  'Deniyorsun. Kullanmak için Premium gerek.': [
    'Just a look. Premium puts it on the board.',
    'Nur zur Ansicht. Mit Premium wird daraus dein Brett.',
    'Только просмотр. Premium ставит это на доску.'
  ],
  'Lav': ['Lava', 'Lava', 'Лава'],
  'Kağıt': ['Paper', 'Papier', 'Бумага'],
  'Dövme Metal': ['Brushed Metal', 'Gebürstetes Metall', 'Шлифованный металл'],
  'Buz': ['Ice', 'Eis', 'Лёд'],
  'Cam': ['Glass', 'Glas', 'Стекло'],
  'Fildişi ve Abanoz': [
    'Ivory & Ebony',
    'Elfenbein & Ebenholz',
    'Слоновая кость и чёрное дерево'
  ],
  'Mermer ve Bazalt': [
    'Marble & Basalt',
    'Marmor & Basalt',
    'Мрамор и базальт'
  ],
  'Porselen ve Obsidyen': [
    'Porcelain & Obsidian',
    'Porzellan & Obsidian',
    'Фарфор и обсидиан'
  ],
  'Gümüş ve Bronz': ['Silver & Bronze', 'Silber & Bronze', 'Серебро и бронза'],
  'Sade Mat': ['Minimal Matte', 'Schlicht Matt', 'Минимал матовый'],
  'Buz ve Lav': ['Ice & Lava', 'Eis & Lava', 'Лёд и лава'],
  'Yeni taş setleri sonraki güncellemelerde gelir.': [
    'More piece sets arrive in future updates.',
    'Weitere Figurensätze kommen in künftigen Updates.',
    'Новые наборы фигур появятся в следующих обновлениях.'
  ],
  'CANLI': ['LIVE', 'LIVE', 'В ЭФИРЕ'],
  'Rakibin tahtası': [
    "Opponent's board",
    'Brett des Gegners',
    'Доска соперника'
  ],
  'Rakibin çözüyor': ['Opponent is solving', 'Gegner löst', 'Соперник решает'],
  'Senin turun': ['Your round', 'Deine Runde', 'Твой раунд'],
  'Rakibin turu': ['Opponent\'s round', 'Runde des Gegners', 'Раунд соперника'],
  'Oyun bitti': ['Game over', 'Spiel vorbei', 'Игра окончена'],
  'Teslim oldun': ['You resigned', 'Du hast aufgegeben', 'Вы сдались'],
  'Devam ediyor': ['In progress', 'Läuft', 'Идёт'],
  'Teslim': ['Resignation', 'Aufgabe', 'Сдача'],
  'Yetersiz materyal': [
    'Insufficient material',
    'Ungenügendes Material',
    'Недостаточно материала'
  ],
  'Uzun oyun': ['Classical', 'Klassisch', 'Классика'],
  'Motor başlatılamadı': [
    'The engine could not start',
    'Die Engine konnte nicht starten',
    'Не удалось запустить движок'
  ],
  'Motor kapandı': [
    'The engine stopped',
    'Die Engine wurde beendet',
    'Движок остановлен'
  ],
  'Motor yanıt vermedi': [
    'The engine did not respond',
    'Die Engine hat nicht geantwortet',
    'Движок не ответил'
  ],
  'NASIL OYNAYALIM?': ['HOW SHALL WE PLAY?', 'WIE SPIELEN WIR?', 'КАК ИГРАЕМ?'],
  'Bilgisayara karşı oyna': [
    'Play the computer',
    'Gegen den Computer spielen',
    'Играть с компьютером'
  ],
  'Dereceli eşleşme': ['Rated match', 'Gewertete Partie', 'Рейтинговый матч'],
  'SÜRE SEÇ': ['PICK A TIME', 'ZEIT WÄHLEN', 'ВЫБЕРИТЕ ВРЕМЯ'],
  'Geri': ['Back', 'Zurück', 'Назад'],
  'Seviye': ['Level', 'Stufe', 'Уровень'],
  'Pat': ['Stalemate', 'Patt', 'Пат'],
  'KAPAT': ['CLOSE', 'SCHLIESSEN', 'ЗАКРЫТЬ'],
  'GELEN İSTEKLER': [
    'INCOMING REQUESTS',
    'EINGEHENDE ANFRAGEN',
    'ВХОДЯЩИЕ ЗАПРОСЫ'
  ],
  'ARKADAŞLARIM': ['MY FRIENDS', 'MEINE FREUNDE', 'МОИ ДРУЗЬЯ'],
  'GÖNDERİLEN İSTEKLER': [
    'SENT REQUESTS',
    'GESENDETE ANFRAGEN',
    'ОТПРАВЛЕННЫЕ ЗАПРОСЫ'
  ],
  'RÖVANŞ': ['REMATCH', 'REVANCHE', 'РЕВАНШ'],
  'RÖVANŞI KABUL ET': ['ACCEPT REMATCH', 'REVANCHE ANNEHMEN', 'ПРИНЯТЬ РЕВАНШ'],
  'RAKİBİN YANITI BEKLENİYOR': [
    'WAITING FOR YOUR OPPONENT',
    'WARTEN AUF DEN GEGNER',
    'ОЖИДАНИЕ СОПЕРНИКА'
  ],
  'BAĞLANTI KURULAMADI': [
    'CONNECTION FAILED',
    'VERBINDUNG FEHLGESCHLAGEN',
    'НЕ УДАЛОСЬ ПОДКЛЮЧИТЬСЯ'
  ],
  'RAKİP ARANIYOR': ['SEARCHING', 'SUCHE LÄUFT', 'ПОИСК СОПЕРНИКА'],
  'RAKİP BULUNDU': ['OPPONENT FOUND', 'GEGNER GEFUNDEN', 'СОПЕРНИК НАЙДЕН'],
  'RAKİP ARA': ['FIND AN OPPONENT', 'GEGNER SUCHEN', 'НАЙТИ СОПЕРНИКА'],
  'ARAMAYI İPTAL ET': ['CANCEL SEARCH', 'SUCHE ABBRECHEN', 'ОТМЕНИТЬ ПОИСК'],
  'BULMACA DÜELLOSU': ['PUZZLE DUEL', 'AUFGABEN-DUELL', 'ДУЭЛЬ ЗАДАЧ'],
  'ODA KUR': ['CREATE A ROOM', 'RAUM ERSTELLEN', 'СОЗДАТЬ КОМНАТУ'],
  'KODLA KATIL': ['JOIN WITH A CODE', 'MIT CODE BEITRETEN', 'ВОЙТИ ПО КОДУ'],
  'HESAP OLUŞTUR': ['CREATE ACCOUNT', 'KONTO ERSTELLEN', 'СОЗДАТЬ АККАУНТ'],
  'GİRİŞ YAP': ['SIGN IN', 'ANMELDEN', 'ВОЙТИ'],
  'KAYIT OL': ['SIGN UP', 'REGISTRIEREN', 'РЕГИСТРАЦИЯ'],
  'piyon': ['pawn', 'Bauer', 'пешка'],
  'at': ['knight', 'Springer', 'конь'],
  'fil': ['bishop', 'Läufer', 'слон'],
  'kale': ['rook', 'Turm', 'ладья'],
  'vezir': ['queen', 'Dame', 'ферзь'],
  'şah': ['king', 'König', 'король'],
  'Aylık Premium': ['Monthly Premium', 'Monatlich Premium', 'Premium на месяц'],
  'Yıllık Premium': ['Yearly Premium', 'Jährlich Premium', 'Premium на год'],
  'Verilerimin Türkiye dışındaki sunucularda işlenmesini kabul ediyorum.': [
    'I agree to my data being processed on servers outside Türkiye.',
    'Ich stimme zu, dass meine Daten auf Servern außerhalb der Türkei verarbeitet werden.',
    'Я согласен на обработку моих данных на серверах за пределами Турции.'
  ],
  'Devam etmek için bu onayı vermen gerekiyor.': [
    'You need to agree to this before you can continue.',
    'Ohne diese Zustimmung geht es nicht weiter.',
    'Без этого согласия продолжить нельзя.'
  ],
};
const templates = <String, List<String>>{
  r'^Seri: 1 gün$': ['Streak: 1 day', 'Serie: 1 Tag', 'Серия: 1 день'],
  r'^En uzun seri: 1 gün$': [
    'Best streak: 1 day',
    'Längste Serie: 1 Tag',
    'Лучшая серия: 1 день'
  ],
  r'^Seri: (\d+) gün$': [
    'Streak: {1} days',
    'Serie: {1} Tage',
    'Серия: {1} дн.'
  ],
  r'^En uzun seri: (\d+) gün$': [
    'Best streak: {1} days',
    'Längste Serie: {1} Tage',
    'Лучшая серия: {1} дн.'
  ],
  r'^Kişi başı (\d+) bulmaca$': [
    '{1} puzzles per player',
    '{1} Aufgaben pro Spieler',
    '{1} задач на игрока'
  ],
  r'^(\d+) tur$': ['{1} turns', '{1} Runden', '{1} ходов'],
  r'^Bu sürede (\d+) diğer oyuncu$': [
    '{1} other players in this time control',
    '{1} weitere Spieler mit dieser Bedenkzeit',
    'Других игроков с этим контролем: {1}'
  ],
  r'^Toplam (\d+) diğer oyuncu eşleşme arıyor$': [
    '{1} other players searching in total',
    'Insgesamt suchen {1} weitere Spieler',
    'Всего других игроков в поиске: {1}'
  ],
  r'^Seviyen: (.+)$': [
    'Your level: {1}',
    'Deine Stufe: {1}',
    'Ваш уровень: {1}'
  ],
  r'^Puan: (.+)$': ['Points: {1}', 'Punkte: {1}', 'Очки: {1}'],
  r'^Seviye (.+)$': ['Level {1}', 'Stufe {1}', 'Уровень {1}'],
  r'^(.+) bulmaca$': ['{1} puzzles', '{1} Aufgaben', 'Задач: {1}'],
  r'^(.+) puan$': ['{1} points', '{1} Punkte', '{1} очков'],
  r'^(.+) sn$': ['{1} sec', '{1} Sek.', '{1} сек.'],
  r'^(.+) hata$': ['{1} mistakes', '{1} Fehler', 'Ошибок: {1}'],
  r'^Tur (.+)$': ['Round {1}', 'Runde {1}', 'Раунд {1}'],
  r'^Şimdi (.+) oyna\.$': [
    'Play {1} now.',
    'Spiele jetzt {1}.',
    'Сейчас играйте {1}.'
  ],
  r'^Hakkın (\d+) saat sonra yenilenir\.$': [
    'Your allowance renews in {1} hours.',
    'Dein Kontingent wird in {1} Stunden erneuert.',
    'Лимит обновится через {1} ч.'
  ],
  r'^Hata: (.+)$': ['Mistakes: {1}', 'Fehler: {1}', 'Ошибки: {1}'],
  r'^Rating değişimi: (.+)$': [
    'Rating change: {1}',
    'Wertungsänderung: {1}',
    'Изменение рейтинга: {1}'
  ],
  r'^Yeni rating: (.+)$': [
    'New rating: {1}',
    'Neue Wertung: {1}',
    'Новый рейтинг: {1}'
  ],
  r'^Rakip rating: (.+)$': [
    'Opponent rating: {1}',
    'Gegnerwertung: {1}',
    'Рейтинг соперника: {1}'
  ],
  r'^Sen (\d+ — \d+ .+)$': ['You {1}', 'Du {1}', 'Вы {1}'],
  r'^(.+) oynar$': ['{1} to move', '{1} am Zug', 'Ход: {1}'],
  r'^Çözüldü! \+(.+) puan$': [
    'Solved! +{1} points',
    'Gelöst! +{1} Punkte',
    'Решено! +{1} очков'
  ],
  r'^Çözüm: (.+)$': ['Solution: {1}', 'Lösung: {1}', 'Решение: {1}'],
  r'^Ana varyant: (.+)$': [
    'Main line: {1}',
    'Hauptvariante: {1}',
    'Основной вариант: {1}'
  ],
  r'^(.+) karesindeki taşı (.+) karesine götürmeni öneriyorum\.$': [
    'I suggest moving the piece from {1} to {2}.',
    'Ich empfehle den Zug von {1} nach {2}.',
    'Рекомендую передвинуть фигуру с {1} на {2}.'
  ],
  r'^(.+) hamlesi (.+)\. Bu hamleden sonra rakibin tehdidini kontrol edip taşlarını güvenli karelerde tut\.$':
      [
    '{1}: {2}. Then check your opponent’s threats and keep your pieces safe.',
    '{1}: {2}. Achte danach auf gegnerische Drohungen und sichere deine Figuren.',
    '{1}: {2}. Затем проверьте угрозы соперника и защитите свои фигуры.'
  ],
  r'^rakibin (.+) taşını kazanıyor$': [
    'wins the opponent’s {1}',
    'gewinnt die gegnerische Figur ({1})',
    'выигрывает фигуру соперника ({1})'
  ],
  r'^Ön hamle: (.+)$': [
    'Premove: {1}',
    'Vorauszug: {1}',
    'Предварительный ход: {1}'
  ],
  r'^Analiz (\d+/\d+)$': ['Analysis {1}', 'Analyse {1}', 'Анализ {1}'],
  r'^Senin hamlelerin \(Beyaz\):$': [
    'Your moves (White):',
    'Deine Züge (Weiß):',
    'Ваши ходы (белые):'
  ],
  r'^Senin hamlelerin \(Siyah\):$': [
    'Your moves (Black):',
    'Deine Züge (Schwarz):',
    'Ваши ходы (чёрные):'
  ],
  r'^Rakip: (.+)$': ['Opponent: {1}', 'Gegner: {1}', 'Соперник: {1}'],
  r'^Rekabetçi rating: (.+)$': [
    'Competitive rating: {1}',
    'Duellwertung: {1}',
    'Рейтинг дуэлей: {1}'
  ],
  r'^Bulmaca zorluğu: (.+)$': [
    'Puzzle difficulty: {1}',
    'Aufgabenschwierigkeit: {1}',
    'Сложность задачи: {1}'
  ],
  'Anladım': ['Got it', 'Verstanden', 'Понятно'],
  'Kalem simgesiyle tahtaya ok ve işaret çizebilirsin. Sıra rakipteyken hamleni seçersen ön hamle olarak sıraya girer.':
      [
    'Use the pencil to draw arrows and marks on the board. Pick your move while it is your opponent\'s turn and it is queued as a premove.',
    'Mit dem Stift kannst du Pfeile und Markierungen auf das Brett zeichnen. Wählst du deinen Zug, während der Gegner am Zug ist, wird er als Vorauszug vorgemerkt.',
    'Карандашом можно рисовать на доске стрелки и пометки. Если выбрать ход, пока ходит соперник, он встанет в очередь как предварительный ход.'
  ],
  'Sağ üstteki asistana dokun: önerdiği hamleyi tahtada okla gösterir ve nedenini açıklar.':
      [
    'Tap the assistant at the top right: it shows its suggested move with an arrow on the board and explains why.',
    'Tippe oben rechts auf den Assistenten: Er zeigt seinen Zugvorschlag als Pfeil auf dem Brett und erklärt ihn.',
    'Нажмите на помощника справа вверху: он покажет предлагаемый ход стрелкой на доске и объяснит его.'
  ],
};
