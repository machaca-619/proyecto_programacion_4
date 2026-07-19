import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/configuracion_sistema_service.dart';

class ConfiguracionCitasScreen extends StatefulWidget {
  const ConfiguracionCitasScreen({super.key});

  @override
  State<ConfiguracionCitasScreen> createState() => _ConfiguracionCitasScreenState();
}

class _ConfiguracionCitasScreenState extends State<ConfiguracionCitasScreen> {
  final ConfiguracionSistemaService _configuracionService = ConfiguracionSistemaService();
  final TextEditingController _controller = TextEditingController();
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final minutos = await _configuracionService.obtenerTiempoEsperaMinutos();
    if (!mounted) return;
    setState(() {
      _controller.text = minutos.toString();
      _cargando = false;
    });
  }

  Future<void> _guardar() async {
    final minutos = int.tryParse(_controller.text.trim());
    if (minutos == null || minutos <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrese un valor válido en minutos')));
      return;
    }

    await _configuracionService.actualizarTiempoEsperaMinutos(minutos);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiempo de espera actualizado')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de citas'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiempo de espera para confirmar citas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Después de este tiempo, el sistema aceptará la primera solicitud y rechazará las demás para el mismo horario.'),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutos',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _guardar,
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar configuración'),
                  ),
                ],
              ),
            ),
    );
  }
}
