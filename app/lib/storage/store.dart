import 'package:shared_preferences/shared_preferences.dart';

import '../logic/game.dart';

/// Persistencia de la partida en curso. Se guarda en cada turno: si el teléfono se
/// muere en mitad del asado, al abrir la app se vuelve donde estaba.
class Store {
  static const _kPartida = 'partida';
  static const _kNombres = 'ultimos_nombres';

  final SharedPreferences _prefs;

  Store(this._prefs);

  static Future<Store> abrir() async =>
      Store(await SharedPreferences.getInstance());

  Game? cargarPartida() {
    final s = _prefs.getString(_kPartida);
    if (s == null) return null;
    try {
      return Game.decode(s);
    } catch (_) {
      // Formato viejo o corrupto: mejor arrancar limpio que crashear en la mesa.
      _prefs.remove(_kPartida);
      return null;
    }
  }

  Future<void> guardarPartida(Game g) =>
      _prefs.setString(_kPartida, g.encode());

  Future<void> borrarPartida() => _prefs.remove(_kPartida);

  /// La misma barra juega siempre: no tiene sentido teclear cuatro nombres cada vez.
  List<String> ultimosNombres() => _prefs.getStringList(_kNombres) ?? const [];

  Future<void> guardarNombres(List<String> nombres) =>
      _prefs.setStringList(_kNombres, nombres);
}
