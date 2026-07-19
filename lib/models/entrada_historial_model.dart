import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class EntradaHistorialModel {
  final String uid;
  final String idHistorial;
  final String idCita;
  final String idMedico;
  final String diagnostico;
  final String tratamiento;
  final String notas;
  final DateTime fecha;
  final DateTime creadoEn;

  EntradaHistorialModel({
    required this.uid,
    required this.idHistorial,
    required this.idCita,
    required this.idMedico,
    required this.diagnostico,
    required this.tratamiento,
    required this.notas,
    required this.fecha,
    required this.creadoEn,
  });

  factory EntradaHistorialModel.fromMap(Map<String, dynamic> data, String documentId) {
    return EntradaHistorialModel(
      uid: documentId,
      idHistorial: data['id_historial'] ?? '',
      idCita: data['id_cita'] ?? '',
      idMedico: data['id_medico'] ?? '',
      diagnostico: data['diagnostico'] ?? '',
      tratamiento: data['tratamiento'] ?? '',
      notas: data['notas'] ?? '',
      fecha: FirestoreUtils.parseTimestamp(data['fecha']),
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_historial': idHistorial,
      'id_cita': idCita,
      'id_medico': idMedico,
      'diagnostico': diagnostico,
      'tratamiento': tratamiento,
      'notas': notas,
      'fecha': fs.Timestamp.fromDate(fecha),
      'creado_en': fs.Timestamp.fromDate(creadoEn),
    };
  }
}
