import 'dart:convert';

import 'models.dart';
import 'scoring.dart';

/// Una partida: la config congelada, los jugadores, y la lista de turnos cargados.
/// Todo lo demás (totales, quién abrió, quién ganó) se deriva reproduciendo.
class Game {
  final GameConfig config;
  final List<String> jugadores;
  final List<TurnEntry> turnos;

  Game({
    required this.config,
    required this.jugadores,
    List<TurnEntry>? turnos,
  }) : turnos = turnos ?? const [];

  Standing get standing => reproducir(
    config: config,
    jugadores: jugadores.length,
    entries: turnos,
  );

  /// A quién le toca. Con la partida terminada no significa nada.
  int get turnoDe => jugadores.isEmpty ? 0 : turnos.length % jugadores.length;

  /// Número de vuelta (1-based) del turno que se está por cargar.
  int get vueltaActual =>
      jugadores.isEmpty ? 1 : (turnos.length ~/ jugadores.length) + 1;

  Game anotar(TurnEntry e) =>
      Game(config: config, jugadores: jugadores, turnos: [...turnos, e]);

  Game deshacer() => turnos.isEmpty
      ? this
      : Game(
          config: config,
          jugadores: jugadores,
          turnos: turnos.sublist(0, turnos.length - 1),
        );

  /// Corrige un turno ya cargado. El recálculo en cascada sale solo: `standing`
  /// reproduce la partida entera.
  Game editar(int indice, {required int puntos, required TurnKind kind}) {
    final copia = [...turnos];
    copia[indice] = copia[indice].copyWith(puntos: puntos, kind: kind);
    return Game(config: config, jugadores: jugadores, turnos: copia);
  }

  /// Misma gente, mismas reglas, planilla en blanco.
  Game revancha() => Game(config: config, jugadores: jugadores);

  Map<String, dynamic> toJson() => {
    'config': config.toJson(),
    'jugadores': jugadores,
    'turnos': turnos.map((t) => t.toJson()).toList(),
  };

  factory Game.fromJson(Map<String, dynamic> j) => Game(
    config: GameConfig.fromJson(j['config'] as Map<String, dynamic>),
    jugadores: (j['jugadores'] as List).cast<String>(),
    turnos: (j['turnos'] as List)
        .map((t) => TurnEntry.fromJson(t as Map<String, dynamic>))
        .toList(),
  );

  String encode() => jsonEncode(toJson());

  static Game decode(String s) =>
      Game.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
