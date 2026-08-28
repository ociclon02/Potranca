import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/game.dart';
import '../theme/potranca_theme.dart';
import 'planilla.dart';

/// "¿Quién ganó?"
class VictoriaScreen extends StatelessWidget {
  final Game game;
  final ValueChanged<Game> onCambio;
  final VoidCallback onNuevaPartida;

  const VictoriaScreen({
    super.key,
    required this.game,
    required this.onCambio,
    required this.onNuevaPartida,
  });

  @override
  Widget build(BuildContext context) {
    final s = game.standing;
    final ganador = s.ganador!;
    final orden = List.generate(game.jugadores.length, (i) => i)
      ..sort((a, b) => s.totales[b].compareTo(s.totales[a]));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('GANÓ', style: label.copyWith(color: P.dorado)),
              const SizedBox(height: 6),
              Text(
                game.jugadores[ganador],
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: P.dorado,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'con ${miles(s.totales[ganador])} · meta ${miles(game.config.meta)}',
                style: const TextStyle(fontSize: 15, color: P.marfilTenue),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView(
                  children: [
                    for (var p = 0; p < orden.length; p++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: P.panoClaro,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: orden[p] == ganador ? P.dorado : P.panoBorde,
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text(
                                '${p + 1}',
                                style: cifra(
                                  size: 16,
                                  weight: FontWeight.w600,
                                  color: P.marfilTenue,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                game.jugadores[orden[p]],
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              miles(s.totales[orden[p]]),
                              style: cifra(
                                size: 22,
                                color: orden[p] == ganador ? P.dorado : P.marfil,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlanillaScreen(game: game, onCambio: onCambio),
                  ),
                ),
                child: const Text('Ver la planilla'),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => onCambio(game.revancha()),
                child: const Text('Revancha'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: onNuevaPartida,
                child: const Text('Nueva partida'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
