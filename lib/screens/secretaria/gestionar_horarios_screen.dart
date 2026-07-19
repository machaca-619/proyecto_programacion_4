import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/medico_model.dart';
import '../../models/horario_medico_model.dart';
import '../../services/medico_service.dart';
import '../../services/horario_service.dart';

class GestionarHorariosScreen extends StatefulWidget {
  const GestionarHorariosScreen({super.key});

  @override
  State<GestionarHorariosScreen> createState() => _GestionarHorariosScreenState();
}

class _GestionarHorariosScreenState extends State<GestionarHorariosScreen> {
  final MedicoService _medicoService = MedicoService();
  final HorarioService _horarioService = HorarioService();

  List<MedicoModel> _medicos = [];
  Map<String, String> _nombresMedicos = {};
  MedicoModel? _medicoSeleccionado;
  List<HorarioMedicoModel> _horarios = [];
  bool _cargandoMedicos = true;
  bool _cargandoHorarios = false;

  @override
  void initState() {
    super.initState();
    _cargarMedicos();
  }

  Future<void> _cargarMedicos() async {
    final medicos = await _medicoService.obtenerMedicos();
    final nombres = await _medicoService.obtenerNombresMedicos(medicos);
    if (!mounted) return;
    setState(() {
      _medicos = medicos;
      _nombresMedicos = nombres;
      _cargandoMedicos = false;
    });
  }

  Future<void> _cargarHorarios() async {
    if (_medicoSeleccionado == null) return;
    setState(() => _cargandoHorarios = true);
    final horarios = await _horarioService.obtenerHorariosPorMedico(_medicoSeleccionado!.uid);
    horarios.sort((a, b) => a.diaSemana.compareTo(b.diaSemana));
    if (!mounted) return;
    setState(() {
      _horarios = horarios;
      _cargandoHorarios = false;
    });
  }

