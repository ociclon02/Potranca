import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/game.dart';
import '../logic/models.dart';
import '../theme/potranca_theme.dart';

/// "¿Con quién y hasta cuánto?"
class NuevaPartidaScreen extends StatefulWidget {
  final List<String> nombresSugeridos;
  final void Function(Game) onEmpezar;
  final VoidCallback? onCancelar;

  const NuevaPartidaScreen({
    super.key,
    required this.nombresSugeridos,
    required this.onEmpezar,
    this.onCancelar,
  });

  @override
  State<NuevaPartidaScreen> createState() => _NuevaPartidaScreenState();
}

class _NuevaPartidaScreenState extends State<NuevaPartidaScreen> {
  late final List<String> _jugadores = widget.nombresSugeridos.isEmpty
      ? <String>[]
      : [...widget.nombresSugeridos];
  final _nuevo = TextEditingController();
  GameConfig _config = const GameConfig();
  final _metaLibre = TextEditingController();

  @override
  void dispose() {
    _nuevo.dispose();
    _metaLibre.dispose();
    super.dispose();
  }

  void _agregar() {
    final n = _nuevo.text.trim();
    if (n.isEmpty || _jugadores.length >= 10) return;
    setState(() {
      _jugadores.add(n);
      _nuevo.clear();
    });
  }

  Future<void> _renombrar(int i) async {
    final ctrl = TextEditingController(text: _jugadores[i]);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: P.panoClaro,
        title: const Text('Renombrar'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nuevo != null && nuevo.isNotEmpty) {
      setState(() => _jugadores[i] = nuevo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final puedeEmpezar = _jugadores.length >= 2;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva partida'),
        leading: widget.onCancelar == null
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: widget.onCancelar,
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Text('JUGADORES', style: label),
          const SizedBox(height: 8),
          if (_jugadores.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Agregá al menos dos.',
                style: TextStyle(color: P.marfilTenue),
              ),
            ),
          // Se ordenan como se sientan en la mesa, no por puntaje.
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (a, b) => setState(() {
              _jugadores.insert(b, _jugadores.removeAt(a));
            }),
            children: [
              for (var i = 0; i < _jugadores.length; i++)
                Container(
                  key: ValueKey('$i-${_jugadores[i]}'),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: P.panoClaro,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: P.panoBorde),
                  ),
                  child: ListTile(
                    leading: ReorderableDragStartListener(
                      index: i,
                      child: const Icon(Icons.drag_indicator, color: P.marfilTenue),
                    ),
                    title: Text(
                      _jugadores[i],
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () => _renombrar(i),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: P.marfilTenue),
                      onPressed: () => setState(() => _jugadores.removeAt(i)),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nuevo,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Nombre'),
                  onSubmitted: (_) => _agregar(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _agregar,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: P.dorado,
                  foregroundColor: const Color(0xFF231A05),
                  minimumSize: const Size(52, 52),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('REGLAS DE LA MESA', style: label),
          const SizedBox(height: 12),
          _Ajuste(
            titulo: 'Meta',
            subtitulo: 'Puntaje al que se llega para ganar.',
            child: Wrap(
              spacing: 8,
              children: [
                for (final m in [5000, 10000])
                  ChoiceChip(
                    label: Text(miles(m)),
                    selected: _config.meta == m,
                    onSelected: (_) =>
                        setState(() => _config = _config.copyWith(meta: m)),
                  ),
                SizedBox(
                  width: 110,
                  height: 48,
                  child: TextField(
                    controller: _metaLibre,
                    keyboardType: TextInputType.number,
                    style: cifra(size: 15, weight: FontWeight.w600),
                    decoration: const InputDecoration(
                      hintText: 'Otra',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      isDense: true,
                    ),
                    onChanged: (v) {
                      final m = int.tryParse(v);
                      if (m != null && m > 0) {
                        setState(() => _config = _config.copyWith(meta: m));
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          _Ajuste(
            titulo: 'Apertura',
            subtitulo: 'Mano mínima para empezar a anotar.',
            child: Wrap(
              spacing: 8,
              children: [
                for (final a in [750, 500, 0])
                  ChoiceChip(
                    label: Text(a == 0 ? 'Sin apertura' : miles(a)),
                    selected: _config.apertura == a,
                    onSelected: (_) =>
                        setState(() => _config = _config.copyWith(apertura: a)),
                  ),
              ],
            ),
          ),
          _Switch(
            titulo: 'Cierre exacto',
            subtitulo: 'Hay que clavar la meta justo. Si te pasás, el turno no suma.',
            valor: _config.cierreExacto,
            onChanged: (v) =>
                setState(() => _config = _config.copyWith(cierreExacto: v)),
          ),
          _Switch(
            titulo: 'Cinco 1 gana',
            subtitulo: 'Cinco 1 en una tirada es victoria instantánea.',
            valor: _config.cincoUnosGana,
            onChanged: (v) =>
                setState(() => _config = _config.copyWith(cincoUnosGana: v)),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SafeArea(
          child: FilledButton(
            onPressed: puedeEmpezar
                ? () => widget.onEmpezar(
                    Game(config: _config, jugadores: _jugadores),
                  )
                : null,
            child: Text(
              puedeEmpezar ? 'Empezar' : 'Faltan jugadores',
            ),
          ),
        ),
      ),
    );
  }
}

class _Ajuste extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Widget child;

  const _Ajuste({
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: P.panoClaro,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: P.panoBorde),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          subtitulo,
          style: const TextStyle(fontSize: 13, color: P.marfilTenue),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class _Switch extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool valor;
  final ValueChanged<bool> onChanged;

  const _Switch({
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    decoration: BoxDecoration(
      color: P.panoClaro,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: P.panoBorde),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                subtitulo,
                style: const TextStyle(fontSize: 13, color: P.marfilTenue),
              ),
            ],
          ),
        ),
        Switch(value: valor, onChanged: onChanged),
      ],
    ),
  );
}
