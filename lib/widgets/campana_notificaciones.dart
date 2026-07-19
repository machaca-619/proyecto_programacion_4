import 'package:flutter/material.dart';
import '../screens/notificaciones_screen.dart';
import '../services/notificacion_service.dart';

class CampanaNotificaciones extends StatelessWidget {
  final String idUsuario;

  const CampanaNotificaciones({super.key, required this.idUsuario});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: NotificacionService().contarNoLeidas(idUsuario),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return IconButton(
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count', style: const TextStyle(fontSize: 10)),
            child: const Icon(Icons.notifications),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NotificacionesScreen(idUsuario: idUsuario)),
            );
          },
        );
      },
    );
  }
}
