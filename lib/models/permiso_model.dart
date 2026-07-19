import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class PermisoModel {
  final String uid;
  final String nombre;
  final int codigoAccion;
  final DateTime creadoEn;

  PermisoModel({
    required this.uid,
    required this.nombre,
    required this.codigoAccion,
    required this.creadoEn,
  });

  factory PermisoModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PermisoModel(
      uid: documentId,
      nombre: data['nombre'] ?? '',
      codigoAccion: data['codigo_accion'] ?? 0,
      creadoEn: data['creado_en'] is firestore.Timestamp
          ? (data['creado_en'] as firestore.Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'codigo_accion': codigoAccion,
      'creado_en': firestore.Timestamp.fromDate(creadoEn),
    };
  }
}
