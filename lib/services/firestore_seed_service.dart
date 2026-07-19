import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSeedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> inicializar() async {
    await _seedRoles();
    await _seedPermisos();
    await _seedDetallePermisoRol();
    await Future.wait([
      _seedEstadoCita(),
      _seedEspecialidades(),
    ]);
    await _ensureNuevosPermisos();
  }

  Future<void> _seedRoles() async {
    final coleccion = _firestore.collection('roles');

    final roles = {
      'administrador': {
        'nombre': 'Administrador',
        'descripcion': 'Acceso total al sistema, gestión de usuarios, roles y configuración',
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      },
      'medico': {
        'nombre': 'Médico',
        'descripcion': 'Atención de pacientes, consultas y recetas',
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      },
      'secretaria': {
        'nombre': 'Secretaria',
        'descripcion': 'Gestión de citas y registro de pacientes',
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      },
      'paciente': {
        'nombre': 'Paciente',
        'descripcion': 'Consulta de citas, historial y recetas propias',
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      },
    };

    for (var entry in roles.entries) {
      final doc = await coleccion.doc(entry.key).get();
      if (!doc.exists) {
        await coleccion.doc(entry.key).set(entry.value);
      }
    }
  }

  Future<void> _seedPermisos() async {
    final coleccion = _firestore.collection('permisos');
    final snapshot = await coleccion.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final permisos = {
      'gestionar_usuarios': {'nombre': 'Gestionar usuarios', 'codigo_accion': 100, 'creado_en': FieldValue.serverTimestamp()},
      'gestionar_roles': {'nombre': 'Gestionar roles', 'codigo_accion': 101, 'creado_en': FieldValue.serverTimestamp()},
      'gestionar_medicos': {'nombre': 'Gestionar médicos', 'codigo_accion': 102, 'creado_en': FieldValue.serverTimestamp()},
      'gestionar_especialidades': {'nombre': 'Gestionar especialidades', 'codigo_accion': 103, 'creado_en': FieldValue.serverTimestamp()},
      'ver_reportes': {'nombre': 'Ver reportes', 'codigo_accion': 104, 'creado_en': FieldValue.serverTimestamp()},
      'agendar_citas': {'nombre': 'Agendar citas', 'codigo_accion': 200, 'creado_en': FieldValue.serverTimestamp()},
      'cancelar_citas': {'nombre': 'Cancelar citas', 'codigo_accion': 201, 'creado_en': FieldValue.serverTimestamp()},
      'registrar_pacientes': {'nombre': 'Registrar pacientes', 'codigo_accion': 202, 'creado_en': FieldValue.serverTimestamp()},
      'ver_historial_clinico': {'nombre': 'Ver historial clínico', 'codigo_accion': 300, 'creado_en': FieldValue.serverTimestamp()},
      'registrar_consulta': {'nombre': 'Registrar consulta', 'codigo_accion': 301, 'creado_en': FieldValue.serverTimestamp()},
      'generar_recetas': {'nombre': 'Generar recetas', 'codigo_accion': 302, 'creado_en': FieldValue.serverTimestamp()},
      'ver_mis_citas': {'nombre': 'Ver mis citas', 'codigo_accion': 400, 'creado_en': FieldValue.serverTimestamp()},
      'ver_mi_historial': {'nombre': 'Ver mi historial', 'codigo_accion': 401, 'creado_en': FieldValue.serverTimestamp()},
      'ver_mis_recetas': {'nombre': 'Ver mis recetas', 'codigo_accion': 402, 'creado_en': FieldValue.serverTimestamp()},
    };

    final batch = _firestore.batch();
    for (var entry in permisos.entries) {
      batch.set(coleccion.doc(entry.key), entry.value);
    }
    await batch.commit();
  }

  Future<void> _seedDetallePermisoRol() async {
    final coleccion = _firestore.collection('detalle_permiso_rol');
    final snapshot = await coleccion.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final asignaciones = [
      // Administrador: acceso total
      {'id_rol': 'administrador', 'id_permiso': 'gestionar_usuarios'},
      {'id_rol': 'administrador', 'id_permiso': 'gestionar_roles'},
      {'id_rol': 'administrador', 'id_permiso': 'gestionar_medicos'},
      {'id_rol': 'administrador', 'id_permiso': 'gestionar_especialidades'},
      {'id_rol': 'administrador', 'id_permiso': 'ver_reportes'},
      {'id_rol': 'administrador', 'id_permiso': 'agendar_citas'},
      {'id_rol': 'administrador', 'id_permiso': 'cancelar_citas'},
      {'id_rol': 'administrador', 'id_permiso': 'registrar_pacientes'},
      {'id_rol': 'administrador', 'id_permiso': 'ver_historial_clinico'},
      // Médico
      {'id_rol': 'medico', 'id_permiso': 'ver_historial_clinico'},
      {'id_rol': 'medico', 'id_permiso': 'registrar_consulta'},
      {'id_rol': 'medico', 'id_permiso': 'generar_recetas'},
      {'id_rol': 'medico', 'id_permiso': 'ver_mis_citas'},
      // Secretaria
      {'id_rol': 'secretaria', 'id_permiso': 'agendar_citas'},
      {'id_rol': 'secretaria', 'id_permiso': 'cancelar_citas'},
      {'id_rol': 'secretaria', 'id_permiso': 'registrar_pacientes'},
      {'id_rol': 'secretaria', 'id_permiso': 'ver_mis_citas'},
      // Paciente
      {'id_rol': 'paciente', 'id_permiso': 'ver_mis_citas'},
      {'id_rol': 'paciente', 'id_permiso': 'ver_mi_historial'},
      {'id_rol': 'paciente', 'id_permiso': 'ver_mis_recetas'},
    ];

    final batch = _firestore.batch();
    for (var asignacion in asignaciones) {
      batch.set(coleccion.doc(), asignacion);
    }
    await batch.commit();
  }

  Future<void> _seedEstadoCita() async {
    final coleccion = _firestore.collection('estado_cita');
    final snapshot = await coleccion.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final estados = {
      'pendiente': {'nombre': 'Pendiente', 'creado_en': FieldValue.serverTimestamp()},
      'confirmada': {'nombre': 'Confirmada', 'creado_en': FieldValue.serverTimestamp()},
      'completada': {'nombre': 'Completada', 'creado_en': FieldValue.serverTimestamp()},
      'cancelada': {'nombre': 'Cancelada', 'creado_en': FieldValue.serverTimestamp()},
      'no_asistio': {'nombre': 'No asistió', 'creado_en': FieldValue.serverTimestamp()},
    };

    final batch = _firestore.batch();
    for (var entry in estados.entries) {
      batch.set(coleccion.doc(entry.key), entry.value);
    }
    await batch.commit();
  }

  Future<void> _seedEspecialidades() async {
    final coleccion = _firestore.collection('especialidades');
    final snapshot = await coleccion.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final especialidades = {
      'medicina_general': {'nombre': 'Medicina General', 'descripcion': 'Atención médica primaria y preventiva', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'pediatria': {'nombre': 'Pediatría', 'descripcion': 'Atención médica para niños y adolescentes', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'cardiologia': {'nombre': 'Cardiología', 'descripcion': 'Diagnóstico y tratamiento de enfermedades del corazón', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'dermatologia': {'nombre': 'Dermatología', 'descripcion': 'Diagnóstico y tratamiento de enfermedades de la piel', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'ginecologia': {'nombre': 'Ginecología', 'descripcion': 'Salud reproductiva femenina', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'traumatologia': {'nombre': 'Traumatología', 'descripcion': 'Lesiones del sistema musculoesquelético', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'oftalmologia': {'nombre': 'Oftalmología', 'descripcion': 'Diagnóstico y tratamiento de enfermedades de los ojos', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
      'neurologia': {'nombre': 'Neurología', 'descripcion': 'Trastornos del sistema nervioso', 'creado_en': FieldValue.serverTimestamp(), 'actualizado_en': FieldValue.serverTimestamp()},
    };

    final batch = _firestore.batch();
    for (var entry in especialidades.entries) {
      batch.set(coleccion.doc(entry.key), entry.value);
    }
    await batch.commit();
  }

  Future<void> _ensureNuevosPermisos() async {
    final permisos = _firestore.collection('permisos');
    final detalles = _firestore.collection('detalle_permiso_rol');

    final nuevosPermisos = {
      'solicitar_citas': {'nombre': 'Solicitar citas', 'codigo_accion': 403, 'creado_en': FieldValue.serverTimestamp()},
      'gestionar_horarios': {'nombre': 'Gestionar horarios', 'codigo_accion': 203, 'creado_en': FieldValue.serverTimestamp()},
    };

    for (var entry in nuevosPermisos.entries) {
      final doc = await permisos.doc(entry.key).get();
      if (!doc.exists) {
        await permisos.doc(entry.key).set(entry.value);
      }
    }

    final nuevosDetalles = [
      {'id_rol': 'paciente', 'id_permiso': 'solicitar_citas'},
      {'id_rol': 'secretaria', 'id_permiso': 'gestionar_horarios'},
      {'id_rol': 'secretaria', 'id_permiso': 'gestionar_especialidades'},
    ];

    for (var detalle in nuevosDetalles) {
      final existe = await detalles
          .where('id_rol', isEqualTo: detalle['id_rol'])
          .where('id_permiso', isEqualTo: detalle['id_permiso'])
          .limit(1)
          .get();
      if (existe.docs.isEmpty) {
        await detalles.add(detalle);
      }
    }
  }
}
