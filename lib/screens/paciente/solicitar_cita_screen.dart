import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/especialidad_model.dart';
import '../../models/medico_model.dart';
import '../../services/especialidad_service.dart';
import '../../services/medico_service.dart';
import '../../services/horario_service.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';
import '../../services/configuracion_sistema_service.dart';
import '../../services/notificacion_service.dart';

class SolicitarCitaScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const SolicitarCitaScreen({super.key, required this.usuario});

  @override
  State<SolicitarCitaScreen> createState() => _SolicitarCitaScreenState();
}

class _SolicitarCitaScreenState extends State<SolicitarCitaScreen> {
  final EspecialidadService _especialidadService = EspecialidadService();
  final MedicoService _medicoService = MedicoService();
  final HorarioService _horarioService = HorarioService();
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();
  final ConfiguracionSistemaService _configuracionService = ConfiguracionSistemaService();
  final NotificacionService _notificacionService = NotificacionService();

  int _pasoActual = 0;
  bool _cargando = false;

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
  int _tiempoEsperaInactividadMinutos = 2;

  final _motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarEspecialidades();
    _horarioService.expirarReservasVencidas();
  }

  @override
  void dispose() {
    _detenerTemporizadorInactividad();
    if (_reservaTemporalId != null) {
      _horarioService.cancelarReservaHorario(_reservaTemporalId!);
    }
    _motivoController.dispose();
    super.dispose();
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
    await _horarioService.expirarReservasVencidas();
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

  Future<void> _iniciarTemporizadorInactividad() async {
    _detenerTemporizadorInactividad();
    final minutos = await _configuracionService.obtenerTiempoEsperaMinutos();
    if (!mounted) return;
    _tiempoEsperaInactividadMinutos = minutos > 0 ? minutos : 2;
    if (_reservaTemporalId == null || _reservaTemporalId!.isEmpty) return;
    _temporizadorInactividad = Timer(Duration(minutes: _tiempoEsperaInactividadMinutos), () async {
      if (!mounted) return;
      await _expirarReservaPorInactividad();
    });
  }

  Future<void> _registrarActividad() async {
    if (_reservaTemporalId == null || _reservaTemporalId!.isEmpty) return;
    await _iniciarTemporizadorInactividad();
  }

  void _detenerTemporizadorInactividad() {
    _temporizadorInactividad?.cancel();
    _temporizadorInactividad = null;
  }

  Future<void> _expirarReservaPorInactividad() async {
    if (_reservaTemporalId == null || _reservaTemporalId!.isEmpty) return;
    await _cancelarReservaTemporal();
    if (!mounted) return;
    await _notificacionService.crearNotificacion(
      idUsuario: widget.usuario.uid,
      idCita: '',
      titulo: 'Reserva cancelada',
      mensaje: 'Tu reserva de horario fue cancelada por tiempo de espera agotado.',
      tipo: 'cambio_estado',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tiempo de espera agotado. Tu reserva fue cancelada.'), backgroundColor: Colors.orange),
    );
    Navigator.pop(context);
  }

  Future<void> _enviarSolicitud() async {
    if (_horaSeleccionada == null || _medicoSeleccionado == null || _fechaSeleccionada == null) return;

    setState(() => _cargando = true);

    final paciente = await _pacienteService.obtenerPacientePorUsuario(widget.usuario.uid);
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

    final nombrePaciente = '${widget.usuario.nombre} ${widget.usuario.apellido}';
    final nombreMedico = _nombresMedicos[_medicoSeleccionado!.uid] ?? '';

    if (_reservaTemporalId != null) {
      await _cancelarReservaTemporal();
    }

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
      const SnackBar(content: Text('Solicitud de cita enviada exitosamente'), backgroundColor: AppColors.accent),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        title: const Text('Solicitar Cita'),
      ),
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _registrarActividad(),
        child: Stepper(
          currentStep: _pasoActual,
        onStepContinue: _siguiente,
        onStepCancel: _pasoActual > 0
            ? () async {
                if (_pasoActual == 4) {
                  await _cancelarReservaTemporal();
                }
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
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
                  child: Text(_pasoActual == 4 ? 'Enviar Solicitud' : 'Siguiente'),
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
            title: const Text('Especialidad'),
            isActive: _pasoActual >= 0,
            state: _pasoActual > 0 ? StepState.complete : StepState.indexed,
            content: _buildPasoEspecialidad(),
          ),
          Step(
            title: const Text('Médico'),
            isActive: _pasoActual >= 1,
            state: _pasoActual > 1 ? StepState.complete : StepState.indexed,
            content: _buildPasoMedico(),
          ),
          Step(
            title: const Text('Fecha'),
            isActive: _pasoActual >= 2,
            state: _pasoActual > 2 ? StepState.complete : StepState.indexed,
            content: _buildPasoFecha(),
          ),
          Step(
            title: const Text('Hora'),
            isActive: _pasoActual >= 3,
            state: _pasoActual > 3 ? StepState.complete : StepState.indexed,
            content: _buildPasoHora(),
          ),
          Step(
            title: const Text('Motivo'),
            isActive: _pasoActual >= 4,
            content: _buildPasoMotivo(),
          ),
          ],
        ),
      ),
    );
  }

  Future<void> _siguiente() async {
    await _registrarActividad();
    switch (_pasoActual) {
      case 0:
        if (_especialidadSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una especialidad')));
          return;
        }
        _cargarMedicos();
        setState(() => _pasoActual = 1);
        break;
      case 1:
        if (_medicoSeleccionado == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione un médico')));
          return;
        }
        setState(() => _pasoActual = 2);
        break;
      case 2:
        if (_fechaSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una fecha')));
          return;
        }
        await _cargarHoras();
        setState(() => _pasoActual = 3);
        break;
      case 3:
        if (_horaSeleccionada == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una hora')));
          return;
        }
        await _crearReservaTemporal(hora: _horaSeleccionada!);
        if (_reservaTemporalId == null) {
          return;
        }
        setState(() => _pasoActual = 4);
        break;
      case 4:
        if (_motivoController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrese el motivo de la consulta')));
          return;
        }
        await _enviarSolicitud();
        break;
    }
  }

  Future<void> _crearReservaTemporal({required String hora}) async {
    if (_medicoSeleccionado == null || _fechaSeleccionada == null) return;
    if (_horaSeleccionada == hora && _reservaTemporalId != null && _reservaTemporalId!.isNotEmpty) {
      return;
    }

    if (_reservaTemporalId != null && _reservaTemporalId!.isNotEmpty) {
      await _cancelarReservaTemporal();
    }

    final partes = hora.split(':');
    final inicio = DateTime(_fechaSeleccionada!.year, _fechaSeleccionada!.month, _fechaSeleccionada!.day, int.parse(partes[0]), int.parse(partes[1]));
    final fin = inicio.add(const Duration(minutes: 30));

    final reservaId = await _horarioService.crearReservaHorario(
      idMedico: _medicoSeleccionado!.uid,
      idPaciente: widget.usuario.uid,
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
      await _cargarHoras();
      setState(() => _horaSeleccionada = null);
      return;
    }

    setState(() {
      _horaSeleccionada = hora;
      _reservaTemporalId = reservaId;
    });
  }

  Widget _buildPasoEspecialidad() {
    if (_cargando && _especialidades.isEmpty) return const Center(child: CircularProgressIndicator());
    return Column(
      children: _especialidades.map((esp) {
        final seleccionada = _especialidadSeleccionada?.uid == esp.uid;
        return Card(
          color: seleccionada ? AppColors.accent.withValues(alpha: 0.1) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: seleccionada ? const BorderSide(color: AppColors.accent, width: 2) : BorderSide.none,
          ),
          child: ListTile(
            title: Text(esp.nombre, style: TextStyle(fontWeight: seleccionada ? FontWeight.bold : FontWeight.normal)),
            subtitle: Text(esp.descripcion, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: seleccionada ? const Icon(Icons.check_circle, color: AppColors.accent) : null,
            onTap: () async {
              await _cancelarReservaTemporal();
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
    if (_medicos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No hay médicos disponibles para esta especialidad.', style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      children: _medicos.map((medico) {
        final nombre = _nombresMedicos[medico.uid] ?? 'Sin nombre';
        final seleccionado = _medicoSeleccionado?.uid == medico.uid;
        return Card(
          color: seleccionado ? AppColors.accent.withValues(alpha: 0.1) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: seleccionado ? const BorderSide(color: AppColors.accent, width: 2) : BorderSide.none,
          ),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.medical_services)),
            title: Text('Dr. $nombre', style: TextStyle(fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal)),
            subtitle: Text('Mat: ${medico.nroMatricula}'),
            trailing: seleccionado ? const Icon(Icons.check_circle, color: AppColors.accent) : null,
            onTap: () async {
              await _cancelarReservaTemporal();
              await _registrarActividad();
              setState(() => _medicoSeleccionado = medico);
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPasoFecha() {
    return Column(
      children: [
        CalendarDatePicker(
          initialDate: DateTime.now().add(const Duration(days: 1)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 90)),
          onDateChanged: (date) async {
            await _cancelarReservaTemporal();
            await _registrarActividad();
            setState(() {
              _fechaSeleccionada = date;
              _horaSeleccionada = null;
              _horasDisponibles = [];
            });
          },
        ),
        if (_fechaSeleccionada != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Fecha seleccionada: ${_fechaSeleccionada!.day}/${_fechaSeleccionada!.month}/${_fechaSeleccionada!.year}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }

  Widget _buildPasoHora() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_horasDisponibles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No hay horarios disponibles para esta fecha. Pruebe con otra fecha.', style: TextStyle(color: Colors.grey)),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _horasDisponibles.map((hora) {
        final seleccionada = _horaSeleccionada == hora;
        return ChoiceChip(
          label: Text(hora),
          selected: seleccionada,
          selectedColor: AppColors.accent,
          labelStyle: TextStyle(color: seleccionada ? Colors.white : Colors.black),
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
        hintText: 'Describa brevemente el motivo de su cita...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
      ),
    );
  }
}
