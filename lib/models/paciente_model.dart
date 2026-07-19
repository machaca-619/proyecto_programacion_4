import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class PacienteModel {
  final String uid;
  final String contactoEmergencia;
  final DateTime? fechaNacimiento;
  final String tipoSangre;
  final String idUsuario;
  final DateTime creadoEn;

  PacienteModel({
    required this.uid,
    required this.contactoEmergencia,
    this.fechaNacimiento,
    required this.tipoSangre,
    required this.idUsuario,
    required this.creadoEn,
  });

  factory PacienteModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PacienteModel(
      uid: documentId,
      contactoEmergencia: data['contacto_emergencia'] ?? '',
      fechaNacimiento: FirestoreUtils.parseTimestampNullable(data['fecha_nacimiento']),
      tipoSangre: data['tipo_sangre'] ?? '',
      idUsuario: data['id_usuario'] ?? '',
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contacto_emergencia': contactoEmergencia,
      'fecha_nacimiento': fechaNacimiento != null ? fs.Timestamp.fromDate(fechaNacimiento!) : null,
      'tipo_sangre': tipoSangre,
      'id_usuario': idUsuario,
      'creado_en': fs.Timestamp.fromDate(creadoEn),
    };
  }
}
