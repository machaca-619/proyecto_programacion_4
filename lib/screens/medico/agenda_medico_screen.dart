import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/cita_model.dart';
import '../../services/cita_service.dart';
import '../../services/medico_service.dart';
import '../../widgets/cita_card.dart';
import '../../widgets/estado_chip.dart';
import 'marcar_cita_completada_screen.dart';

class AgendaMedicoScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const AgendaMedicoScreen({super.key, required this.usuario});

  @override
  State<AgendaMedicoScreen> createState() => _AgendaMedicoScreenState();
}

class _AgendaMedicoScreenState extends State<AgendaMedicoScreen> with SingleTickerProviderStateMixin {
  final CitaService _citaService = CitaService();
  final MedicoService _medicoService = MedicoService();

  late TabController _tabController;
  String? _idMedico;
  List<CitaModel> _citasHoy = [];
  Map<String, List<CitaModel>> _citasSemana = {};
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cargar();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);

    final medico = await _medicoService.obtenerMedicoPorUsuario(widget.usuario.uid);
    if (medico == null) {
      if (!mounted) return;
      setState(() => _cargando = false);
      return;
    }
    _idMedico = medico.uid;

    final hoy = DateTime.now();
    final citasHoy = await _citaService.obtenerCitasPorMedico(medico.uid, fecha: hoy);

    final Map<String, List<CitaModel>> semana = {};
    final lunes = hoy.subtract(Duration(days: hoy.weekday - 1));
    for (int i = 0; i < 7; i++) {
      final dia = lunes.add(Duration(days: i));
      final citas = await _citaService.obtenerCitasPorMedico(medico.uid, fecha: dia);
      if (citas.isNotEmpty) {
        semana[_formatDia(dia)] = citas;
      }
    }

    if (!mounted) return;
    setState(() {
      _citasHoy = citasHoy;
      _citasSemana = semana;
      _cargando = false;
    });
  }

  String _formatDia(DateTime d) {
    const dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return '${dias[d.weekday - 1]} ${d.day}/${d.month}';
  }

  bool _puedeCompletar(CitaModel cita) {
    final hoy = DateTime.now();
    final esHoyODespues = !cita.fechaHoraInicio.isBefore(DateTime(hoy.year, hoy.month, hoy.day, 0, 0, 0));
    return esHoyODespues && cita.idEstado == 'confirmada';
  }

  void _abrirCompletar(CitaModel cita) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MarcarCitaCompletadaScreen(cita: cita, usuario: widget.usuario),
      ),
    );
    if (resultado == true) _cargar();
  }

  Future<void> _marcarNoAsistio(CitaModel cita) async {
    await _citaService.cambiarEstadoCita(
      idCita: cita.uid,
      nuevoEstado: 'no_asistio',
      idUsuario: widget.usuario.uid,
      motivoCambio: 'Paciente no asistió',
    );
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.medicoBar,
        foregroundColor: Colors.white,
        title: const Text('Mi Agenda'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Hoy'),
            Tab(text: 'Esta Semana'),
          ],
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _idMedico == null
              ? const Center(child: Text('No se encontró perfil de médico', style: TextStyle(color: Colors.grey)))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildVistaHoy(),
                    _buildVistaSemana(),
                  ],
                ),
    );
  }

  Widget _buildVistaHoy() {
    if (_citasHoy.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No hay citas para hoy', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _citasHoy.length,
        itemBuilder: (context, index) {
          final cita = _citasHoy[index];
          return CitaCard(
            cita: cita,
            trailing: _puedeCompletar(cita)
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.medicoBar, foregroundColor: Colors.white),
                        onPressed: () => _abrirCompletar(cita),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Atender'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => _marcarNoAsistio(cita),
                        child: const Text('No asistió', style: TextStyle(color: Colors.grey)),
                      ),
                    ],
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildVistaSemana() {
    if (_citasSemana.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.date_range, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No hay citas esta semana', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: _citasSemana.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  entry.key,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.medicoBar),
                ),
              ),
              ...entry.value.map((cita) => _buildCitaSemanaCard(cita)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCitaSemanaCard(CitaModel cita) {
    final hora = '${cita.fechaHoraInicio.hour.toString().padLeft(2, '0')}:${cita.fechaHoraInicio.minute.toString().padLeft(2, '0')}';
    final puedeCom = _puedeCompletar(cita);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: puedeCom ? () => _abrirCompletar(cita) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.medicoBar.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(hora, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.medicoBar)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cita.nombrePaciente, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        if (cita.motivoConsulta.isNotEmpty)
                          Text(cita.motivoConsulta, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  EstadoChip(estado: cita.idEstado),
                ],
              ),
              if (puedeCom) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.medicoBar,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _abrirCompletar(cita),
                      icon: const Icon(Icons.edit_note, size: 18),
                      label: const Text('Atender y registrar historial'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _marcarNoAsistio(cita),
                      child: const Text('No asistió', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
