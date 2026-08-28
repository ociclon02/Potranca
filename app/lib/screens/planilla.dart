import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/game.dart';
import '../logic/models.dart';
import '../logic/scoring.dart';
import '../theme/potranca_theme.dart';
import '../widgets/pad_anotacion.dart';

const _anchoCeldaMin = 104.0;
const _anchoVuelta = 52.0;
const _altoFila = 62.0;

/// "¿Quién anotó qué?" — la hoja de papel.
///
/// Tocar una celda la corrige, y los totales se recalculan en cascada: `Game.editar`
/// devuelve una partida nueva y `standing` la reproduce entera desde cero.
class PlanillaScreen extends StatefulWidget {
  final Game game;
  final ValueChanged<Game> onCambio;

  const PlanillaScreen({super.key, required this.game, required this.onCambio});

  @override
  State<PlanillaScreen> createState() => _PlanillaScreenState();
}

class _PlanillaScreenState extends State<PlanillaScreen> {
  late Game _game = widget.game;

  Future<void> _editar(int indice) async {
    final s = _game.standing;
    final t = _game.turnos[indice];
    final r = await abrirPad(
      context,
      nombre: _game.jugadores[t.jugador],
      config: _game.config,
      total: s.totalesAntes[indice],
      abierto: s.abiertosAntes[indice],
      puntosIniciales: t.puntos,
      kindInicial: t.kind,
      editando: true,
    );
    if (r == null) return;
    setState(() {
      _game = _game.editar(indice, puntos: r.puntos, kind: r.kind);
    });
    widget.onCambio(_game);
  }

  @override
  Widget build(BuildContext context) {
    final g = _game;
    final s = g.standing;
    final n = g.jugadores.length;
    final vueltas = (g.turnos.length + n - 1) ~/ n;
    // Con pocos jugadores las columnas se estiran para llenar la pantalla; con
    // muchos se van al ancho mínimo y la tabla scrollea.
    final disponible = MediaQuery.sizeOf(context).width;
    final celda = math.max(_anchoCeldaMin, (disponible - _anchoVuelta) / n);
    final ancho = _anchoVuelta + n * celda;
    final margenAbajo = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planilla'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('TOCÁ UNA CELDA PARA CORREGIRLA', style: label),
            ),
          ),
        ),
      ),
      body: g.turnos.isEmpty
          ? const Center(
              child: Text(
                'Todavía no anotó nadie.',
                style: TextStyle(color: P.marfilTenue),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: ancho,
                child: Column(
                  children: [
                    // Encabezado: los nombres.
                    Container(
                      height: 44,
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: P.panoBorde)),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: _anchoVuelta),
                          for (var j = 0; j < n; j++)
                            SizedBox(
                              width: celda,
                              child: Center(
                                child: Text(
                                  g.jugadores[j],
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: s.ganador == j ? P.dorado : P.marfil,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: vueltas,
                        itemBuilder: (_, v) => SizedBox(
                          height: _altoFila,
                          child: Row(
                            children: [
                              SizedBox(
                                width: _anchoVuelta,
                                child: Center(
                                  child: Text(
                                    '${v + 1}',
                                    style: cifra(
                                      size: 15,
                                      weight: FontWeight.w600,
                                      color: P.marfilTenue,
                                    ),
                                  ),
                                ),
                              ),
                              for (var j = 0; j < n; j++)
                                _Celda(
                                  indice: v * n + j,
                                  ancho: celda,
                                  standing: s,
                                  total: g.turnos.length,
                                  onTap: _editar,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Totales, fijos al pie.
                    Container(
                      height: 64 + margenAbajo,
                      padding: EdgeInsets.only(bottom: margenAbajo),
                      decoration: const BoxDecoration(
                        color: P.panoClaro,
                        border: Border(top: BorderSide(color: P.panoBorde)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: _anchoVuelta,
                            child: Center(child: Text('TOT', style: label)),
                          ),
                          for (var j = 0; j < n; j++)
                            SizedBox(
                              width: celda,
                              child: Center(
                                child: Text(
                                  miles(s.totales[j]),
                                  style: cifra(
                                    size: 22,
                                    color: s.ganador == j ? P.dorado : P.marfil,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Celda extends StatelessWidget {
  final int indice;
  final double ancho;
  final Standing standing;
  final int total;
  final ValueChanged<int> onTap;

  const _Celda({
    required this.indice,
    required this.ancho,
    required this.standing,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (indice >= total) return SizedBox(width: ancho);

    final outcome = standing.outcomes[indice];
    final aplicado = standing.aplicados[indice];
    final sumado = standing.sumados[indice];

    final (color, tachado) = switch (outcome) {
      TurnOutcome.pifia => (P.rojo, false),
      TurnOutcome.noAbrio => (P.marfilTenue, false),
      TurnOutcome.sePaso => (P.marfilTenue, true),
      TurnOutcome.victoria => (P.dorado, false),
      TurnOutcome.anotado => (P.marfil, false),
    };

    return SizedBox(
      width: ancho,
      child: InkWell(
        onTap: () => onTap(indice),
        child: Opacity(
          opacity: aplicado ? 1 : 0.35,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: P.panoBorde),
                left: BorderSide(color: P.panoBorde),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  outcome == TurnOutcome.pifia ? 'pifia' : miles(sumado),
                  style: cifra(size: 19, color: color).copyWith(
                    decoration: tachado ? TextDecoration.lineThrough : null,
                    decorationColor: P.marfilTenue,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  outcome == TurnOutcome.noAbrio
                      ? 'sin abrir'
                      : miles(standing.totalesDespues[indice]),
                  style: TextStyle(
                    fontSize: 11,
                    color: P.marfilTenue,
                    fontFeatures: tabular.fontFeatures,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
