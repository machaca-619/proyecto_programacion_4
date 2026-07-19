import 'package:flutter/material.dart';
import '../../models/cita_model.dart';
import '../../services/cita_service.dart';
import '../../services/medico_service.dart';

class CancelarCitaDialog extends StatefulWidget {
  final CitaModel cita;
  final String idUsuario;

  const CancelarCitaDialog({super.key, required this.cita, required this.idUsuario});

  @override
  State<CancelarCitaDialog> createState() => _CancelarCitaDialogState();
}

class _CancelarCitaDialogState extends State<CancelarCitaDialog> {
  final _motivoController = TextEditingController();
  bool _procesando = false;

  @override
  void dispose() {
    _motivoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fecha = '${widget.cita.fechaHoraInicio.day}/${widget.cita.fechaHoraInicio.month}/${widget.cita.fechaHoraInicio.year}';
    final hora = '${widget.cita.fechaHoraInicio.hour.toString().padLeft(2, '0')}:${widget.cita.fechaHoraInicio.minute.toString().padLeft(2, '0')}';

    return AlertDialog(
      title: const Text('Cancelar Cita'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fecha: $fecha a las $hora'),
          Text('Médico: Dr. ${widget.cita.nombreMedico}'),
          const SizedBox(height: 16),
          TextField(
            controller: _motivoController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Motivo de cancelación (opcional)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _procesando ? null : () => Navigator.pop(context, false),
          child: const Text('Volver'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
          onPressed: _procesando ? null : _cancelar,
          child: _procesando
              ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Confirmar Cancelación'),
        ),
      ],
    );
  }

  Future<void> _cancelar() async {
    setState(() => _procesando = true);

    final motivo = _motivoController.text.trim().isEmpty ? 'Cancelado por el paciente' : _motivoController.text.trim();

    final idUsuarioMedico = await MedicoService().obtenerIdUsuarioPorMedico(widget.cita.idMedico);

    await CitaService().cambiarEstadoCita(
      idCita: widget.cita.uid,
      nuevoEstado: 'cancelada',
      idUsuario: widget.idUsuario,
      motivoCambio: motivo,
      notificarAUsuarioId: idUsuarioMedico,
      tituloNotificacion: 'Cita cancelada',
      mensajeNotificacion: 'La cita con ${widget.cita.nombrePaciente} ha sido cancelada por el paciente.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }
}
