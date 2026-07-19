import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import '../models/usuario_model.dart';
import 'paciente_service.dart';
import 'historial_service.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<UsuarioModel?> loginUsuario(String email, String password) async {
    try {
      QuerySnapshot query = await _firestore
          .collection('usuarios')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      final doc = query.docs.first;
      final data = doc.data() as Map<String, dynamic>;

      final passwordHash = data['password_hash'] ?? '';
      if (passwordHash.isEmpty || passwordHash != hashPassword(password)) {
        return null;
      }

      if (data['estado_cuenta'] == false) {
        return null;
      }

      return UsuarioModel.fromMap(data, doc.id);
    } catch (e) {
      debugPrint("Error en el login: $e");
      return null;
    }
  }

  Future<String?> registrarUsuario(String nombre, String apellido, String email, String telefono, String password) async {
    try {
      QuerySnapshot existente = await _firestore
          .collection('usuarios')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (existente.docs.isNotEmpty) {
        return 'El correo ya está registrado.';
      }

      final usuarioRef = await _firestore.collection('usuarios').add({
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'telefono': telefono,
        'password_hash': hashPassword(password),
        'id_rol': 'paciente',
        'estado_cuenta': true,
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      });

      final pacienteService = PacienteService();
      final pacienteId = await pacienteService.crearPaciente(usuarioRef.id);

      final historialService = HistorialService();
      await historialService.crearHistorialVacio(pacienteId, usuarioRef.id);

      return null;
    } catch (e) {
      debugPrint("Error al registrar usuario: $e");
      return 'Ocurrió un error al registrar. Intente de nuevo.';
    }
  }

  Future<List<String>> obtenerPermisosDelRol(String idRol) async {
    try {
      final results = await Future.wait([
        _firestore.collection('detalle_permiso_rol').where('id_rol', isEqualTo: idRol).get(),
        _firestore.collection('permisos').get(),
      ]);

      final detalles = results[0];
      final todosPermisos = results[1];

      final mapaPermisos = {
        for (var doc in todosPermisos.docs)
          doc.id: (doc.data()['nombre'] as String?) ?? ''
      };

      return detalles.docs
          .map((doc) => (doc['id_permiso'] as String?) ?? '')
          .where((id) => id.isNotEmpty && mapaPermisos.containsKey(id))
          .map((id) => mapaPermisos[id]!)
          .toList()
          .cast<String>();
    } catch (e) {
      debugPrint("Error al obtener permisos: $e");
      return [];
    }
  }
}
