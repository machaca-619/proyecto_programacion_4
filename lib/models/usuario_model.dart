import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class UsuarioModel {
  final String uid;
  final String nombre;
  final String apellido;
  final String email;
  final String telefono;
  final bool estadoCuenta;
  final String idRol;
  final DateTime creadoEn;
  final DateTime? actualizadoEn;

  UsuarioModel({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.estadoCuenta,
    required this.idRol,
    required this.creadoEn,
    this.actualizadoEn,
  });

  factory UsuarioModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UsuarioModel(
      uid: documentId,
      nombre: data['nombre'] ?? '',
      apellido: data['apellido'] ?? '',
      email: data['email'] ?? data['correo'] ?? '',
      telefono: data['telefono'] ?? '',
      estadoCuenta: data['estado_cuenta'] ?? true,
      idRol: (data['id_rol'] ?? '').toString(),
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
      actualizadoEn: FirestoreUtils.parseTimestampNullable(data['actualizado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'estado_cuenta': estadoCuenta,
      'id_rol': idRol,
      'creado_en': fs.Timestamp.fromDate(creadoEn),
      'actualizado_en': actualizadoEn != null ? fs.Timestamp.fromDate(actualizadoEn!) : null,
    };
  }
}
