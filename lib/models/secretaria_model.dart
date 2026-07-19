import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class SecretariaModel {
  final String uid;
  final String areaAsignada;
  final String idUsuario;
  final DateTime creadoEn;

  SecretariaModel({
    required this.uid,
    required this.areaAsignada,
    required this.idUsuario,
    required this.creadoEn,
  });

  factory SecretariaModel.fromMap(Map<String, dynamic> data, String documentId) {
    return SecretariaModel(
      uid: documentId,
      areaAsignada: data['area_asignada'] ?? '',
      idUsuario: data['id_usuario'] ?? '',
      creadoEn: data['creado_en'] is firestore.Timestamp
          ? (data['creado_en'] as firestore.Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'area_asignada': areaAsignada,
      'id_usuario': idUsuario,
      'creado_en': firestore.Timestamp.fromDate(creadoEn),
    };
  }
}
