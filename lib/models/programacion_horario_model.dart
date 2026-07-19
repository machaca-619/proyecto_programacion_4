import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class ProgramacionHorarioModel {
  final String uid;
  final String descripcion;
  final bool estado;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String idHorario;
  final String idSecretaria;

  ProgramacionHorarioModel({
    required this.uid,
    required this.descripcion,
    required this.estado,
    required this.fechaInicio,
    required this.fechaFin,
    required this.idHorario,
    required this.idSecretaria,
  });

  factory ProgramacionHorarioModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ProgramacionHorarioModel(
      uid: documentId,
      descripcion: data['descripcion'] ?? '',
      estado: data['estado'] ?? true,
      fechaInicio: data['fecha_inicio'] is firestore.Timestamp
          ? (data['fecha_inicio'] as firestore.Timestamp).toDate()
          : DateTime.now(),
      fechaFin: data['fecha_fin'] is firestore.Timestamp
          ? (data['fecha_fin'] as firestore.Timestamp).toDate()
          : DateTime.now(),
      idHorario: data['id_horario'] ?? '',
      idSecretaria: data['id_secretaria'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'descripcion': descripcion,
      'estado': estado,
      'fecha_inicio': firestore.Timestamp.fromDate(fechaInicio),
      'fecha_fin': firestore.Timestamp.fromDate(fechaFin),
      'id_horario': idHorario,
      'id_secretaria': idSecretaria,
    };
  }
}
