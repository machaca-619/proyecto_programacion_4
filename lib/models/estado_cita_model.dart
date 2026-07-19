import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class EstadoCitaModel {
  final String uid;
  final String nombre;
  final DateTime creadoEn;

  EstadoCitaModel({
    required this.uid,
    required this.nombre,
    required this.creadoEn,
  });

  factory EstadoCitaModel.fromMap(Map<String, dynamic> data, String documentId) {
    return EstadoCitaModel(
      uid: documentId,
      nombre: data['nombre'] ?? '',
      creadoEn: data['creado_en'] is firestore.Timestamp
          ? (data['creado_en'] as firestore.Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'creado_en': firestore.Timestamp.fromDate(creadoEn),
    };
  }
}
