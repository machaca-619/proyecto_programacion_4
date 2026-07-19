import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/especialidad_model.dart';
import '../../models/medico_model.dart';
import '../../services/especialidad_service.dart';
import '../../services/medico_service.dart';
import '../../services/horario_service.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';

class RegistrarCitaScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const RegistrarCitaScreen({super.key, required this.usuario});

  @override
  State<RegistrarCitaScreen> createState() => _RegistrarCitaScreenState();
}

class _RegistrarCitaScreenState extends State<RegistrarCitaScreen> {
  final EspecialidadService _especialidadService = EspecialidadService();
  final MedicoService _medicoService = MedicoService();
  final HorarioService _horarioService = HorarioService();
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();

  final _busquedaController = TextEditingController();

  int _pasoActual = 0;
  bool _cargando = false;

  List<Map<String, dynamic>> _resultadosPacientes = [];
  Map<String, dynamic>? _pacienteSeleccionado;

  List<EspecialidadModel> _especialidades = [];
  EspecialidadModel? _especialidadSeleccionada;

  List<MedicoModel> _medicos = [];
  Map<String, String> _nombresMedicos = {};
  MedicoModel? _medicoSeleccionado;

  DateTime? _fechaSeleccionada;
  List<String> _horasDisponibles = [];
  String? _horaSeleccionada;
  String? _reservaTemporalId;
  Timer? _temporizadorInactividad;

  final _motivoController = TextEditingController();

  @override
  void dispose() {
    _detenerTemporizadorInactividad();
    if (_reservaTemporalId != null) {
      _horarioService.cancelarReservaHorario(_reservaTemporalId!);
    }
    _busquedaController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  Future<void> _buscarPacientes() async {
    final termino = _busquedaController.text.trim();
    if (termino.isEmpty) return;

    setState(() => _cargando = true);
    final query = await FirebaseFirestore.instance
        .collection('usuarios')
        .where('id_rol', isEqualTo: 'paciente')
        .get();

    final busqueda = termino.toLowerCase();
    final resultados = query.docs.where((doc) {
      final data = doc.data();
      final nombre = '${data['nombre'] ?? ''} ${data['apellido'] ?? ''}'.toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      return nombre.contains(busqueda) || email.contains(busqueda);
    }).map((doc) => {'uid': doc.id, ...doc.data()}).toList();

    if (!mounted) return;
    setState(() {
      _resultadosPacientes = resultados;
      _cargando = false;
    });
  }

  Future<void> _cargarEspecialidades() async {
    setState(() => _cargando = true);
    final esp = await _especialidadService.obtenerEspecialidades();
    if (!mounted) return;
    setState(() {
      _especialidades = esp;
      _cargando = false;
    });
  }

  Future<void> _cargarMedicos() async {
    if (_especialidadSeleccionada == null) return;
    setState(() => _cargando = true);
    final medicos = await _medicoService.obtenerMedicosPorEspecialidad(_especialidadSeleccionada!.uid);
    final nombres = await _medicoService.obtenerNombresMedicos(medicos);
    if (!mounted) return;
    setState(() {
      _medicos = medicos;
      _nombresMedicos = nombres;
      _cargando = false;
    });
  }

  Future<void> _cargarHoras() async {
    if (_medicoSeleccionado == null || _fechaSeleccionada == null) return;
    setState(() => _cargando = true);
    final horas = await _horarioService.obtenerHorasDisponibles(_medicoSeleccionado!.uid, _fechaSeleccionada!);
    if (!mounted) return;
    setState(() {
      _horasDisponibles = horas;
      _horaSeleccionada = null;
      _cargando = false;
    });
  }

  Future<void> _cancelarReservaTemporal() async {
    if (_reservaTemporalId == null || _reservaTemporalId!.isEmpty) return;
    _detenerTemporizadorInactividad();
    await _horarioService.cancelarReservaHorario(_reservaTemporalId!);
    if (!mounted) return;
    setState(() => _reservaTemporalId = null);
  }

  Future<void> _registrarActividad() async {
    return;
  }

  void _detenerTemporizadorInactividad() {
    _temporizadorInactividad?.cancel();
    _temporizadorInactividad = null;
  }

  Future<void> _crearReservaTemporal({required String hora}) async {
    if (_medicoSeleccionado == null || _fechaSeleccionada == null) return;
    if (_reservaTemporalId != null && _reservaTemporalId!.isNotEmpty) {
      await _cancelarReservaTemporal();
    }

    final partes = hora.split(':');
    final inicio = DateTime(_fechaSeleccionada!.year, _fechaSeleccionada!.month, _fechaSeleccionada!.day, int.parse(partes[0]), int.parse(partes[1]));
    final fin = inicio.add(const Duration(minutes: 30));

    final reservaId = await _horarioService.crearReservaHorario(
      idMedico: _medicoSeleccionado!.uid,
      idPaciente: _pacienteSeleccionado?['uid'] ?? '',
      idUsuario: widget.usuario.uid,
      fechaHoraInicio: inicio,
      fechaHoraFin: fin,
    );

    if (!mounted) return;
    if (reservaId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ese horario ya fue reservado por otro paciente. Elija otro.'), backgroundColor: Colors.orange),
      );
      setState(() => _horaSeleccionada = null);
      return;
    }

    setState(() {
      _horaSeleccionada = hora;
      _reservaTemporalId = reservaId;
    });
  }

