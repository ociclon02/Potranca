import 'package:flutter/material.dart';

import 'logic/game.dart';
import 'screens/nueva_partida.dart';
import 'screens/partida.dart';
import 'screens/victoria.dart';
import 'storage/store.dart';
import 'theme/potranca_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.abrir();
  runApp(PotrancaApp(store: store));
}

class PotrancaApp extends StatelessWidget {
  final Store store;

  const PotrancaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'La Potranca',
    debugShowCheckedModeBanner: false,
    theme: potrancaTheme(),
    home: _Raiz(store: store),
  );
}

/// Única fuente de verdad. Qué pantalla se ve sale del estado de la partida, no de
/// la pila de navegación: sin partida → nueva partida; terminada → victoria; si no,
/// la mesa.
class _Raiz extends StatefulWidget {
  final Store store;

  const _Raiz({required this.store});

  @override
  State<_Raiz> createState() => _RaizState();
}

class _RaizState extends State<_Raiz> {
  late Game? _game = widget.store.cargarPartida();

  /// Aparece solo si el jugador pide una partida nueva teniendo una en curso.
  bool _forzarNueva = false;

  void _cambio(Game g) {
    setState(() {
      _game = g;
      _forzarNueva = false;
    });
    // Se guarda en cada turno: si el teléfono se muere en mitad del asado, no se
    // perdió nada.
    widget.store.guardarPartida(g);
  }

  void _empezar(Game g) {
    widget.store.guardarNombres(g.jugadores);
    _cambio(g);
  }

  @override
  Widget build(BuildContext context) {
    final g = _game;

    if (g == null || _forzarNueva) {
      return NuevaPartidaScreen(
        nombresSugeridos: g?.jugadores ?? widget.store.ultimosNombres(),
        onEmpezar: _empezar,
        onCancelar: g == null ? null : () => setState(() => _forzarNueva = false),
      );
    }

    if (g.standing.terminada) {
      return VictoriaScreen(
        game: g,
        onCambio: _cambio,
        onNuevaPartida: () => setState(() => _forzarNueva = true),
      );
    }

    return PartidaScreen(
      game: g,
      onCambio: _cambio,
      onNuevaPartida: () => setState(() => _forzarNueva = true),
    );
  }
}
