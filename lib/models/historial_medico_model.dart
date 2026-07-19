import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class HistorialMedicoModel {
  final String uid;
  final String idPaciente;
  final String idUsuario;
  final DateTime creadoEn;
  final DateTime? actualizadoEn;

  HistorialMedicoModel({
    required this.uid,
    required this.idPaciente,
    required this.idUsuario,
    required this.creadoEn,
    this.actualizadoEn,
  });

  factory HistorialMedicoModel.fromMap(Map<String, dynamic> data, String documentId) {
    return HistorialMedicoModel(
      uid: documentId,
      idPaciente: data['id_paciente'] ?? '',
      idUsuario: data['id_usuario'] ?? '',
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
      actualizadoEn: FirestoreUtils.parseTimestampNullable(data['actualizado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_paciente': idPaciente,
      'id_usuario': idUsuario,
      'creado_en': fs.Timestamp.fromDate(creadoEn),
      'actualizado_en': actualizadoEn != null ? fs.Timestamp.fromDate(actualizadoEn!) : null,
    };
  }
}
