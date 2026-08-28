import 'package:flutter_test/flutter_test.dart';
import 'package:potranca/logic/game.dart';
import 'package:potranca/logic/models.dart';
import 'package:potranca/logic/scoring.dart';

const base = GameConfig(meta: 10000, apertura: 750, cierreExacto: true);

TurnEval ev({
  GameConfig config = base,
  int total = 0,
  bool abierto = true,
  required int puntos,
  TurnKind kind = TurnKind.normal,
}) =>
    evaluarTurno(
      config: config,
      total: total,
      abierto: abierto,
      puntos: puntos,
      kind: kind,
    );

void main() {
  group('apertura', () {
    test('sin abrir y por debajo de la apertura no suma nada', () {
      final r = ev(abierto: false, puntos: 400);
      expect(r.outcome, TurnOutcome.noAbrio);
      expect(r.sumado, 0);
    });

    test('750 justos abren', () {
      final r = ev(abierto: false, puntos: 750);
      expect(r.outcome, TurnOutcome.anotado);
      expect(r.sumado, 750);
    });

    test('con apertura 0 se abre con cualquier cosa', () {
      final r = ev(
        config: base.copyWith(apertura: 0),
        abierto: false,
        puntos: 50,
      );
      expect(r.outcome, TurnOutcome.anotado);
    });
  });

  group('cierre exacto', () {
    test('pasarse por poco invalida el turno', () {
      final r = ev(total: 9800, puntos: 300);
      expect(r.outcome, TurnOutcome.sePaso);
      expect(r.sumado, 0);
    });

    test('clavarla gana', () {
      final r = ev(total: 9800, puntos: 200);
      expect(r.outcome, TurnOutcome.victoria);
      expect(r.sumado, 200);
    });

    test('sin cierre exacto, pasarse gana igual', () {
      final r = ev(
        config: base.copyWith(cierreExacto: false),
        total: 9800,
        puntos: 300,
      );
      expect(r.outcome, TurnOutcome.victoria);
      expect(r.sumado, 300);
    });
  });

  group('precedencia', () {
    test('una pifia sin abrir es pifia, no noAbrio', () {
      final r = ev(abierto: false, puntos: 0, kind: TurnKind.pifia);
      expect(r.outcome, TurnOutcome.pifia);
    });

    test('cinco 1 gana aunque el jugador esté sin abrir', () {
      final r = ev(abierto: false, puntos: 0, kind: TurnKind.cincoUnos);
      expect(r.outcome, TurnOutcome.victoria);
      expect(r.sumado, 0);
    });

    test('con la regla apagada, cinco 1 cae en la evaluación normal', () {
      final r = ev(
        config: base.copyWith(cincoUnosGana: false),
        abierto: false,
        puntos: 0,
        kind: TurnKind.cincoUnos,
      );
      expect(r.outcome, TurnOutcome.noAbrio);
    });
  });

  group('reproducción', () {
    test('lleva totales y estado de apertura a lo largo de la partida', () {
      final g = Game(config: base, jugadores: ['Octa', 'Colo'])
          .anotar(const TurnEntry(jugador: 0, puntos: 400))
          .anotar(const TurnEntry(jugador: 1, puntos: 800))
          .anotar(const TurnEntry(jugador: 0, puntos: 900))
          .anotar(const TurnEntry(jugador: 1, puntos: 0, kind: TurnKind.pifia));

      final s = g.standing;
      expect(s.totales, [900, 800]);
      expect(s.abiertos, [true, true]);
      expect(s.outcomes, [
        TurnOutcome.noAbrio,
        TurnOutcome.anotado,
        TurnOutcome.anotado,
        TurnOutcome.pifia,
      ]);
      expect(s.ganador, isNull);
    });

    test('corregir el turno de apertura hacia abajo tira todo lo que sigue', () {
      var g = Game(config: base, jugadores: ['Octa'])
          .anotar(const TurnEntry(jugador: 0, puntos: 800))
          .anotar(const TurnEntry(jugador: 0, puntos: 300))
          .anotar(const TurnEntry(jugador: 0, puntos: 200));
      expect(g.standing.totales, [1300]);

      // Se había contado mal: no eran 800, eran 400. Nunca abrió.
      g = g.editar(0, puntos: 400, kind: TurnKind.normal);
      final s = g.standing;
      expect(s.abiertos, [false]);
      expect(s.totales, [0]);
      expect(s.outcomes.every((o) => o == TurnOutcome.noAbrio), isTrue);
    });

    test('corregir el turno ganador hacia abajo devuelve la partida a en curso', () {
      var g = Game(config: base.copyWith(meta: 1000), jugadores: ['Octa'])
          .anotar(const TurnEntry(jugador: 0, puntos: 1000));
      expect(g.standing.ganador, 0);

      g = g.editar(0, puntos: 800, kind: TurnKind.normal);
      expect(g.standing.ganador, isNull);
      expect(g.standing.terminada, isFalse);
    });

    test('los turnos posteriores a una victoria quedan sin aplicar', () {
      final g = Game(config: base.copyWith(meta: 1000, apertura: 0), jugadores: ['A', 'B'])
          .anotar(const TurnEntry(jugador: 0, puntos: 1000))
          .anotar(const TurnEntry(jugador: 1, puntos: 500));
      final s = g.standing;
      expect(s.ganador, 0);
      expect(s.aplicados, [true, false]);
      expect(s.totales, [1000, 0]);
    });

    test('deshacer saca el último turno', () {
      final g = Game(config: base, jugadores: ['Octa'])
          .anotar(const TurnEntry(jugador: 0, puntos: 800))
          .anotar(const TurnEntry(jugador: 0, puntos: 800))
          .deshacer();
      expect(g.turnos.length, 1);
      expect(g.standing.totales, [800]);
    });

    test('la revancha conserva gente y reglas, y limpia la planilla', () {
      final g = Game(config: base, jugadores: ['Octa', 'Colo'])
          .anotar(const TurnEntry(jugador: 0, puntos: 800))
          .revancha();
      expect(g.turnos, isEmpty);
      expect(g.jugadores, ['Octa', 'Colo']);
      expect(g.config.meta, 10000);
    });
  });

  group('persistencia', () {
    test('una partida sobrevive el ida y vuelta a JSON', () {
      final g = Game(config: base.copyWith(meta: 5000), jugadores: ['Octa', 'Colo'])
          .anotar(const TurnEntry(jugador: 0, puntos: 950))
          .anotar(const TurnEntry(jugador: 1, puntos: 0, kind: TurnKind.pifia));

      final vuelta = Game.decode(g.encode());
      expect(vuelta.jugadores, g.jugadores);
      expect(vuelta.config.meta, 5000);
      expect(vuelta.turnos.length, 2);
      expect(vuelta.turnos[1].kind, TurnKind.pifia);
      expect(vuelta.standing.totales, g.standing.totales);
    });
  });

  group('turno', () {
    test('rota entre jugadores y cuenta las vueltas', () {
      var g = Game(config: base, jugadores: ['A', 'B', 'C']);
      expect(g.turnoDe, 0);
      expect(g.vueltaActual, 1);
      g = g.anotar(const TurnEntry(jugador: 0, puntos: 800));
      expect(g.turnoDe, 1);
      g = g.anotar(const TurnEntry(jugador: 1, puntos: 800));
      g = g.anotar(const TurnEntry(jugador: 2, puntos: 800));
      expect(g.turnoDe, 0);
      expect(g.vueltaActual, 2);
    });
  });
}
