import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/cita_model.dart';
import '../../models/usuario_model.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/cita_card.dart';

class CitasDelDiaScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const CitasDelDiaScreen({super.key, required this.usuario});

  @override
  State<CitasDelDiaScreen> createState() => _CitasDelDiaScreenState();
}

class _CitasDelDiaScreenState extends State<CitasDelDiaScreen> {
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();
  DateTime _fechaSeleccionada = DateTime.now();
  List<CitaModel> _citas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    await _citaService.procesarSolicitudesPendientes();
    final citas = await _citaService.obtenerCitasPorFecha(_fechaSeleccionada);
    if (!mounted) return;
    setState(() {
      _citas = citas;
      _cargando = false;
    });
  }

  void _cambiarDia(int delta) {
    _fechaSeleccionada = _fechaSeleccionada.add(Duration(days: delta));
    _cargar();
  }

  String _formatFecha(DateTime d) {
    const dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    const meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${dias[d.weekday - 1]} ${d.day} ${meses[d.month - 1]} ${d.year}';
  }

  Future<void> _cancelarCita(CitaModel cita) async {
    final motivoController = TextEditingController();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar cita'),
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
                labelText: 'Motivo de cancelación',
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
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final rolTexto = widget.usuario.idRol == 'camillero' ? 'camillero' : 'secretaria';
    final motivo = motivoController.text.trim().isEmpty ? 'Cancelada por $rolTexto' : motivoController.text.trim();
    final idUsuarioPaciente = await _pacienteService.obtenerIdUsuarioPorPaciente(cita.idPaciente);

    await _citaService.cambiarEstadoCita(
      idCita: cita.uid,
      nuevoEstado: 'cancelada',
      idUsuario: widget.usuario.uid,
      motivoCambio: motivo,
      notificarAUsuarioId: idUsuarioPaciente,
      tituloNotificacion: 'Cita cancelada',
      mensajeNotificacion: 'Su cita con Dr. ${cita.nombreMedico} fue cancelada por $rolTexto: $motivo',
      gestionadaPorId: widget.usuario.uid,
      gestionadaPorNombre: '${widget.usuario.nombre} ${widget.usuario.apellido}',
      gestionDetalle: 'Cancelada por $rolTexto',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cita cancelada correctamente'), backgroundColor: Colors.orange),
    );
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secretariaBar,
        foregroundColor: Colors.white,
        title: const Text('Citas del Día'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _cambiarDia(-1),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _fechaSeleccionada,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => _fechaSeleccionada = picked);
                      _cargar();
                    }
                  },
                  child: Text(
                    _formatFecha(_fechaSeleccionada),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.secretariaBar),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _cambiarDia(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _citas.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_available, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No hay citas para este día', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargar,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _citas.length,
                          itemBuilder: (context, index) {
                            final cita = _citas[index];
                            Widget? trailing;
                            if (cita.idEstado == 'pendiente') {
                              trailing = Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Pendiente de confirmación automática',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
                                ),
                              );
                            }
                            if (cita.idEstado != 'cancelada' && cita.idEstado != 'completada' && cita.idEstado != 'no_asistio') {
                              trailing = Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (trailing != null) ...[
                                    trailing,
                                    const SizedBox(width: 8),
                                  ],
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                    onPressed: () => _cancelarCita(cita),
                                    icon: const Icon(Icons.cancel, size: 18),
                                    label: const Text('Cancelar'),
                                  ),
                                ],
                              );
                            }
                            return CitaCard(cita: cita, trailing: trailing, mostrarGestion: true);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
