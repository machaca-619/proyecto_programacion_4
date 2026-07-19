import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/cita_model.dart';
import '../../models/usuario_model.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/cita_card.dart';

class BusquedaCitasScreen extends StatefulWidget {
  final UsuarioModel usuario;
  final Color barColor;
  const BusquedaCitasScreen({super.key, required this.usuario, this.barColor = AppColors.secretariaBar});

  @override
  State<BusquedaCitasScreen> createState() => _BusquedaCitasScreenState();
}

class _BusquedaCitasScreenState extends State<BusquedaCitasScreen> {
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();
  final _nombreController = TextEditingController();

  DateTime? _fechaFiltro;
  String? _estadoFiltro;
  List<CitaModel> _resultados = [];
  bool _cargando = false;
  bool _buscado = false;

  final _estados = {
    '': 'Todos',
    'pendiente': 'Pendiente',
    'confirmada': 'Confirmada',
    'completada': 'Completada',
    'cancelada': 'Cancelada',
    'no_asistio': 'No asistió',
  };

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    setState(() {
      _cargando = true;
      _buscado = true;
    });

    final resultados = await _citaService.buscarCitas(
      nombrePaciente: _nombreController.text.trim().isEmpty ? null : _nombreController.text.trim(),
      fecha: _fechaFiltro,
      idEstado: (_estadoFiltro == null || _estadoFiltro!.isEmpty) ? null : _estadoFiltro,
    );

    if (!mounted) return;
    setState(() {
      _resultados = resultados;
      _cargando = false;
    });
  }

  void _limpiar() {
    setState(() {
      _nombreController.clear();
      _fechaFiltro = null;
      _estadoFiltro = null;
      _resultados = [];
      _buscado = false;
    });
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
            Text('Fecha: ${cita.fechaHoraInicio.day}/${cita.fechaHoraInicio.month}/${cita.fechaHoraInicio.year} ${cita.fechaHoraInicio.hour}:${cita.fechaHoraInicio.minute.toString().padLeft(2, '0')}'),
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

    final motivo = motivoController.text.trim().isEmpty ? 'Cancelada por secretaría' : motivoController.text.trim();
    final idUsuarioPaciente = await _pacienteService.obtenerIdUsuarioPorPaciente(cita.idPaciente);

    final rolTexto = widget.usuario.idRol == 'camillero' ? 'camillero' : 'secretaria';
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
    _buscar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: widget.barColor,
        foregroundColor: Colors.white,
        title: const Text('Buscar Citas'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _nombreController,
                  decoration: InputDecoration(
                    labelText: 'Nombre del paciente',
                    prefixIcon: const Icon(Icons.person_search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onSubmitted: (_) => _buscar(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _fechaFiltro ?? DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) setState(() => _fechaFiltro = picked);
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Fecha',
                            prefixIcon: const Icon(Icons.calendar_today, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            suffixIcon: _fechaFiltro != null
                                ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => _fechaFiltro = null))
                                : null,
                          ),
                          child: Text(
                            _fechaFiltro != null
                                ? '${_fechaFiltro!.day}/${_fechaFiltro!.month}/${_fechaFiltro!.year}'
                                : 'Todas',
                            style: TextStyle(color: _fechaFiltro != null ? Colors.black : Colors.grey),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _estadoFiltro ?? '',
                        decoration: InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _estados.entries.map((e) {
                          return DropdownMenuItem(value: e.key, child: Text(e.value));
                        }).toList(),
                        onChanged: (val) => setState(() => _estadoFiltro = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.barColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _cargando ? null : _buscar,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : !_buscado
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('Use los filtros para buscar citas', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ],
                        ),
                      )
                    : _resultados.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 64, color: Colors.grey),
                                SizedBox(height: 12),
                                Text('No se encontraron citas', style: TextStyle(color: Colors.grey, fontSize: 16)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _resultados.length,
                            itemBuilder: (context, index) {
                              final cita = _resultados[index];
                              Widget? trailing;
                              if (cita.idEstado != 'cancelada' && cita.idEstado != 'completada' && cita.idEstado != 'no_asistio') {
                                trailing = ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                  onPressed: () => _cancelarCita(cita),
                                  icon: const Icon(Icons.cancel, size: 18),
                                  label: const Text('Cancelar'),
                                );
                              }
                              return CitaCard(cita: cita, trailing: trailing, mostrarGestion: true);
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
