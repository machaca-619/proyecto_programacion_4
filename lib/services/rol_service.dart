import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RolService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, String>> obtenerMapaRoles() async {
    try {
      final snap = await _firestore.collection('roles').get();
      return {for (var doc in snap.docs) doc.id: doc.data()['nombre'] ?? doc.id};
    } catch (e) {
      debugPrint('Error al obtener roles: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> obtenerRoles() async {
    try {
      final snap = await _firestore.collection('roles').get();
      return snap.docs.map((doc) => {'uid': doc.id, ...doc.data()}).toList();
    } catch (e) {
      debugPrint('Error al obtener roles: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> obtenerPermisos() async {
    try {
      final snap = await _firestore.collection('permisos').get();
      return snap.docs.map((doc) => {'uid': doc.id, ...doc.data()}).toList();
    } catch (e) {
      debugPrint('Error al obtener permisos: $e');
      return [];
    }
  }

  Future<Map<String, List<String>>> obtenerPermisosDeRoles() async {
    try {
      final snap = await _firestore.collection('detalle_permiso_rol').get();
      final mapa = <String, List<String>>{};
      for (var doc in snap.docs) {
        final idRol = doc.data()['id_rol'] ?? '';
        final idPermiso = doc.data()['id_permiso'] ?? '';
        mapa.putIfAbsent(idRol, () => []).add(idPermiso);
      }
      return mapa;
    } catch (e) {
      debugPrint('Error al obtener permisos de roles: $e');
      return {};
    }
  }

  Future<void> crearRol(String nombre, String descripcion) async {
    try {
      final docId = nombre.toLowerCase().replaceAll(' ', '_');
      await _firestore.collection('roles').doc(docId).set({
        'nombre': nombre,
        'descripcion': descripcion,
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al crear rol: $e');
    }
  }

  Future<void> actualizarRol(String uid, String nombre, String descripcion) async {
    try {
      await _firestore.collection('roles').doc(uid).update({
        'nombre': nombre,
        'descripcion': descripcion,
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al actualizar rol: $e');
    }
  }

  Future<void> guardarPermisosDeRol(String idRol, Set<String> permisos) async {
    try {
      final detallesSnap = await _firestore
          .collection('detalle_permiso_rol')
          .where('id_rol', isEqualTo: idRol)
          .get();

      final batch = _firestore.batch();
      for (var doc in detallesSnap.docs) {
        batch.delete(doc.reference);
      }
      for (var idPermiso in permisos) {
        batch.set(_firestore.collection('detalle_permiso_rol').doc(), {
          'id_rol': idRol,
          'id_permiso': idPermiso,
        });
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error al guardar permisos del rol: $e');
    }
  }
}