  Future<void> _registrarCita() async {
    if (_pacienteSeleccionado == null || _horaSeleccionada == null || _medicoSeleccionado == null || _fechaSeleccionada == null) return;
    if (_reservaTemporalId != null) {
      await _cancelarReservaTemporal();
    }

    setState(() => _cargando = true);

    final paciente = await _pacienteService.obtenerPacientePorUsuario(_pacienteSeleccionado!['uid']);
    if (paciente == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: perfil de paciente no encontrado'), backgroundColor: Colors.redAccent),
      );
      setState(() => _cargando = false);
      return;
    }

    final partes = _horaSeleccionada!.split(':');
    final inicio = DateTime(_fechaSeleccionada!.year, _fechaSeleccionada!.month, _fechaSeleccionada!.day, int.parse(partes[0]), int.parse(partes[1]));
    final fin = inicio.add(const Duration(minutes: 30));

    final nombrePaciente = '${_pacienteSeleccionado!['nombre']} ${_pacienteSeleccionado!['apellido']}';
    final nombreMedico = _nombresMedicos[_medicoSeleccionado!.uid] ?? '';

    await _citaService.crearCita(
      fechaHoraInicio: inicio,
      fechaHoraFin: fin,
      motivoConsulta: _motivoController.text.trim(),
      idPaciente: paciente.uid,
      idMedico: _medicoSeleccionado!.uid,
      idEspecialidad: _especialidadSeleccionada!.uid,
      idEstado: 'pendiente',
      nombrePaciente: nombrePaciente,
      nombreMedico: nombreMedico,
      idUsuarioCreador: widget.usuario.uid,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cita registrada exitosamente'), backgroundColor: AppColors.accent),
    );
    Navigator.pop(context, true);
  }

  Future<void> _siguiente() async {
    await _registrarActividad();
    switch (_pasoActual) {
      case 0:
        if (_pacienteSeleccionado == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione un paciente')));
          return;
        }
        _cargarEspecialidades();
        setState(() => _pasoActual = 1);
        break;
      case 1:
        if (_especialidadSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una especialidad')));
          return;
        }
        _cargarMedicos();
        setState(() => _pasoActual = 2);
        break;
      case 2:
        if (_medicoSeleccionado == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione un médico')));
          return;
        }
        setState(() => _pasoActual = 3);
        break;
      case 3:
        if (_fechaSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una fecha')));
          return;
        }
        await _cargarHoras();
        setState(() => _pasoActual = 4);
        break;
      case 4:
        if (_horaSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una hora')));
          return;
        }
        await _crearReservaTemporal(hora: _horaSeleccionada!);
        if (_reservaTemporalId == null) {
          return;
        }
        setState(() => _pasoActual = 5);
        break;
      case 5:
        if (_motivoController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrese el motivo de la consulta')));
          return;
        }
        await _registrarCita();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secretariaBar,
        foregroundColor: Colors.white,
        title: const Text('Registrar Cita'),
      ),
      body: Stepper(
          currentStep: _pasoActual,
          onStepContinue: _siguiente,
          onStepCancel: _pasoActual > 0
              ? () async {
                  await _cancelarReservaTemporal();
                  if (!mounted) return;
                  setState(() => _pasoActual--);
                }
              : null,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: _cargando ? null : details.onStepContinue,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secretariaBar, foregroundColor: Colors.white),
                  child: Text(_pasoActual == 5 ? 'Registrar Cita' : 'Siguiente'),
                ),
                if (_pasoActual > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(onPressed: details.onStepCancel, child: const Text('Atrás')),
                ],
              ],
            ),
          );
        },
          steps: [
          Step(
            title: const Text('Paciente'),
            isActive: _pasoActual >= 0,
            state: _pasoActual > 0 ? StepState.complete : StepState.indexed,
            content: _buildPasoPaciente(),
          ),
          Step(
            title: const Text('Especialidad'),
            isActive: _pasoActual >= 1,
            state: _pasoActual > 1 ? StepState.complete : StepState.indexed,
            content: _buildPasoEspecialidad(),
          ),
          Step(
            title: const Text('Médico'),
            isActive: _pasoActual >= 2,
            state: _pasoActual > 2 ? StepState.complete : StepState.indexed,
            content: _buildPasoMedico(),
          ),
          Step(
            title: const Text('Fecha'),
            isActive: _pasoActual >= 3,
            state: _pasoActual > 3 ? StepState.complete : StepState.indexed,
            content: _buildPasoFecha(),
          ),
          Step(
            title: const Text('Hora'),
            isActive: _pasoActual >= 4,
            state: _pasoActual > 4 ? StepState.complete : StepState.indexed,
            content: _buildPasoHora(),
          ),
          Step(
            title: const Text('Motivo'),
            isActive: _pasoActual >= 5,
            content: _buildPasoMotivo(),
          ),
          ],
      ),
    );
  }

  Widget _buildPasoPaciente() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _busquedaController,
                decoration: InputDecoration(
                  labelText: 'Buscar paciente por nombre o email',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _buscarPacientes(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.search, color: AppColors.secretariaBar),
              onPressed: _buscarPacientes,
            ),
          ],
        ),
        if (_cargando) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
        ..._resultadosPacientes.map((p) {
          final seleccionado = _pacienteSeleccionado?['uid'] == p['uid'];
          return Card(
            color: seleccionado ? AppColors.secretariaBar.withValues(alpha: 0.1) : null,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text('${p['nombre']} ${p['apellido']}'),
              subtitle: Text(p['email'] ?? ''),
              trailing: seleccionado ? const Icon(Icons.check_circle, color: AppColors.secretariaBar) : null,
              onTap: () async {
                await _registrarActividad();
                setState(() => _pacienteSeleccionado = p);
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPasoEspecialidad() {
    if (_cargando && _especialidades.isEmpty) return const Center(child: CircularProgressIndicator());
    return Column(
      children: _especialidades.map((esp) {
        final sel = _especialidadSeleccionada?.uid == esp.uid;
        return Card(
          color: sel ? AppColors.secretariaBar.withValues(alpha: 0.1) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: sel ? const BorderSide(color: AppColors.secretariaBar, width: 2) : BorderSide.none,
          ),
          child: ListTile(
            title: Text(esp.nombre),
            subtitle: Text(esp.descripcion, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: sel ? const Icon(Icons.check_circle, color: AppColors.secretariaBar) : null,
            onTap: () async {
              await _registrarActividad();
              setState(() => _especialidadSeleccionada = esp);
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPasoMedico() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_medicos.isEmpty) return const Text('No hay médicos para esta especialidad.', style: TextStyle(color: Colors.grey));
    return Column(
      children: _medicos.map((m) {
        final nombre = _nombresMedicos[m.uid] ?? 'Sin nombre';
        final sel = _medicoSeleccionado?.uid == m.uid;
        return Card(
          color: sel ? AppColors.secretariaBar.withValues(alpha: 0.1) : null,
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.medical_services)),
            title: Text('Dr. $nombre'),
            trailing: sel ? const Icon(Icons.check_circle, color: AppColors.secretariaBar) : null,
            onTap: () async {
              await _registrarActividad();
              setState(() => _medicoSeleccionado = m);
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPasoFecha() {
    return CalendarDatePicker(
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      onDateChanged: (date) async {
        await _registrarActividad();
        setState(() {
          _fechaSeleccionada = date;
          _horaSeleccionada = null;
          _horasDisponibles = [];
        });
      },
    );
  }

  Widget _buildPasoHora() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_horasDisponibles.isEmpty) return const Text('No hay horarios disponibles para esta fecha.', style: TextStyle(color: Colors.grey));
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _horasDisponibles.map((hora) {
        final sel = _horaSeleccionada == hora;
        return ChoiceChip(
          label: Text(hora),
          selected: sel,
          selectedColor: AppColors.secretariaBar,
          labelStyle: TextStyle(color: sel ? Colors.white : Colors.black),
          onSelected: (_) async {
            await _crearReservaTemporal(hora: hora);
            await _registrarActividad();
          },
        );
      }).toList(),
    );
  }

  Widget _buildPasoMotivo() {
    return TextFormField(
      controller: _motivoController,
      onChanged: (_) => _registrarActividad(),
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Motivo de la consulta',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
