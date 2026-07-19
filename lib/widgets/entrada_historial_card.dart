import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/entrada_historial_model.dart';
import '../utils/app_date_utils.dart';

class EntradaHistorialCard extends StatelessWidget {
  final EntradaHistorialModel entrada;
  final String nombreMedico;
  final Color accentColor;

  const EntradaHistorialCard({
    super.key,
    required this.entrada,
    required this.nombreMedico,
    this.accentColor = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(AppDateUtils.formatFecha(entrada.fecha), style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const Spacer(),
                Text('Dr. $nombreMedico', style: TextStyle(color: accentColor, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 20),
            if (entrada.diagnostico.isNotEmpty) ...[
              const Text('Diagnóstico', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(entrada.diagnostico),
              const SizedBox(height: 12),
            ],
            if (entrada.tratamiento.isNotEmpty) ...[
              const Text('Tratamiento', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(entrada.tratamiento),
              const SizedBox(height: 12),
            ],
            if (entrada.notas.isNotEmpty) ...[
              const Text('Notas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(entrada.notas),
            ],
          ],
        ),
      ),
    );
  }
}