  void _mostrarDialogoAgregar() {
    int diaSeleccionado = 1;
    TimeOfDay horaInicio = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay horaFin = const TimeOfDay(hour: 12, minute: 0);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Agregar Horario'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: diaSeleccionado,
                    decoration: const InputDecoration(labelText: 'Día de la semana'),
                    items: List.generate(7, (i) {
                      return DropdownMenuItem(
                        value: i + 1,
                        child: Text(_horarioService.nombreDiaSemana(i + 1)),
                      );
                    }),
                    onChanged: (val) => setDialogState(() => diaSeleccionado = val!),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hora inicio'),
                    trailing: Text(
                      '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(context: ctx, initialTime: horaInicio);
                      if (picked != null) setDialogState(() => horaInicio = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hora fin'),
                    trailing: Text(
                      '${horaFin.hour.toString().padLeft(2, '0')}:${horaFin.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(context: ctx, initialTime: horaFin);
                      if (picked != null) setDialogState(() => horaFin = picked);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secretariaBar, foregroundColor: Colors.white),
                  onPressed: () async {
                    final inicioStr = '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}';
                    final finStr = '${horaFin.hour.toString().padLeft(2, '0')}:${horaFin.minute.toString().padLeft(2, '0')}';

                    if (inicioStr.compareTo(finStr) >= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('La hora de inicio debe ser menor a la hora de fin'), backgroundColor: Colors.redAccent),
                      );
                      return;
                    }

                    await _horarioService.crearHorario(
                      diaSemana: diaSeleccionado,
                      horaInicio: inicioStr,
                      horaFin: finStr,
                      idMedico: _medicoSeleccionado!.uid,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    _cargarHorarios();
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarDialogoEditar(HorarioMedicoModel horario) {
    int diaSeleccionado = horario.diaSemana;
    final partesInicio = horario.horaInicio.split(':');
    final partesFin = horario.horaFin.split(':');
    TimeOfDay horaInicio = TimeOfDay(hour: int.parse(partesInicio[0]), minute: int.parse(partesInicio[1]));
    TimeOfDay horaFin = TimeOfDay(hour: int.parse(partesFin[0]), minute: int.parse(partesFin[1]));

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Editar Horario'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: diaSeleccionado,
                    decoration: const InputDecoration(labelText: 'Día de la semana'),
                    items: List.generate(7, (i) {
                      return DropdownMenuItem(
                        value: i + 1,
                        child: Text(_horarioService.nombreDiaSemana(i + 1)),
                      );
                    }),
                    onChanged: (val) => setDialogState(() => diaSeleccionado = val!),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hora inicio'),
                    trailing: Text(
                      '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(context: ctx, initialTime: horaInicio);
                      if (picked != null) setDialogState(() => horaInicio = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hora fin'),
                    trailing: Text(
                      '${horaFin.hour.toString().padLeft(2, '0')}:${horaFin.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(context: ctx, initialTime: horaFin);
                      if (picked != null) setDialogState(() => horaFin = picked);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secretariaBar, foregroundColor: Colors.white),
                  onPressed: () async {
                    final inicioStr = '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}';
                    final finStr = '${horaFin.hour.toString().padLeft(2, '0')}:${horaFin.minute.toString().padLeft(2, '0')}';

                    if (inicioStr.compareTo(finStr) >= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('La hora de inicio debe ser menor a la hora de fin'), backgroundColor: Colors.redAccent),
                      );
                      return;
                    }

                    await _horarioService.actualizarHorario(horario.uid, {
                      'dia_semana': diaSeleccionado,
                      'hora_inicio': inicioStr,
                      'hora_fin': finStr,
                    });
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    _cargarHorarios();
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secretariaBar,
        foregroundColor: Colors.white,
        title: const Text('Gestionar Horarios'),
      ),
      floatingActionButton: _medicoSeleccionado != null
          ? FloatingActionButton(
              backgroundColor: AppColors.secretariaBar,
              foregroundColor: Colors.white,
              onPressed: _mostrarDialogoAgregar,
              child: const Icon(Icons.add),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSelectorMedico(),
            const SizedBox(height: 20),
            Expanded(child: _buildListaHorarios()),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorMedico() {
    if (_cargandoMedicos) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_medicos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.amber),
            SizedBox(width: 12),
            Expanded(child: Text('No hay médicos registrados en el sistema.')),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _medicoSeleccionado?.uid,
      decoration: InputDecoration(
        labelText: 'Seleccionar Médico',
        prefixIcon: Icon(Icons.medical_services, color: AppColors.secretariaBar),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.secretariaBar, width: 2),
        ),
      ),
      items: _medicos.map((medico) {
        final nombre = _nombresMedicos[medico.uid] ?? 'Sin nombre';
        return DropdownMenuItem(value: medico.uid, child: Text('Dr. $nombre'));
      }).toList(),
      onChanged: (val) {
        setState(() {
          _medicoSeleccionado = _medicos.firstWhere((m) => m.uid == val);
        });
        _cargarHorarios();
      },
    );
  }

  Widget _buildListaHorarios() {
    if (_medicoSeleccionado == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Seleccione un médico para ver sus horarios', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    if (_cargandoHorarios) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_horarios.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Este médico no tiene horarios configurados', style: TextStyle(color: Colors.grey, fontSize: 16)),
            SizedBox(height: 4),
            Text('Presione + para agregar uno', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _horarios.length,
      itemBuilder: (context, index) {
        final horario = _horarios[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: horario.estado ? AppColors.accent.withValues(alpha: 0.15) : Colors.grey.shade200,
              child: Icon(
                Icons.calendar_today,
                color: horario.estado ? AppColors.accent : Colors.grey,
              ),
            ),
            title: Text(
              _horarioService.nombreDiaSemana(horario.diaSemana),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${horario.horaInicio} - ${horario.horaFin}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: horario.estado,
                  activeThumbColor: AppColors.accent,
                  onChanged: (val) async {
                    await _horarioService.toggleEstado(horario.uid, val);
                    _cargarHorarios();
                  },
                ),
                IconButton(
                  icon: Icon(Icons.edit, color: AppColors.secretariaBar),
                  onPressed: () => _mostrarDialogoEditar(horario),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () async {
                    final confirmar = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Eliminar horario'),
                        content: Text('¿Eliminar ${_horarioService.nombreDiaSemana(horario.diaSemana)} ${horario.horaInicio}-${horario.horaFin}?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );
                    if (confirmar == true) {
                      await _horarioService.eliminarHorario(horario.uid);
                      _cargarHorarios();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
