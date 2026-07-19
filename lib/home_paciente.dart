import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'models/usuario_model.dart';
import 'login_screen.dart';
import 'widgets/menu_opcion_card.dart';
import 'widgets/campana_notificaciones.dart';
import 'screens/paciente/solicitar_cita_screen.dart';
import 'screens/paciente/mis_citas_screen.dart';
import 'screens/paciente/mi_historial_screen.dart';
import 'screens/mi_perfil_screen.dart';

class HomePaciente extends StatelessWidget {
  final UsuarioModel usuario;
  final List<String> permisos;

  const HomePaciente({super.key, required this.usuario, required this.permisos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        title: const Text('Mi Portal de Salud'),
        actions: [
          CampanaNotificaciones(idUsuario: usuario.uid),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _cerrarSesion(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBienvenida(),
            const SizedBox(height: 24),
            const Text(
              'Mis Opciones',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                MenuOpcionCard(
                  icono: Icons.add_circle_outline,
                  titulo: 'Solicitar Cita',
                  subtitulo: 'Nueva cita médica',
                  color: AppColors.accent,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SolicitarCitaScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.calendar_today,
                  titulo: 'Mis Citas',
                  subtitulo: 'Ver citas programadas',
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MisCitasScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.history,
                  titulo: 'Mi Historial',
                  subtitulo: 'Historial de consultas',
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MiHistorialScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.person,
                  titulo: 'Mi Perfil',
                  subtitulo: 'Datos personales',
                  color: Colors.grey.shade700,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MiPerfilScreen(usuario: usuario, barColor: AppColors.accent))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBienvenida() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.accent, AppColors.primary]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hola, ${usuario.nombre}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                const Text('Paciente', style: TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _cerrarSesion(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
