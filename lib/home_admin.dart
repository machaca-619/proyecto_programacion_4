import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'models/usuario_model.dart';
import 'login_screen.dart';
import 'widgets/menu_opcion_card.dart';
import 'widgets/campana_notificaciones.dart';
import 'screens/admin/gestionar_especialidades_screen.dart';
import 'screens/admin/gestionar_usuarios_screen.dart';
import 'screens/admin/gestionar_roles_screen.dart';
import 'screens/secretaria/citas_del_dia_screen.dart';
import 'screens/admin/configuracion_citas_screen.dart';
import 'screens/admin/enviar_notificacion_screen.dart';

class HomeAdmin extends StatelessWidget {
  final UsuarioModel usuario;
  final List<String> permisos;

  const HomeAdmin({super.key, required this.usuario, required this.permisos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Panel de Administrador'),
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
              'Gestión del Sistema',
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
                  icono: Icons.people_rounded,
                  titulo: 'Gestionar Usuarios',
                  subtitulo: 'Crear, editar y eliminar usuarios',
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GestionarUsuariosScreen())),
                ),
                MenuOpcionCard(
                  icono: Icons.admin_panel_settings,
                  titulo: 'Gestionar Roles',
                  subtitulo: 'Configurar roles y permisos',
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GestionarRolesScreen())),
                ),
                MenuOpcionCard(
                  icono: Icons.local_hospital,
                  titulo: 'Especialidades',
                  subtitulo: 'Gestionar especialidades',
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GestionarEspecialidadesScreen())),
                ),
                MenuOpcionCard(
                  icono: Icons.timer_outlined,
                  titulo: 'Tiempo de Espera',
                  subtitulo: 'Configurar confirmación automática',
                  color: Colors.orange,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfiguracionCitasScreen())),
                ),
                MenuOpcionCard(
                  icono: Icons.calendar_month,
                  titulo: 'Ver Citas',
                  subtitulo: 'Todas las citas del sistema',
                  color: Colors.green,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CitasDelDiaScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.notifications_active,
                  titulo: 'Enviar Notificación',
                  subtitulo: 'Mensaje a todos los usuarios',
                  color: Colors.red,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EnviarNotificacionScreen())),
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
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenido, ${usuario.nombre}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text('Administrador del Sistema', style: TextStyle(fontSize: 14, color: Colors.white70)),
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
