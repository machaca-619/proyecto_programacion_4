import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../services/medico_service.dart';
import '../../utils/app_date_utils.dart';
import '../../widgets/empty_state_widget.dart';

class MisPacientesScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const MisPacientesScreen({super.key, required this.usuario});

  @override
  State<MisPacientesScreen> createState() => _MisPacientesScreenState();
}

class _MisPacientesScreenState extends State<MisPacientesScreen> {
  final MedicoService _medicoService = MedicoService();

  List<Map<String, dynamic>> _pacientes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);

    final medico = await _medicoService.obtenerMedicoPorUsuario(widget.usuario.uid);
    if (medico == null) {
      if (!mounted) return;
      setState(() => _cargando = false);
      return;
    }

    final pacientes = await _medicoService.obtenerPacientesDelMedico(medico.uid);
    if (!mounted) return;
    setState(() {
      _pacientes = pacientes;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.medicoBar,
        foregroundColor: Colors.white,
        title: const Text('Mis Pacientes'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _pacientes.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.people_outline,
                  mensaje: 'No tiene pacientes atendidos aún',
                )
              : RefreshIndicator(
                  onRefresh: _cargar,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pacientes.length,
                    itemBuilder: (context, index) {
                      final p = _pacientes[index];
                      final ultima = p['ultimaCita'] as DateTime;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.medicoBar.withValues(alpha: 0.1),
                            child: const Icon(Icons.person, color: AppColors.medicoBar),
                          ),
                          title: Text(p['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['email'], style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text('${p['totalCitas']} citas', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text('Última: ${AppDateUtils.formatFecha(ultima)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.phone, color: AppColors.medicoBar),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Tel: ${p['telefono']}')),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
