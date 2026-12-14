import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// A name for this copy of the app, so signed-out use can be counted.
///
/// Without it every guest event read back as the same word and three openings
/// by one person were indistinguishable from one opening by three. This is an
/// id for the install, never for the person: it is random, it is stored only
/// on this device, it is sent to nothing but our own analytics, and deleting
/// the app forgets it.
///
/// It is generated here rather than taken from the operating system on
/// purpose. `identifierForVendor` and its kind are stable across reinstalls
/// and shared between an author's apps, which is more than counting needs.
class InstallId {
  InstallId({SharedPreferences? preferences, Random? random})
      : _preferences = preferences,
        _random = random ?? Random.secure();

  static const key = 'analytics_install_id';

  static InstallId instance = InstallId();

  final SharedPreferences? _preferences;
  final Random _random;

  String? _value;

  /// Null until [load] has run, and null forever if storage refuses. Analytics
  /// treats that as "no id" and still logs the event: a missing bucket is
  /// worth less than a missing event.
  String? get value => _value;

  Future<void> load() async {
    try {
      final store = _preferences ?? await SharedPreferences.getInstance();
      final stored = store.getString(key);
      if (stored != null && _isUuid(stored)) {
        _value = stored;
        return;
      }
      final made = _uuidV4();
      await store.setString(key, made);
      _value = made;
    } catch (_) {
      // A phone that cannot keep a preference still gets to play.
    }
  }

  /// Version 4, as the database column expects. Written out rather than taken
  /// from a package: sixteen random bytes and two fixed nibbles are the whole
  /// specification, and analytics is not worth a dependency.
  String _uuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static final _uuidPattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  static bool _isUuid(String value) => _uuidPattern.hasMatch(value);
}
