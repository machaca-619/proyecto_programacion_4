import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class TrazabilidadCitaModel {
  final String uid;
  final String idCita;
  final String idUsuario;
  final String estadoAnterior;
  final String estadoNuevo;
  final String motivoCambio;
  final DateTime fechaCambio;

  TrazabilidadCitaModel({
    required this.uid,
    required this.idCita,
    required this.idUsuario,
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.motivoCambio,
    required this.fechaCambio,
  });

  factory TrazabilidadCitaModel.fromMap(Map<String, dynamic> data, String documentId) {
    return TrazabilidadCitaModel(
      uid: documentId,
      idCita: data['id_cita'] ?? '',
      idUsuario: data['id_usuario'] ?? '',
      estadoAnterior: data['estado_anterior'] ?? '',
      estadoNuevo: data['estado_nuevo'] ?? '',
      motivoCambio: data['motivo_cambio'] ?? '',
      fechaCambio: data['fecha_cambio'] is firestore.Timestamp
          ? (data['fecha_cambio'] as firestore.Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_cita': idCita,
      'id_usuario': idUsuario,
      'estado_anterior': estadoAnterior,
      'estado_nuevo': estadoNuevo,
      'motivo_cambio': motivoCambio,
      'fecha_cambio': firestore.Timestamp.fromDate(fechaCambio),
    };
  }
}
