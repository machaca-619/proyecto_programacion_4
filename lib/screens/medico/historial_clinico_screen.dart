import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/entrada_historial_model.dart';
import '../../services/historial_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/entrada_historial_card.dart';
import '../../widgets/busqueda_paciente_widget.dart';

class HistorialClinicoScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const HistorialClinicoScreen({super.key, required this.usuario});

  @override
  State<HistorialClinicoScreen> createState() => _HistorialClinicoScreenState();
}

class _HistorialClinicoScreenState extends State<HistorialClinicoScreen> {
  final HistorialService _historialService = HistorialService();
  final PacienteService _pacienteService = PacienteService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _pacienteSeleccionado;
  List<EntradaHistorialModel> _entradas = [];
  Map<String, String> _nombresMedicos = {};
  bool _cargandoHistorial = false;
  bool _sinPerfil = false;

  Future<void> _cargarHistorial(Map<String, dynamic> pacienteData) async {
    setState(() {
      _pacienteSeleccionado = pacienteData;
      _cargandoHistorial = true;
      _sinPerfil = false;
    });

    final paciente = await _pacienteService.obtenerPacientePorUsuario(pacienteData['uid']);
    if (paciente == null) {
      if (!mounted) return;
      setState(() {
        _entradas = [];
        _sinPerfil = true;
        _cargandoHistorial = false;
      });
      return;
    }

    final historial = await _historialService.obtenerHistorialPorPaciente(paciente.uid);
    if (historial == null) {
      if (!mounted) return;
      setState(() {
        _entradas = [];
        _cargandoHistorial = false;
      });
      return;
    }

    final entradas = await _historialService.obtenerEntradas(historial.uid);

    final nombres = <String, String>{};
    for (var entrada in entradas) {
      if (entrada.idMedico.isNotEmpty && !nombres.containsKey(entrada.idMedico)) {
        final medicoDoc = await _firestore.collection('medicos').doc(entrada.idMedico).get();
        if (medicoDoc.exists) {
          final idUsuarioMedico = medicoDoc.data()?['id_usuario'] ?? '';
          final usuarioDoc = await _firestore.collection('usuarios').doc(idUsuarioMedico).get();
          if (usuarioDoc.exists) {
            final data = usuarioDoc.data()!;
            nombres[entrada.idMedico] = '${data['nombre']} ${data['apellido']}';
          }
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _entradas = entradas;
      _nombresMedicos = nombres;
      _cargandoHistorial = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.medicoBar,
        foregroundColor: Colors.white,
        title: const Text('Historial Clínico'),
      ),
      body: Column(
        children: [
          if (_pacienteSeleccionado == null) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: BusquedaPacienteWidget(
                color: AppColors.medicoBar,
                onSeleccionado: _cargarHistorial,
              ),
            ),
            const Expanded(
              child: EmptyStateWidget(
                icon: Icons.medical_information,
                mensaje: 'Busque un paciente para ver su expediente',
              ),
            ),
          ] else ...[
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.medicoBar.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.medicoBar.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: AppColors.medicoBar),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${_pacienteSeleccionado!['nombre']} ${_pacienteSeleccionado!['apellido']}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _pacienteSeleccionado = null;
                      _entradas = [];
                      _nombresMedicos = {};
                    }),
                    child: const Text('Cambiar'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _cargandoHistorial
                  ? const Center(child: CircularProgressIndicator())
                  : _sinPerfil
                      ? const EmptyStateWidget(
                          icon: Icons.person_off_outlined,
                          mensaje: 'Este paciente no tiene perfil en el sistema',
                        )
                      : _entradas.isEmpty
                          ? const EmptyStateWidget(
                              icon: Icons.history,
                              mensaje: 'Sin consultas previas registradas',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _entradas.length,
                              itemBuilder: (context, index) {
                                final e = _entradas[index];
                                return EntradaHistorialCard(
                                  entrada: e,
                                  nombreMedico: _nombresMedicos[e.idMedico] ?? 'Desconocido',
                                  accentColor: AppColors.medicoBar,
                                );
                              },
                            ),
            ),
          ],
        ],
      ),
    );
  }
}
