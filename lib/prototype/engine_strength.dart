/// The opponents a player can choose, from someone learning the pieces up to
/// the engine at full strength.
///
/// No rung asks the engine to play badly by itself. It ranks the best few
/// moves at full strength, and the app decides which of them to play. That way
/// a weak move is still a real move and never random noise.
///
/// The rungs from 1320 to 2800 take the best move after misjudging each one by
/// a random error, [noise]. Their numbers were set on 28.12.2026 by playing
/// them against Stockfish at the same `UCI_Elo`, which is what these rungs were
/// until 1.4, so nobody's usual opponent moved far. The samples were small: the
/// numbers are good to roughly 100 to 150 points. 1320 was left about 150
/// points easier on purpose, because new players kept losing at it.
///
/// Four rungs sit below that. On 14.12.2026 somebody dropped 1800 to 1500 to
/// 1320, lost seven games in a row and left without signing up. These take a
/// move from further down the ranking: the second or fifth best. They have no
/// rating attached and are not shown with one: we have not measured them
/// against human play, and a number we cannot stand behind is worse than none.
class EngineStrength {
  const EngineStrength(this.id, this.name, this.description,
      {this.choices,
      this.bestRank,
      this.worstRank,
      this.noise,
      this.depth,
      this.moveTime = 650});

  /// What the rest of the app stores, passes around and logs. For a rung the
  /// engine rates, it is that rating; for the ones below, it is a small number
  /// that only identifies the rung.
  final int id;

  final String name, description;

  /// How many of the best moves to ask the engine to rank. Null means the
  /// engine simply plays its best move.
  final int? choices;

  /// Which of those ranked moves to play, 1 being the best. The move is drawn
  /// uniformly from this range, so the same position does not always get the
  /// same answer and a beginner is not learning one script. Both ends are
  /// clamped to the number of moves the position actually has.
  final int? worstRank, bestRank;

  /// How far off, in centipawns, each ranked move is misjudged before the best
  /// is taken. Used instead of a rank range on the rated rungs.
  final double? noise;

  /// Plies. Null lets the search run for [moveTime] alone. The ranking itself
  /// is worth doing properly, so these are deep enough to be meaningful: a
  /// badly ranked list would make the choice random rather than merely weak.
  final int? depth;

  final int moveTime;

  /// True when [id] is a rating, and so a number worth showing.
  bool get isRated => id >= 1320;
}

/// Weakest first.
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
  EngineStrength(1320, 'Başlangıç', 'Motorun en düşük derecesi',
      choices: 8, noise: 150, depth: 4),
  EngineStrength(1500, 'Acemi', 'Basit taktikleri görür',
      choices: 5, noise: 105, depth: 5),
  EngineStrength(1800, 'Kulüp oyuncusu', 'Açılışları bilir, hatayı affetmez',
      choices: 5, noise: 88, depth: 6),
  EngineStrength(2100, 'Usta adayı', 'Planlı oynar, baskı kurar',
      choices: 5, noise: 65, depth: 7),
  EngineStrength(2400, 'Usta', 'Küçük hataları cezalandırır',
      choices: 4, noise: 62, depth: 8),
  EngineStrength(2800, 'Büyükusta', 'Neredeyse kusursuz',
      choices: 3, noise: 10, depth: 13),
  EngineStrength(3190, 'Sınırsız', 'Motorun tam gücü'),
];

/// The rung an id names. An id from a build that offered different rungs falls
/// back to the engine's own floor rather than throwing: a saved preference must
/// never be able to stop a game from starting.
EngineStrength strengthFor(int id) =>
    engineStrengths.firstWhere((s) => s.id == id,
        orElse: () => engineStrengths.firstWhere((s) => s.id == 1320));

/// What the picker puts on the badge. A rated rung shows its rating; the rungs
/// below show a word, because they have no rating to show.
String strengthBadge(EngineStrength strength) =>
    strength.isRated ? '${strength.id}' : 'Kolay';
