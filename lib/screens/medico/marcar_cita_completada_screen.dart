import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/cita_model.dart';
import '../../models/usuario_model.dart';
import '../../services/cita_service.dart';
import '../../services/historial_service.dart';
import '../../services/medico_service.dart';
import '../../services/paciente_service.dart';

class MarcarCitaCompletadaScreen extends StatefulWidget {
  final CitaModel cita;
  final UsuarioModel usuario;

  const MarcarCitaCompletadaScreen({super.key, required this.cita, required this.usuario});

  @override
  State<MarcarCitaCompletadaScreen> createState() => _MarcarCitaCompletadaScreenState();
}

class _MarcarCitaCompletadaScreenState extends State<MarcarCitaCompletadaScreen> {
  final _diagnosticoController = TextEditingController();
  final _tratamientoController = TextEditingController();
  final _notasController = TextEditingController();
  final _citaService = CitaService();
  final _historialService = HistorialService();
  final _medicoService = MedicoService();
  bool _procesando = false;

  @override
  void dispose() {
    _diagnosticoController.dispose();
    _tratamientoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _completar() async {
    if (_diagnosticoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese el diagnóstico'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _procesando = true);

    final resultado = '${_diagnosticoController.text.trim()}\nTratamiento: ${_tratamientoController.text.trim()}\nNotas: ${_notasController.text.trim()}';
    await _citaService.actualizarResultadoConsulta(widget.cita.uid, resultado);

    final idUsuarioPaciente = await PacienteService().obtenerIdUsuarioPorPaciente(widget.cita.idPaciente);

    await _citaService.cambiarEstadoCita(
      idCita: widget.cita.uid,
      nuevoEstado: 'completada',
      idUsuario: widget.usuario.uid,
      motivoCambio: 'Consulta completada',
      notificarAUsuarioId: idUsuarioPaciente,
      tituloNotificacion: 'Consulta completada',
      mensajeNotificacion: 'Su consulta con Dr. ${widget.cita.nombreMedico} ha sido completada.',
    );

    final medico = await _medicoService.obtenerMedicoPorUsuario(widget.usuario.uid);

    await _historialService.agregarEntrada(
      idPaciente: widget.cita.idPaciente,
      idCita: widget.cita.uid,
      idMedico: medico?.uid ?? '',
      diagnostico: _diagnosticoController.text.trim(),
      tratamiento: _tratamientoController.text.trim(),
      notas: _notasController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Consulta completada e historial actualizado'), backgroundColor: AppColors.accent),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final fecha = '${widget.cita.fechaHoraInicio.day}/${widget.cita.fechaHoraInicio.month}/${widget.cita.fechaHoraInicio.year}';
    final hora = '${widget.cita.fechaHoraInicio.hour.toString().padLeft(2, '0')}:${widget.cita.fechaHoraInicio.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.medicoBar,
        foregroundColor: Colors.white,
        title: const Text('Registrar Consulta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Datos de la Cita', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Paciente: ${widget.cita.nombrePaciente}'),
                    Text('Fecha: $fecha a las $hora'),
                    if (widget.cita.motivoConsulta.isNotEmpty)
                      Text('Motivo: ${widget.cita.motivoConsulta}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _diagnosticoController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Diagnóstico *',
                hintText: 'Ingrese el diagnóstico del paciente...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.medicoBar, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tratamientoController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Tratamiento',
                hintText: 'Tratamiento indicado...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.medicoBar, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notasController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notas adicionales',
                hintText: 'Observaciones, indicaciones especiales...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.medicoBar, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _procesando ? null : _completar,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.medicoBar,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _procesando
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Guardar historial y completar cita', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
