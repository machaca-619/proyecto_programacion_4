import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class RolModel {
  final String uid;
  final String nombre;
  final String descripcion;
  final DateTime creadoEn;
  final DateTime? actualizadoEn;

  RolModel({
    required this.uid,
    required this.nombre,
    required this.descripcion,
    required this.creadoEn,
    this.actualizadoEn,
  });

  factory RolModel.fromMap(Map<String, dynamic> data, String documentId) {
    return RolModel(
      uid: documentId,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
      actualizadoEn: FirestoreUtils.parseTimestampNullable(data['actualizado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'creado_en': fs.Timestamp.fromDate(creadoEn),
      'actualizado_en': actualizadoEn != null ? fs.Timestamp.fromDate(actualizadoEn!) : null,
    };
  }
}
