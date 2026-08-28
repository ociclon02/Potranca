import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/game.dart';
import '../logic/models.dart';
import '../theme/potranca_theme.dart';
import '../widgets/pad_anotacion.dart';
import 'planilla.dart';
import 'reglas.dart';

/// "¿Cómo venimos?" — la pantalla donde vive la app.
class PartidaScreen extends StatelessWidget {
  final Game game;
  final ValueChanged<Game> onCambio;
  final VoidCallback onNuevaPartida;

  const PartidaScreen({
    super.key,
    required this.game,
    required this.onCambio,
    required this.onNuevaPartida,
  });

  Future<void> _anotar(BuildContext context) async {
    final s = game.standing;
    final j = game.turnoDe;
    final r = await abrirPad(
      context,
      nombre: game.jugadores[j],
      config: game.config,
      total: s.totales[j],
      abierto: s.abiertos[j],
    );
    if (r == null) return;
    onCambio(
      game.anotar(TurnEntry(jugador: j, puntos: r.puntos, kind: r.kind)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = game.standing;
    final turno = game.turnoDe;
    final lider = _lider(s.totales);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('La Potranca', style: TextStyle(fontSize: 18)),
            Text(
              'Vuelta ${game.vueltaActual} · meta ${miles(game.config.meta)}',
              style: const TextStyle(fontSize: 12, color: P.marfilTenue),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Planilla',
            icon: const Icon(Icons.table_rows_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlanillaScreen(game: game, onCambio: onCambio),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Reglas',
            icon: const Icon(Icons.help_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReglasScreen(config: game.config),
              ),
            ),
          ),
          PopupMenuButton<String>(
            color: P.panoClaro,
            onSelected: (v) {
              if (v == 'nueva') onNuevaPartida();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'nueva', child: Text('Nueva partida')),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: game.jugadores.length,
        itemBuilder: (_, i) => _TarjetaJugador(
          nombre: game.jugadores[i],
          total: s.totales[i],
          meta: game.config.meta,
          abierto: s.abiertos[i],
          apertura: game.config.apertura,
          esTurno: i == turno,
          esLider: i == lider && s.totales[i] > 0,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: P.panoBorde)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _anotar(context),
                  child: Text('Anotar · ${game.jugadores[turno]}'),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 56,
                height: 56,
                child: OutlinedButton(
                  // El error recién cometido: se tecleó 500 en vez de 550 hace dos
                  // segundos. No debería obligar a ir hasta la planilla.
                  onPressed: game.turnos.isEmpty
                      ? null
                      : () => onCambio(game.deshacer()),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(56, 56),
                  ),
                  child: const Icon(Icons.undo, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _lider(List<int> totales) {
    var mejor = 0;
    for (var i = 1; i < totales.length; i++) {
      if (totales[i] > totales[mejor]) mejor = i;
    }
    return mejor;
  }
}

class _TarjetaJugador extends StatelessWidget {
  final String nombre;
  final int total;
  final int meta;
  final bool abierto;
  final int apertura;
  final bool esTurno;
  final bool esLider;

  const _TarjetaJugador({
    required this.nombre,
    required this.total,
    required this.meta,
    required this.abierto,
    required this.apertura,
    required this.esTurno,
    required this.esLider,
  });

  @override
  Widget build(BuildContext context) {
    final progreso = meta == 0 ? 0.0 : (total / meta).clamp(0.0, 1.0);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: esTurno ? P.panoClaro : P.pano,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: esTurno
              ? P.dorado
              : (esLider ? P.dorado.withValues(alpha: 0.4) : P.panoBorde),
          width: esTurno ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (esTurno) ...[
            Text('ES TU TURNO', style: label.copyWith(color: P.dorado)),
            const SizedBox(height: 4),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: esTurno ? 20 : 17,
                        fontWeight: FontWeight.w700,
                        color: P.marfil,
                      ),
                    ),
                    if (!abierto) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: P.panoBorde),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'sin abrir · ${miles(apertura)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: P.marfilTenue,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                miles(total),
                style: cifra(
                  size: esTurno ? 40 : 34,
                  color: esLider ? P.dorado : P.marfil,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 5,
              backgroundColor: P.panoBorde,
              valueColor: AlwaysStoppedAnimation(
                esLider ? P.dorado : P.marfilTenue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
