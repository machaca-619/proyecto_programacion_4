import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'models/usuario_model.dart';
import 'login_screen.dart';
import 'widgets/menu_opcion_card.dart';
import 'widgets/campana_notificaciones.dart';
import 'screens/secretaria/gestionar_horarios_screen.dart';
import 'screens/secretaria/citas_del_dia_screen.dart';
import 'screens/secretaria/registrar_cita_screen.dart';
import 'screens/secretaria/busqueda_citas_screen.dart';
import 'screens/secretaria/gestionar_solicitudes_screen.dart';
import 'screens/mi_perfil_screen.dart';

class HomeSecretaria extends StatelessWidget {
  final UsuarioModel usuario;
  final List<String> permisos;

  const HomeSecretaria({super.key, required this.usuario, required this.permisos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secretariaBar,
        foregroundColor: Colors.white,
        title: const Text('Panel de Secretaría'),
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
              'Gestión de Citas y Pacientes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.secretariaBar),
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
                  icono: Icons.calendar_month,
                  titulo: 'Agendar Cita',
                  subtitulo: 'Programar nueva cita',
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegistrarCitaScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.event_note,
                  titulo: 'Ver Citas',
                  subtitulo: 'Citas del día y semana',
                  color: Colors.orange,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CitasDelDiaScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.schedule,
                  titulo: 'Gestionar Horarios',
                  subtitulo: 'Horarios de médicos',
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GestionarHorariosScreen())),
                ),
                MenuOpcionCard(
                  icono: Icons.search,
                  titulo: 'Buscar Citas',
                  subtitulo: 'Buscar por paciente o fecha',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BusquedaCitasScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.inbox,
                  titulo: 'Solicitudes Pendientes',
                  subtitulo: 'Ver y gestionar solicitudes',
                  color: Colors.purple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GestionarSolicitudesScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.person,
                  titulo: 'Mi Perfil',
                  subtitulo: 'Datos personales',
                  color: Colors.grey.shade700,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MiPerfilScreen(usuario: usuario, barColor: AppColors.secretariaBar))),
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
        gradient: const LinearGradient(colors: [AppColors.secretariaBar, AppColors.accent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Icon(Icons.support_agent, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hola, ${usuario.nombre}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                const Text('Secretaria', style: TextStyle(fontSize: 14, color: Colors.white70)),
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
