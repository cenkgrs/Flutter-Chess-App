/// The opponents a player can choose, from someone learning the pieces up to
/// the engine at full strength.
///
/// Stockfish's own `UCI_Elo` stops at 1320 and does not go below it. That
/// number is not a beginner: the engine still plays sound chess and merely
/// blunders now and then, which is enough to beat a new player every time. On
/// 14.12.2026 somebody dropped 1800 to 1500 to 1320, lost seven games in a row
/// at the bottom rung — one of them 112 moves long — and left without signing
/// up. The rung said "for people just learning the pieces" and could not keep
/// that promise.
///
/// So the rungs below 1320 do not use `UCI_Elo` at all, and they do not use
/// `Skill Level` either. The first attempt did: `Skill Level 0` with a
/// one-ply search. It was still too strong, and the reason is that a one-ply
/// search in Stockfish is not blind — it resolves captures to the end before
/// scoring, so the engine never leaves a piece hanging. Played on a phone it
/// "made sense" and won, which is exactly the complaint it was meant to fix.
///
/// What these rungs do instead is ask the engine to rank the best few moves
/// and then deliberately take one from further down the list. The engine is at
/// full strength while it ranks, so the move it ends up playing is a real
/// move, just not a good one: the second or fifth best rather than nonsense.
/// A beginner gets a game they can win without facing random noise.
///
/// These have no rating attached and are not shown with one: we have not
/// measured them against human play, and a number we cannot stand behind is
/// worse than no number.
class EngineStrength {
  const EngineStrength(this.id, this.name, this.description,
      {this.choices,
      this.bestRank,
      this.worstRank,
      this.depth,
      this.moveTime = 650});

  /// What the rest of the app stores, passes around and logs. For a rung the
  /// engine rates, it is that rating; for the ones below, it is a small number
  /// that only identifies the rung.
  final int id;

  final String name, description;

  /// How many of the best moves to ask the engine to rank. Null means the rung
  /// is set by `UCI_Elo` and the engine simply plays its best move.
  final int? choices;

  /// Which of those ranked moves to play, 1 being the best. The move is drawn
  /// uniformly from this range, so the same position does not always get the
  /// same answer and a beginner is not learning one script. Both ends are
  /// clamped to the number of moves the position actually has.
  final int? worstRank, bestRank;

  /// Plies. Null lets the search run for [moveTime] alone. The ranking itself
  /// is worth doing properly, so these are deep enough to be meaningful: a
  /// badly ranked list would make the choice random rather than merely weak.
  final int? depth;

  final int moveTime;

  /// True when [id] is a rating the engine itself was asked for, and so a
  /// number worth showing. False for the rungs below Stockfish's floor.
  bool get isRated => choices == null;
}

/// Weakest first. The four below 1320 are new; the seven above are unchanged,
/// so nobody's usual opponent moved.
const engineStrengths = <EngineStrength>[
  // Always the worst of the eight moves it looked at. That is a losing move
  // most of the time and never a random one.
  EngineStrength(10, 'Yeni başlayan', 'Taşları yeni öğrenenler için',
      choices: 8, bestRank: 8, worstRank: 8, depth: 8, moveTime: 400),
  EngineStrength(20, 'Öğrenen', 'Bedava taşı alır, tuzağı görmez',
      choices: 8, bestRank: 5, worstRank: 8, depth: 8, moveTime: 450),
  EngineStrength(30, 'Heveskâr', 'Tek hamlelik tehditleri görür',
      choices: 6, bestRank: 3, worstRank: 6, depth: 9, moveTime: 500),
  EngineStrength(40, 'Amatör', 'Basit taktikleri kaçırmaz',
      choices: 4, bestRank: 2, worstRank: 4, depth: 10, moveTime: 550),
  EngineStrength(1320, 'Başlangıç', 'Motorun en düşük derecesi'),
  EngineStrength(1500, 'Acemi', 'Basit taktikleri görür'),
  EngineStrength(1800, 'Kulüp oyuncusu', 'Açılışları bilir, hatayı affetmez'),
  EngineStrength(2100, 'Usta adayı', 'Planlı oynar, baskı kurar'),
  EngineStrength(2400, 'Usta', 'Küçük hataları cezalandırır'),
  EngineStrength(2800, 'Büyükusta', 'Neredeyse kusursuz'),
  EngineStrength(3190, 'Sınırsız', 'Motorun tam gücü'),
];

/// The rung an id names. An id from a build that offered different rungs falls
/// back to the engine's own floor rather than throwing: a saved preference must
/// never be able to stop a game from starting.
EngineStrength strengthFor(int id) => engineStrengths.firstWhere(
    (s) => s.id == id,
    orElse: () => engineStrengths.firstWhere((s) => s.id == 1320));

/// What the picker puts on the badge. A rated rung shows its rating; the rungs
/// below show a word, because they have no rating to show.
String strengthBadge(EngineStrength strength) =>
    strength.isRated ? '${strength.id}' : 'Kolay';
