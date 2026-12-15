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
/// So the rungs below 1320 do not use `UCI_Elo` at all. They use `Skill Level`,
/// which makes the engine pick worse moves on purpose, together with a shallow
/// search. These have no rating attached and are not shown with one: we have
/// not measured them against human play, and a number we cannot stand behind is
/// worse than no number.
class EngineStrength {
  const EngineStrength(this.id, this.name, this.description,
      {this.skill, this.depth, this.moveTime = 650});

  /// What the rest of the app stores, passes around and logs. For a rung the
  /// engine rates, it is that rating; for the ones below, it is a small number
  /// that only identifies the rung.
  final int id;

  final String name, description;

  /// 0–20, Stockfish's own scale. Null means the rung is set by `UCI_Elo`.
  final int? skill;

  /// Plies. Null lets the search run for [moveTime] alone.
  final int? depth;

  final int moveTime;

  /// True when [id] is a rating the engine itself was asked for, and so a
  /// number worth showing. False for the rungs below Stockfish's floor.
  bool get isRated => skill == null;
}

/// Weakest first. The four below 1320 are new; the seven above are unchanged,
/// so nobody's usual opponent moved.
const engineStrengths = <EngineStrength>[
  // Depth 1 sees only its own move: it takes a free piece in front of it and
  // walks into anything that takes two moves to show up.
  EngineStrength(10, 'Yeni başlayan', 'Taşları yeni öğrenenler için',
      skill: 0, depth: 1, moveTime: 300),
  EngineStrength(20, 'Öğrenen', 'Bedava taşı alır, tuzağı görmez',
      skill: 0, depth: 2, moveTime: 400),
  EngineStrength(30, 'Heveskâr', 'Tek hamlelik tehditleri görür',
      skill: 2, depth: 4, moveTime: 500),
  EngineStrength(40, 'Amatör', 'Basit taktikleri kaçırmaz',
      skill: 5, depth: 6, moveTime: 600),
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
