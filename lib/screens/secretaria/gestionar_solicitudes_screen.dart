import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/cita_model.dart';
import '../../models/usuario_model.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/cita_card.dart';

class GestionarSolicitudesScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const GestionarSolicitudesScreen({super.key, required this.usuario});

  @override
  State<GestionarSolicitudesScreen> createState() => _GestionarSolicitudesScreenState();
}

class _GestionarSolicitudesScreenState extends State<GestionarSolicitudesScreen> {
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();
  List<CitaModel> _solicitudes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);

    try {
      await _citaService.procesarSolicitudesPendientes();
      final solicitudes = await _citaService.buscarCitas(idEstado: 'pendiente');
      if (!mounted) return;
      setState(() {
        _solicitudes = solicitudes;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudieron cargar las solicitudes: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _aceptar(CitaModel cita) async {
    final rolTexto = widget.usuario.idRol == 'camillero' ? 'camillero' : 'secretaria';
    final idUsuarioPaciente = await _pacienteService.obtenerIdUsuarioPorPaciente(cita.idPaciente);
    await _citaService.cambiarEstadoCita(
      idCita: cita.uid,
      nuevoEstado: 'confirmada',
      idUsuario: widget.usuario.uid,
      motivoCambio: 'Solicitud confirmada por $rolTexto',
      notificarAUsuarioId: idUsuarioPaciente,
      tituloNotificacion: 'Cita confirmada',
      mensajeNotificacion: 'Su cita con Dr. ${cita.nombreMedico} ha sido confirmada para el ${_formatFecha(cita.fechaHoraInicio)}.',
      gestionadaPorId: widget.usuario.uid,
      gestionadaPorNombre: '${widget.usuario.nombre} ${widget.usuario.apellido}',
      gestionDetalle: 'Aceptada por $rolTexto',
    );
    _cargar();
  }

  Future<void> _rechazar(CitaModel cita) async {
    final motivoController = TextEditingController();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar Solicitud'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paciente: ${cita.nombrePaciente}'),
            Text('Fecha: ${_formatFecha(cita.fechaHoraInicio)}'),
            const SizedBox(height: 16),
            TextField(
              controller: motivoController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Motivo del rechazo',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final rolTexto = widget.usuario.idRol == 'camillero' ? 'camillero' : 'secretaria';
    final motivo = motivoController.text.trim().isEmpty ? 'Rechazada por $rolTexto' : motivoController.text.trim();

    final idUsuarioPaciente = await _pacienteService.obtenerIdUsuarioPorPaciente(cita.idPaciente);
    await _citaService.cambiarEstadoCita(
      idCita: cita.uid,
      nuevoEstado: 'cancelada',
      idUsuario: widget.usuario.uid,
      motivoCambio: motivo,
      notificarAUsuarioId: idUsuarioPaciente,
      tituloNotificacion: 'Solicitud rechazada',
      mensajeNotificacion: 'Su solicitud de cita fue rechazada: $motivo',
      gestionadaPorId: widget.usuario.uid,
      gestionadaPorNombre: '${widget.usuario.nombre} ${widget.usuario.apellido}',
      gestionDetalle: 'Rechazada por $rolTexto',
    );
    _cargar();
  }

  String _formatFecha(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secretariaBar,
        foregroundColor: Colors.white,
        title: Text('Solicitudes Pendientes (${_solicitudes.length})'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _solicitudes.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay solicitudes pendientes', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargar,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _solicitudes.length,
                    itemBuilder: (context, index) {
                      final cita = _solicitudes[index];
                      return CitaCard(
                        cita: cita,
                        trailing: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                              onPressed: () => _aceptar(cita),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Aceptar'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                              onPressed: () => _rechazar(cita),
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('Rechazar'),
                            ),
                          ],
                        ),
                        mostrarGestion: true,
                      );
                    },
                  ),
                ),
    );
  }
}
