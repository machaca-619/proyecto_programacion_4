import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class NotificacionModel {
  final String uid;
  final String titulo;
  final String mensaje;
  final String tipo;
  final bool leido;
  final DateTime enviadaEn;
  final String? idCita;
  final String idUsuario;

  NotificacionModel({
    required this.uid,
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    required this.leido,
    required this.enviadaEn,
    this.idCita,
    required this.idUsuario,
  });

  factory NotificacionModel.fromMap(Map<String, dynamic> data, String documentId) {
    return NotificacionModel(
      uid: documentId,
      titulo: data['titulo'] ?? '',
      mensaje: data['mensaje'] ?? '',
      tipo: data['tipo'] ?? '',
      leido: data['leido'] ?? false,
      enviadaEn: FirestoreUtils.parseTimestamp(data['enviada_en']),
      idCita: data['id_cita'],
      idUsuario: data['id_usuario'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'mensaje': mensaje,
      'tipo': tipo,
      'leido': leido,
      'enviada_en': fs.Timestamp.fromDate(enviadaEn),
      'id_cita': idCita,
      'id_usuario': idUsuario,
    };
  }
}
