import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/especialidad_model.dart';

class EspecialidadService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<EspecialidadModel>> obtenerEspecialidades() async {
    try {
      final query = await _firestore.collection('especialidades').get();
      return query.docs.map((doc) => EspecialidadModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      debugPrint('Error al obtener especialidades: $e');
      return [];
    }
  }

  Future<EspecialidadModel?> obtenerEspecialidad(String uid) async {
    try {
      final doc = await _firestore.collection('especialidades').doc(uid).get();
      if (doc.exists) return EspecialidadModel.fromMap(doc.data()!, doc.id);
      return null;
    } catch (e) {
      debugPrint('Error al obtener especialidad: $e');
      return null;
    }
  }

  Future<void> crearEspecialidad(String nombre, String descripcion) async {
    try {
      await _firestore.collection('especialidades').add({
        'nombre': nombre,
        'descripcion': descripcion,
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al crear especialidad: $e');
    }
  }

  Future<void> actualizarEspecialidad(String uid, String nombre, String descripcion) async {
    try {
      await _firestore.collection('especialidades').doc(uid).update({
        'nombre': nombre,
        'descripcion': descripcion,
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al actualizar especialidad: $e');
    }
  }

  Future<void> eliminarEspecialidad(String uid) async {
    try {
      await _firestore.collection('especialidades').doc(uid).delete();
    } catch (e) {
      debugPrint('Error al eliminar especialidad: $e');
    }
  }
}
