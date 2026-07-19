import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'models/usuario_model.dart';
import 'login_screen.dart';
import 'widgets/menu_opcion_card.dart';
import 'widgets/campana_notificaciones.dart';
import 'screens/medico/agenda_medico_screen.dart';
import 'screens/medico/mis_pacientes_screen.dart';
import 'screens/medico/historial_clinico_screen.dart';
import 'screens/mi_perfil_screen.dart';
import 'screens/secretaria/busqueda_citas_screen.dart';

class HomeMedico extends StatelessWidget {
  final UsuarioModel usuario;
  final List<String> permisos;

  const HomeMedico({super.key, required this.usuario, required this.permisos});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.medicoBar,
        foregroundColor: Colors.white,
        title: const Text('Panel Médico'),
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
              'Mis Herramientas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.medicoBar),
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
                  icono: Icons.calendar_today,
                  titulo: 'Mi Agenda',
                  subtitulo: 'Citas de hoy y semana',
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AgendaMedicoScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.people,
                  titulo: 'Mis Pacientes',
                  subtitulo: 'Ver lista de pacientes',
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MisPacientesScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.medical_information,
                  titulo: 'Historial Clínico',
                  subtitulo: 'Consultar expedientes',
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistorialClinicoScreen(usuario: usuario))),
                ),
                MenuOpcionCard(
                  icono: Icons.search,
                  titulo: 'Buscar Citas',
                  subtitulo: 'Por paciente o fecha',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BusquedaCitasScreen(usuario: usuario, barColor: AppColors.medicoBar))),
                ),
                MenuOpcionCard(
                  icono: Icons.person,
                  titulo: 'Mi Perfil',
                  subtitulo: 'Datos personales',
                  color: Colors.grey.shade700,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MiPerfilScreen(usuario: usuario, barColor: AppColors.medicoBar))),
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
        gradient: const LinearGradient(colors: [AppColors.medicoBar, AppColors.accent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Icon(Icons.medical_services, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dr. ${usuario.nombre}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                const Text('Médico', style: TextStyle(fontSize: 14, color: Colors.white70)),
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
