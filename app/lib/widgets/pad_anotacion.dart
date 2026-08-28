import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/models.dart';
import '../logic/scoring.dart';
import '../theme/potranca_theme.dart';

/// Lo que devuelve el pad al confirmar.
typedef Anotacion = ({int puntos, TurnKind kind});

/// El pad de anotación. Bottom sheet: se sigue viendo la mesa detrás.
///
/// Teclado numérico propio y no el del sistema — teclas más grandes, no tapa media
/// pantalla, y no ofrece caracteres que acá no van. Arriba, el preview en vivo: el
/// jugador ve la consecuencia *antes* de confirmar.
Future<Anotacion?> abrirPad(
  BuildContext context, {
  required String nombre,
  required GameConfig config,
  required int total,
  required bool abierto,
  int puntosIniciales = 0,
  TurnKind kindInicial = TurnKind.normal,
  bool editando = false,
}) {
  return showModalBottomSheet<Anotacion>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _Pad(
      nombre: nombre,
      config: config,
      total: total,
      abierto: abierto,
      puntosIniciales: puntosIniciales,
      kindInicial: kindInicial,
      editando: editando,
    ),
  );
}

class _Pad extends StatefulWidget {
  final String nombre;
  final GameConfig config;
  final int total;
  final bool abierto;
  final int puntosIniciales;
  final TurnKind kindInicial;
  final bool editando;

  const _Pad({
    required this.nombre,
    required this.config,
    required this.total,
    required this.abierto,
    required this.puntosIniciales,
    required this.kindInicial,
    required this.editando,
  });

  @override
  State<_Pad> createState() => _PadState();
}

class _PadState extends State<_Pad> {
  late String _buf = widget.puntosIniciales > 0
      ? widget.puntosIniciales.toString()
      : '';

  int get _puntos => int.tryParse(_buf) ?? 0;

  void _tecla(String t) {
    setState(() {
      if (t == '⌫') {
        if (_buf.isNotEmpty) _buf = _buf.substring(0, _buf.length - 1);
      } else if (_buf.length + t.length <= 6) {
        if (_buf.isEmpty && t == '00') return;
        _buf += t;
      }
    });
  }

  TurnEval get _eval => evaluarTurno(
    config: widget.config,
    total: widget.total,
    abierto: widget.abierto,
    puntos: _puntos,
    kind: TurnKind.normal,
  );

  /// El preview es el corazón de la pantalla: sin sorpresas ni discusiones.
  (String, Color) get _preview {
    if (_buf.isEmpty) {
      final falta = widget.config.meta - widget.total;
      if (!widget.abierto && widget.config.apertura > 0) {
        return ('Necesita ${miles(widget.config.apertura)} para abrir', P.marfilTenue);
      }
      return ('Le faltan ${miles(falta)} para la meta', P.marfilTenue);
    }
    final e = _eval;
    return switch (e.outcome) {
      TurnOutcome.noAbrio => (
        'No llega a la apertura de ${miles(widget.config.apertura)} — suma 0',
        P.rojo,
      ),
      TurnOutcome.sePaso => (
        'Se pasa por ${miles(widget.total + _puntos - widget.config.meta)} — suma 0',
        P.rojo,
      ),
      TurnOutcome.victoria => ('Gana la partida', P.dorado),
      _ => ('Total: ${miles(widget.total + e.sumado)}', P.marfil),
    };
  }

  void _confirmar(TurnKind kind) {
    Navigator.pop(context, (
      puntos: kind == TurnKind.normal ? _puntos : 0,
      kind: kind,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final (texto, color) = _preview;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: P.pano,
          border: Border(top: BorderSide(color: P.panoBorde)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: P.panoBorde,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                widget.editando ? 'CORREGIR EL TURNO DE' : 'ANOTA',
                style: label,
              ),
              const SizedBox(height: 2),
              Text(
                widget.nombre,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: P.marfil,
                ),
              ),
              const SizedBox(height: 20),
              // El número que se está tecleando.
              Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: P.panoClaro,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: P.panoBorde),
                ),
                child: Text(
                  _buf.isEmpty ? '0' : miles(_puntos),
                  style: cifra(
                    size: 44,
                    color: _buf.isEmpty ? P.marfilTenue : P.marfil,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final fila in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['00', '0', '⌫'],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      for (final t in fila)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _Tecla(t, () => _tecla(t)),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _buf.isEmpty ? null : () => _confirmar(TurnKind.normal),
                child: Text(widget.editando ? 'Guardar' : 'Plantar'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _confirmar(TurnKind.pifia),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: P.rojo,
                        side: const BorderSide(color: P.rojo),
                      ),
                      child: const Text('Pifia'),
                    ),
                  ),
                  if (widget.config.cincoUnosGana) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _confirmar(TurnKind.cincoUnos),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: P.dorado,
                          side: const BorderSide(color: P.dorado),
                        ),
                        child: const Text('Cinco 1'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tecla extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;

  const _Tecla(this.texto, this.onTap);

  @override
  Widget build(BuildContext context) {
    final borrar = texto == '⌫';
    return SizedBox(
      height: 64,
      child: Material(
        color: borrar ? Colors.transparent : P.panoClaro,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: borrar
                ? const Icon(Icons.backspace_outlined, color: P.marfilTenue)
                : Text(texto, style: cifra(size: 26, weight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}
