import 'package:flutter/material.dart';

class EstadoChip extends StatelessWidget {
  final String estado;
  const EstadoChip({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(color: _color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  String get _label {
    const labels = {
      'pendiente': 'Pendiente',
      'confirmada': 'Confirmada',
      'completada': 'Completada',
      'cancelada': 'Cancelada',
      'no_asistio': 'No asistió',
    };
    return labels[estado] ?? estado;
  }

  Color get _color {
    const colors = {
      'pendiente': Colors.orange,
      'confirmada': Colors.blue,
      'completada': Colors.green,
      'cancelada': Colors.red,
      'no_asistio': Colors.grey,
    };
    return colors[estado] ?? Colors.grey;
  }
}
