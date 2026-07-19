import 'package:flutter/material.dart';
import '../models/cita_model.dart';
import 'estado_chip.dart';

class CitaCard extends StatelessWidget {
  final CitaModel cita;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool mostrarGestion;

  const CitaCard({super.key, required this.cita, this.onTap, this.trailing, this.mostrarGestion = false});

  @override
  Widget build(BuildContext context) {
    final fecha = '${cita.fechaHoraInicio.day.toString().padLeft(2, '0')}/${cita.fechaHoraInicio.month.toString().padLeft(2, '0')}/${cita.fechaHoraInicio.year}';
    final horaInicio = '${cita.fechaHoraInicio.hour.toString().padLeft(2, '0')}:${cita.fechaHoraInicio.minute.toString().padLeft(2, '0')}';
    final horaFin = '${cita.fechaHoraFin.hour.toString().padLeft(2, '0')}:${cita.fechaHoraFin.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$fecha  $horaInicio - $horaFin',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  EstadoChip(estado: cita.idEstado),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.medical_services, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text('Dr. ${cita.nombreMedico}', style: const TextStyle(color: Colors.grey))),
                ],
              ),
              if (cita.nombrePaciente.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(child: Text(cita.nombrePaciente, style: const TextStyle(color: Colors.grey))),
                  ],
                ),
              ],
              if (cita.motivoConsulta.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(cita.motivoConsulta, style: const TextStyle(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (mostrarGestion && cita.gestionDetalle != null && cita.gestionDetalle!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    cita.gestionDetalle!,
                    style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(height: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
