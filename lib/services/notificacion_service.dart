import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notificacion_model.dart';

class NotificacionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> crearNotificacion({
    required String idUsuario,
    String? idCita,
    required String titulo,
    required String mensaje,
    required String tipo,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'id_usuario': idUsuario,
        'id_cita': idCita,
        'titulo': titulo,
        'mensaje': mensaje,
        'tipo': tipo,
        'leido': false,
        'enviada_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al crear notificación: $e');
    }
  }

  Future<void> enviarNotificacionGlobal({
    required String titulo,
    required String mensaje,
    String tipo = 'anuncio_admin',
  }) async {
    try {
      final usuariosQuery = await _firestore.collection('usuarios').get();
      final batch = _firestore.batch();
      final ahora = FieldValue.serverTimestamp();

      for (final usuarioDoc in usuariosQuery.docs) {
        final notifRef = _firestore.collection('notificaciones').doc();
        batch.set(notifRef, {
          'id_usuario': usuarioDoc.id,
          'id_cita': null,
          'titulo': titulo,
          'mensaje': mensaje,
          'tipo': tipo,
          'leido': false,
          'enviada_en': ahora,
        });
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error al enviar notificación global: $e');
    }
  }

  Future<List<NotificacionModel>> obtenerNotificaciones(String idUsuario) async {
    try {
      final query = await _firestore
          .collection('notificaciones')
          .where('id_usuario', isEqualTo: idUsuario)
          .get();
      final notifs = query.docs
          .map((doc) => NotificacionModel.fromMap(doc.data(), doc.id))
          .toList();
      notifs.sort((a, b) => b.enviadaEn.compareTo(a.enviadaEn));
      return notifs;
    } catch (e) {
      debugPrint('Error al obtener notificaciones: $e');
      return [];
    }
  }

  Future<void> marcarComoLeida(String uid) async {
    try {
      await _firestore.collection('notificaciones').doc(uid).update({'leido': true});
    } catch (e) {
      debugPrint('Error al marcar notificación como leída: $e');
    }
  }

  Stream<int> contarNoLeidas(String idUsuario) {
    return _firestore
        .collection('notificaciones')
        .where('id_usuario', isEqualTo: idUsuario)
        .where('leido', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
