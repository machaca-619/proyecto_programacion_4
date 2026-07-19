import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/historial_medico_model.dart';
import '../models/entrada_historial_model.dart';

class HistorialService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> crearHistorialVacio(String idPaciente, String idUsuario) async {
    try {
      await _firestore.collection('historial_medico').add({
        'id_paciente': idPaciente,
        'id_usuario': idUsuario,
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al crear historial vacío: $e');
    }
  }

  Future<HistorialMedicoModel?> obtenerHistorialPorPaciente(String idPaciente) async {
    try {
      final query = await _firestore
          .collection('historial_medico')
          .where('id_paciente', isEqualTo: idPaciente)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return HistorialMedicoModel.fromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error al obtener historial: $e');
      return null;
    }
  }

  Future<void> agregarEntrada({
    required String idPaciente,
    required String idCita,
    required String idMedico,
    required String diagnostico,
    required String tratamiento,
    required String notas,
  }) async {
    try {
      var historial = await obtenerHistorialPorPaciente(idPaciente);
      if (historial == null) {
        await crearHistorialVacio(idPaciente, '');
        historial = await obtenerHistorialPorPaciente(idPaciente);
        if (historial == null) return;
      }

      await _firestore.collection('entrada_historial').add({
        'id_historial': historial.uid,
        'id_cita': idCita,
        'id_medico': idMedico,
        'diagnostico': diagnostico,
        'tratamiento': tratamiento,
        'notas': notas,
        'fecha': FieldValue.serverTimestamp(),
        'creado_en': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('historial_medico').doc(historial.uid).update({
        'actualizado_en': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al agregar entrada al historial: $e');
    }
  }

  Future<List<EntradaHistorialModel>> obtenerEntradas(String idHistorial) async {
    try {
      final query = await _firestore
          .collection('entrada_historial')
          .where('id_historial', isEqualTo: idHistorial)
          .get();
      final entradas = query.docs
          .map((doc) => EntradaHistorialModel.fromMap(doc.data(), doc.id))
          .toList();
      entradas.sort((a, b) => b.fecha.compareTo(a.fecha));
      return entradas;
    } catch (e) {
      debugPrint('Error al obtener entradas del historial: $e');
      return [];
    }
  }
}
