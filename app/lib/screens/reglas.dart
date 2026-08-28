import 'package:flutter/material.dart';

import '../format.dart';
import '../logic/models.dart';
import '../theme/potranca_theme.dart';

/// "¿Cuánto valían tres 4?" — la chuleta consultable sin salir de la mesa.
/// La tabla sale de `_config/reglas.md`; si una regla cambia, cambia allá.
class ReglasScreen extends StatelessWidget {
  final GameConfig config;

  const ReglasScreen({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reglas')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('PUNTAJES', style: label),
          const SizedBox(height: 10),
          _Tabla(
            filas: const [
              ('Cada 1', '100'),
              ('Cada 5', '50'),
              ('Tres 1', '1.000'),
              ('Tres 2 / 3 / 4 / 5 / 6', 'dado × 100'),
              ('Cuatro iguales', 'el trío × 2'),
              ('Cinco iguales', 'el trío × 4'),
              ('Escalera', '500'),
              ('Escalera servida', '1.500'),
            ],
            destacar: const {6, 7},
          ),
          const SizedBox(height: 8),
          const _Nota(
            'Los 2, 3, 4 y 6 no suman nada sueltos: solo en trío o escalera. '
            'Las combinaciones valen dentro de una misma tirada.',
          ),
          const _Nota(
            'Servida = la escalera sale en la primera tirada del turno, con los '
            '5 dados juntos.',
          ),
          const SizedBox(height: 24),
          Text('EL TURNO', style: label),
          const SizedBox(height: 10),
          const _Bloque(
            titulo: 'Tirar y apartar',
            texto: 'Tirás los 5 dados. Para seguir tenés que apartar al menos un '
                'dado o combinación que sume.',
          ),
          const _Bloque(
            titulo: 'Plantarse o volver a tirar',
            texto: 'Plantarte manda los puntos del turno a la planilla y pasa el '
                'turno. Volver a tirar es solo con los dados que quedaron.',
          ),
          const _Bloque(
            titulo: 'Pifia',
            texto: 'Si una tirada no da ningún 1, ningún 5 ni combinación válida, '
                'perdés todo lo acumulado en ese turno.',
            color: P.rojo,
          ),
          const _Bloque(
            titulo: 'Mesa limpia',
            texto: 'Si los 5 dados apartados suman, volvés a tirar los 5 y seguís '
                'acumulando sobre lo que ya tenías.',
            color: P.dorado,
          ),
          const SizedBox(height: 24),
          Text('ESTA PARTIDA', style: label),
          const SizedBox(height: 10),
          _Tabla(
            filas: [
              ('Meta', miles(config.meta)),
              (
                'Apertura',
                config.apertura == 0 ? 'sin apertura' : miles(config.apertura),
              ),
              ('Cierre exacto', config.cierreExacto ? 'sí' : 'no'),
              ('Cinco 1 gana', config.cincoUnosGana ? 'sí' : 'no'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tabla extends StatelessWidget {
  final List<(String, String)> filas;
  final Set<int> destacar;

  const _Tabla({required this.filas, this.destacar = const {}});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: P.panoClaro,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: P.panoBorde),
    ),
    child: Column(
      children: [
        for (var i = 0; i < filas.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              border: i == filas.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: P.panoBorde)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    filas[i].$1,
                    style: TextStyle(
                      fontSize: 15,
                      color: destacar.contains(i) ? P.dorado : P.marfil,
                      fontWeight:
                          destacar.contains(i) ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
                Text(
                  filas[i].$2,
                  style: cifra(
                    size: 16,
                    color: destacar.contains(i) ? P.dorado : P.marfil,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Nota extends StatelessWidget {
  final String texto;

  const _Nota(this.texto);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      texto,
      style: const TextStyle(fontSize: 13, color: P.marfilTenue, height: 1.4),
    ),
  );
}

class _Bloque extends StatelessWidget {
  final String titulo;
  final String texto;
  final Color color;

  const _Bloque({
    required this.titulo,
    required this.texto,
    this.color = P.marfil,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: P.panoClaro,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: P.panoBorde),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 14, color: P.marfilTenue, height: 1.4),
        ),
      ],
    ),
  );
}
