import 'models.dart';

/// La única función que decide qué le pasa a un jugador al terminar su turno.
///
/// Precedencia, en orden — el primero que aplica gana. El orden importa:
/// una pifia sin abrir es `pifia` y no `noAbrio` (las dos suman 0 pero se leen
/// distinto), cinco 1 gana aunque el jugador esté sin abrir, y pasarse se evalúa
/// antes que ganar o con cierre exacto nadie se pasaría nunca.
TurnEval evaluarTurno({
  required GameConfig config,
  required int total,
  required bool abierto,
  required int puntos,
  required TurnKind kind,
}) {
  if (kind == TurnKind.pifia) {
    return const TurnEval(TurnOutcome.pifia, 0);
  }
  if (kind == TurnKind.cincoUnos && config.cincoUnosGana) {
    // Gana por regla, no por puntaje: no suma nada al total.
    return const TurnEval(TurnOutcome.victoria, 0);
  }
  if (!abierto && puntos < config.apertura) {
    return const TurnEval(TurnOutcome.noAbrio, 0);
  }
  final nuevo = total + puntos;
  if (config.cierreExacto && nuevo > config.meta) {
    return const TurnEval(TurnOutcome.sePaso, 0);
  }
  if (nuevo >= config.meta) {
    return TurnEval(TurnOutcome.victoria, puntos);
  }
  return TurnEval(TurnOutcome.anotado, puntos);
}

/// La foto de la partida después de reproducir todos los turnos.
class Standing {
  final List<int> totales;
  final List<bool> abiertos;

  /// Outcome de cada turno, paralelo a la lista de entries.
  final List<TurnOutcome> outcomes;

  /// Lo que sumó cada turno, paralelo a la lista de entries.
  final List<int> sumados;

  /// Total del jugador justo después de ese turno, paralelo a la lista de entries.
  final List<int> totalesDespues;

  /// Total del jugador justo *antes* de ese turno. Lo necesita el pad al corregir
  /// una celda vieja: el preview tiene que evaluar contra el estado de ese momento,
  /// no contra el de ahora.
  final List<int> totalesAntes;

  /// Si el jugador estaba abierto justo antes de ese turno.
  final List<bool> abiertosAntes;

  /// Falso para los turnos que quedaron después de una victoria (solo puede pasar
  /// tras editar la planilla hacia atrás).
  final List<bool> aplicados;

  final int? ganador;

  const Standing({
    required this.totales,
    required this.abiertos,
    required this.outcomes,
    required this.sumados,
    required this.totalesDespues,
    required this.totalesAntes,
    required this.abiertosAntes,
    required this.aplicados,
    required this.ganador,
  });

  bool get terminada => ganador != null;
}

/// Reproduce la partida entera desde cero.
///
/// No se aplican deltas: si se corrige un turno viejo, todo lo que vino después
/// se recalcula. Es la única forma de que "abierto" y la victoria queden bien —
/// si el turno con el que alguien abrió baja de la apertura, nunca abrió, y nada
/// de lo que anotó después vale.
Standing reproducir({
  required GameConfig config,
  required int jugadores,
  required List<TurnEntry> entries,
}) {
  final totales = List<int>.filled(jugadores, 0);
  final abiertos = List<bool>.filled(jugadores, config.apertura == 0);
  final outcomes = <TurnOutcome>[];
  final sumados = <int>[];
  final totalesDespues = <int>[];
  final totalesAntes = <int>[];
  final abiertosAntes = <bool>[];
  final aplicados = <bool>[];
  int? ganador;

  for (final e in entries) {
    totalesAntes.add(totales[e.jugador]);
    abiertosAntes.add(abiertos[e.jugador]);
    if (ganador != null) {
      // Turno huérfano: la partida ya estaba terminada en este punto de la historia.
      outcomes.add(TurnOutcome.anotado);
      sumados.add(0);
      totalesDespues.add(totales[e.jugador]);
      aplicados.add(false);
      continue;
    }
    final ev = evaluarTurno(
      config: config,
      total: totales[e.jugador],
      abierto: abiertos[e.jugador],
      puntos: e.puntos,
      kind: e.kind,
    );
    totales[e.jugador] += ev.sumado;
    if (ev.outcome == TurnOutcome.anotado || ev.outcome == TurnOutcome.victoria) {
      abiertos[e.jugador] = true;
    }
    if (ev.outcome == TurnOutcome.victoria) {
      ganador = e.jugador;
    }
    outcomes.add(ev.outcome);
    sumados.add(ev.sumado);
    totalesDespues.add(totales[e.jugador]);
    aplicados.add(true);
  }

  return Standing(
    totales: totales,
    abiertos: abiertos,
    outcomes: outcomes,
    sumados: sumados,
    totalesDespues: totalesDespues,
    totalesAntes: totalesAntes,
    abiertosAntes: abiertosAntes,
    aplicados: aplicados,
    ganador: ganador,
  );
}
