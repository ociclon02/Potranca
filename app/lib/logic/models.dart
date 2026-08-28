// Modelo de datos de una partida de La Potranca.
//
// Dart puro: acá no entra Flutter. Ver `_config/reglas.md` para las reglas de mesa
// y `stages/01-reglas/output/maquina-de-estados.md` para la precedencia de outcomes.

/// Lo que el jugador declaró al terminar su turno.
enum TurnKind {
  /// Se plantó con un puntaje.
  normal,

  /// Tirada nula: pierde lo acumulado en el turno.
  pifia,

  /// Cinco 1 en una tirada.
  cincoUnos,
}

/// Qué le terminó pasando al turno una vez aplicadas las reglas.
enum TurnOutcome {
  /// Turno normal, los puntos van a la planilla.
  anotado,

  /// Pifia: suma 0.
  pifia,

  /// Estaba sin abrir y la mano no llegó a la apertura: suma 0 y sigue sin abrir.
  noAbrio,

  /// Cierre exacto activo y se pasaba de la meta: el turno se invalida.
  sePaso,

  /// Llegó a la meta (o cinco 1 con la regla activa).
  victoria,
}

extension TurnOutcomeLabel on TurnOutcome {
  String get etiqueta => switch (this) {
    TurnOutcome.anotado => 'Anotado',
    TurnOutcome.pifia => 'Pifia',
    TurnOutcome.noAbrio => 'Sin abrir',
    TurnOutcome.sePaso => 'Se pasó',
    TurnOutcome.victoria => 'Ganó',
  };
}

/// Las reglas de mesa elegidas al crear la partida. Se congelan: cambiarlas con la
/// partida empezada haría que la planilla deje de significar algo.
class GameConfig {
  /// Puntaje objetivo.
  final int meta;

  /// Mano mínima para anotar por primera vez. 0 desactiva la apertura.
  final int apertura;

  /// Hay que llegar a la meta justo; pasarse invalida el turno.
  final bool cierreExacto;

  /// Cinco 1 es victoria instantánea.
  final bool cincoUnosGana;

  const GameConfig({
    this.meta = 10000,
    this.apertura = 750,
    this.cierreExacto = true,
    this.cincoUnosGana = true,
  });

  GameConfig copyWith({
    int? meta,
    int? apertura,
    bool? cierreExacto,
    bool? cincoUnosGana,
  }) => GameConfig(
    meta: meta ?? this.meta,
    apertura: apertura ?? this.apertura,
    cierreExacto: cierreExacto ?? this.cierreExacto,
    cincoUnosGana: cincoUnosGana ?? this.cincoUnosGana,
  );

  Map<String, dynamic> toJson() => {
    'meta': meta,
    'apertura': apertura,
    'cierreExacto': cierreExacto,
    'cincoUnosGana': cincoUnosGana,
  };

  factory GameConfig.fromJson(Map<String, dynamic> j) => GameConfig(
    meta: j['meta'] as int? ?? 10000,
    apertura: j['apertura'] as int? ?? 750,
    cierreExacto: j['cierreExacto'] as bool? ?? true,
    cincoUnosGana: j['cincoUnosGana'] as bool? ?? true,
  );
}

/// Un turno tal como se cargó. Guarda la *entrada*, no el resultado: el resultado se
/// deriva reproduciendo la partida, así una corrección arrastra todo lo que sigue.
class TurnEntry {
  final int jugador;
  final int puntos;
  final TurnKind kind;

  const TurnEntry({
    required this.jugador,
    required this.puntos,
    this.kind = TurnKind.normal,
  });

  TurnEntry copyWith({int? puntos, TurnKind? kind}) => TurnEntry(
    jugador: jugador,
    puntos: puntos ?? this.puntos,
    kind: kind ?? this.kind,
  );

  Map<String, dynamic> toJson() => {
    'jugador': jugador,
    'puntos': puntos,
    'kind': kind.name,
  };

  factory TurnEntry.fromJson(Map<String, dynamic> j) => TurnEntry(
    jugador: j['jugador'] as int,
    puntos: j['puntos'] as int,
    kind: TurnKind.values.firstWhere(
      (k) => k.name == j['kind'],
      orElse: () => TurnKind.normal,
    ),
  );
}

/// El resultado de evaluar un turno contra el estado de la partida.
class TurnEval {
  final TurnOutcome outcome;

  /// Lo que efectivamente se sumó al total (0 en pifia, sin abrir y se pasó).
  final int sumado;

  const TurnEval(this.outcome, this.sumado);
}
