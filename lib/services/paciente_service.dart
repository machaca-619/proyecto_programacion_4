import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/paciente_model.dart';

class PacienteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> crearPaciente(String idUsuario) async {
    try {
      final docRef = await _firestore.collection('pacientes').add({
        'contacto_emergencia': '',
        'fecha_nacimiento': null,
        'tipo_sangre': '',
        'id_usuario': idUsuario,
        'creado_en': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      debugPrint('Error al crear paciente: $e');
      return '';
    }
  }

  Future<PacienteModel?> obtenerPacientePorUsuario(String idUsuario) async {
    try {
      final query = await _firestore
          .collection('pacientes')
          .where('id_usuario', isEqualTo: idUsuario)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return PacienteModel.fromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error al obtener paciente: $e');
      return null;
    }
  }

  Future<String?> obtenerIdUsuarioPorPaciente(String idPaciente) async {
    try {
      final doc = await _firestore.collection('pacientes').doc(idPaciente).get();
      if (!doc.exists) return null;
      return doc.data()?['id_usuario'];
    } catch (e) {
      debugPrint('Error al obtener id usuario del paciente: $e');
      return null;
    }
  }

  Future<void> actualizarPaciente(String uid, Map<String, dynamic> datos) async {
    try {
      await _firestore.collection('pacientes').doc(uid).update(datos);
    } catch (e) {
      debugPrint('Error al actualizar paciente: $e');
    }
  }
}
