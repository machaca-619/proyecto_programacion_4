import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/cita_model.dart';
import '../../services/cita_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/cita_card.dart';
import 'cancelar_cita_dialog.dart';

class MisCitasScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const MisCitasScreen({super.key, required this.usuario});

  @override
  State<MisCitasScreen> createState() => _MisCitasScreenState();
}

class _MisCitasScreenState extends State<MisCitasScreen> {
  final CitaService _citaService = CitaService();
  final PacienteService _pacienteService = PacienteService();

  List<CitaModel> _todasCitas = [];
  List<CitaModel> _citasFiltradas = [];
  String _filtroActual = 'todas';
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final paciente = await _pacienteService.obtenerPacientePorUsuario(widget.usuario.uid);
    if (paciente == null) {
      if (!mounted) return;
      setState(() => _cargando = false);
      return;
    }
    final citas = await _citaService.obtenerCitasPorPaciente(paciente.uid);
    if (!mounted) return;
    setState(() {
      _todasCitas = citas;
      _aplicarFiltro();
      _cargando = false;
    });
  }

  void _aplicarFiltro() {
    if (_filtroActual == 'todas') {
      _citasFiltradas = List.from(_todasCitas);
    } else {
      _citasFiltradas = _todasCitas.where((c) => c.idEstado == _filtroActual).toList();
    }
  }

  void _cambiarFiltro(String filtro) {
    setState(() {
      _filtroActual = filtro;
      _aplicarFiltro();
    });
  }

  bool _puedeCancelar(CitaModel cita) {
    return cita.idEstado == 'pendiente';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        title: const Text('Mis Citas'),
      ),
      body: Column(
        children: [
          _buildFiltros(),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _citasFiltradas.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_busy, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No hay citas', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargar,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _citasFiltradas.length,
                          itemBuilder: (context, index) {
                            final cita = _citasFiltradas[index];
                            return CitaCard(
                              cita: cita,
                              trailing: _puedeCancelar(cita)
                                  ? Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () => _mostrarCancelar(cita),
                                        icon: const Icon(Icons.cancel, color: Colors.redAccent, size: 18),
                                        label: const Text('Cancelar', style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltros() {
    final filtros = {
      'todas': 'Todas',
      'pendiente': 'Pendientes',
      'confirmada': 'Confirmadas',
      'completada': 'Completadas',
      'cancelada': 'Canceladas',
      'no_asistio': 'No asistí',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: filtros.entries.map((entry) {
          final activo = _filtroActual == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(entry.value),
              selected: activo,
              selectedColor: AppColors.accent,
              labelStyle: TextStyle(color: activo ? Colors.white : Colors.black),
              onSelected: (_) => _cambiarFiltro(entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _mostrarCancelar(CitaModel cita) async {
    final cancelada = await showDialog<bool>(
      context: context,
      builder: (_) => CancelarCitaDialog(cita: cita, idUsuario: widget.usuario.uid),
    );
    if (cancelada == true) _cargar();
  }
}
