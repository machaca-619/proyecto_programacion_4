import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/notificacion_model.dart';
import '../services/notificacion_service.dart';

class NotificacionesScreen extends StatefulWidget {
  final String idUsuario;
  const NotificacionesScreen({super.key, required this.idUsuario});

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  final NotificacionService _service = NotificacionService();
  List<NotificacionModel> _notificaciones = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final lista = await _service.obtenerNotificaciones(widget.idUsuario);
    if (!mounted) return;
    setState(() {
      _notificaciones = lista;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Notificaciones'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _notificaciones.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay notificaciones', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notificaciones.length,
                  itemBuilder: (context, index) {
                    final n = _notificaciones[index];
                    return Card(
                      color: n.leido ? Colors.white : Colors.blue.shade50,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: Icon(
                          n.leido ? Icons.notifications_none : Icons.notifications_active,
                          color: n.leido ? Colors.grey : AppColors.primary,
                        ),
                        title: Text(n.titulo, style: TextStyle(fontWeight: n.leido ? FontWeight.normal : FontWeight.bold)),
                        subtitle: Text(n.mensaje, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Text(
                          '${n.enviadaEn.day.toString().padLeft(2, '0')}/${n.enviadaEn.month.toString().padLeft(2, '0')}/${n.enviadaEn.year} ${n.enviadaEn.hour.toString().padLeft(2, '0')}:${n.enviadaEn.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        onTap: () async {
                          if (!n.leido) {
                            await _service.marcarComoLeida(n.uid);
                            _cargar();
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
