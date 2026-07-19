import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrazabilidadService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> registrarCambioEstado({
    required String idCita,
    required String idUsuario,
    required String estadoAnterior,
    required String estadoNuevo,
    required String motivoCambio,
  }) async {
    try {
      await _firestore.collection('trazabilidad_citas').add({
        'id_cita': idCita,
        'id_usuario': idUsuario,
        'estado_anterior': estadoAnterior,
        'estado_nuevo': estadoNuevo,
        'motivo_cambio': motivoCambio,
        'fecha_cambio': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error al registrar trazabilidad: $e');
    }
  }
}
