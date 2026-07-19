import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medico_model.dart';
import '../models/usuario_model.dart';
import '../services/cita_service.dart';

class MedicoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<MedicoModel>> obtenerMedicos() async {
    try {
      final query = await _firestore.collection('medicos').get();
      return query.docs.map((doc) => MedicoModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      debugPrint('Error al obtener médicos: $e');
      return [];
    }
  }

  Future<List<MedicoModel>> obtenerMedicosPorEspecialidad(String idEspecialidad) async {
    try {
      final query = await _firestore
          .collection('medicos')
          .where('id_especialidad', isEqualTo: idEspecialidad)
          .get();
      return query.docs.map((doc) => MedicoModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      debugPrint('Error al obtener médicos por especialidad: $e');
      return [];
    }
  }

  Future<MedicoModel?> obtenerMedicoPorUsuario(String idUsuario) async {
    try {
      final query = await _firestore
          .collection('medicos')
          .where('id_usuario', isEqualTo: idUsuario)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return MedicoModel.fromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error al obtener médico por usuario: $e');
      return null;
    }
  }

  Future<String?> obtenerIdUsuarioPorMedico(String idMedico) async {
    try {
      final doc = await _firestore.collection('medicos').doc(idMedico).get();
      if (!doc.exists) return null;
      return doc.data()?['id_usuario'];
    } catch (e) {
      debugPrint('Error al obtener id usuario del médico: $e');
      return null;
    }
  }

  Future<UsuarioModel?> obtenerUsuarioDelMedico(String idUsuario) async {
    try {
      final doc = await _firestore.collection('usuarios').doc(idUsuario).get();
      if (doc.exists) return UsuarioModel.fromMap(doc.data()!, doc.id);
      return null;
    } catch (e) {
      debugPrint('Error al obtener usuario del médico: $e');
      return null;
    }
  }

  Future<Map<String, String>> obtenerNombresMedicos(List<MedicoModel> medicos) async {
    try {
      final futures = medicos.map((m) => obtenerUsuarioDelMedico(m.idUsuario));
      final usuarios = await Future.wait(futures);
      final nombres = <String, String>{};
      for (int i = 0; i < medicos.length; i++) {
        final usuario = usuarios[i];
        if (usuario != null) {
          nombres[medicos[i].uid] = '${usuario.nombre} ${usuario.apellido}';
        }
      }
      return nombres;
    } catch (e) {
      debugPrint('Error al obtener nombres de médicos: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> obtenerPacientesDelMedico(String idMedico) async {
    try {
      final citaService = CitaService();
      final citas = await citaService.obtenerCitasPorMedico(idMedico);

      final pacientesIds = <String>{};
      final pacientes = <Map<String, dynamic>>[];

      for (var cita in citas) {
        if (pacientesIds.contains(cita.idPaciente)) continue;
        pacientesIds.add(cita.idPaciente);

        final pacienteDoc = await _firestore.collection('pacientes').doc(cita.idPaciente).get();
        if (!pacienteDoc.exists) continue;

        final idUsuario = pacienteDoc.data()?['id_usuario'] ?? '';
        final usuarioDoc = await _firestore.collection('usuarios').doc(idUsuario).get();
        if (!usuarioDoc.exists) continue;

        final userData = usuarioDoc.data()!;
        final citasPaciente = citas.where((c) => c.idPaciente == cita.idPaciente).toList();

        pacientes.add({
          'nombre': '${userData['nombre']} ${userData['apellido']}',
          'email': userData['email'] ?? '',
          'telefono': userData['telefono'] ?? '',
          'totalCitas': citasPaciente.length,
          'ultimaCita': citasPaciente.last.fechaHoraInicio,
        });
      }
      return pacientes;
    } catch (e) {
      debugPrint('Error al obtener pacientes del médico: $e');
      return [];
    }
  }
}
