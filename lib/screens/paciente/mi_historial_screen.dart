import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../models/entrada_historial_model.dart';
import '../../services/historial_service.dart';
import '../../services/paciente_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/entrada_historial_card.dart';

class MiHistorialScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const MiHistorialScreen({super.key, required this.usuario});

  @override
  State<MiHistorialScreen> createState() => _MiHistorialScreenState();
}

class _MiHistorialScreenState extends State<MiHistorialScreen> {
  final HistorialService _historialService = HistorialService();
  final PacienteService _pacienteService = PacienteService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<EntradaHistorialModel> _entradas = [];
  Map<String, String> _nombresMedicos = {};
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

    final historial = await _historialService.obtenerHistorialPorPaciente(paciente.uid);
    if (historial == null) {
      if (!mounted) return;
      setState(() => _cargando = false);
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
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        title: const Text('Mi Historial Médico'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _entradas.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.history,
                  mensaje: 'No tiene entradas en su historial',
                  submensaje: 'Se agregarán después de cada consulta',
                )
              : RefreshIndicator(
                  onRefresh: _cargar,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _entradas.length,
                    itemBuilder: (context, index) {
                      final e = _entradas[index];
                      return EntradaHistorialCard(
                        entrada: e,
                        nombreMedico: _nombresMedicos[e.idMedico] ?? 'Desconocido',
                        accentColor: AppColors.accent,
                      );
                    },
                  ),
                ),
    );
  }
}
