import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cita_model.dart';
import 'trazabilidad_service.dart';
import 'notificacion_service.dart';
import 'configuracion_sistema_service.dart';

class CitaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TrazabilidadService _trazabilidad = TrazabilidadService();
  final NotificacionService _notificacion = NotificacionService();
  final ConfiguracionSistemaService _configuracion = ConfiguracionSistemaService();

  Future<String> crearCita({
    required DateTime fechaHoraInicio,
    required DateTime fechaHoraFin,
    required String motivoConsulta,
    required String idPaciente,
    required String idMedico,
    required String idEspecialidad,
    required String idEstado,
    required String nombrePaciente,
    required String nombreMedico,
    required String idUsuarioCreador,
  }) async {
    try {
      final docRef = await _firestore.collection('citas').add({
        'fecha_hora_inicio': Timestamp.fromDate(fechaHoraInicio),
        'fecha_hora_fin': Timestamp.fromDate(fechaHoraFin),
        'motivo_consulta': motivoConsulta,
        'id_paciente': idPaciente,
        'id_medico': idMedico,
        'id_especialidad': idEspecialidad,
        'id_estado': idEstado,
        'nombre_paciente': nombrePaciente,
        'nombre_medico': nombreMedico,
        'resultado_consulta': null,
        'creado_en': FieldValue.serverTimestamp(),
        'actualizado_en': FieldValue.serverTimestamp(),
      });

      await _trazabilidad.registrarCambioEstado(
        idCita: docRef.id,
        idUsuario: idUsuarioCreador,
        estadoAnterior: '',
        estadoNuevo: idEstado,
        motivoCambio: 'Cita creada',
      );

      return docRef.id;
    } catch (e) {
      debugPrint('Error al crear cita: $e');
      return '';
    }
  }

  Future<void> cambiarEstadoCita({
    required String idCita,
    required String nuevoEstado,
    required String idUsuario,
    required String motivoCambio,
    String? notificarAUsuarioId,
    String? tituloNotificacion,
    String? mensajeNotificacion,
    String? gestionadaPorId,
    String? gestionadaPorNombre,
    String? gestionDetalle,
  }) async {
    try {
      final doc = await _firestore.collection('citas').doc(idCita).get();
      if (!doc.exists) return;
      final estadoAnterior = doc.data()?['id_estado'] ?? '';

      final datosActualizacion = <String, dynamic>{
        'id_estado': nuevoEstado,
        'actualizado_en': FieldValue.serverTimestamp(),
      };

      if (gestionadaPorId != null) {
        datosActualizacion['gestionada_por_id'] = gestionadaPorId;
      }
      if (gestionadaPorNombre != null) {
        datosActualizacion['gestionada_por_nombre'] = gestionadaPorNombre;
      }
      if (gestionDetalle != null) {
        datosActualizacion['gestion_detalle'] = gestionDetalle;
      }

      await _firestore.collection('citas').doc(idCita).update(datosActualizacion);

      await _trazabilidad.registrarCambioEstado(
        idCita: idCita,
        idUsuario: idUsuario,
        estadoAnterior: estadoAnterior,
        estadoNuevo: nuevoEstado,
        motivoCambio: motivoCambio,
      );

      if (notificarAUsuarioId != null && tituloNotificacion != null && mensajeNotificacion != null) {
        await _notificacion.crearNotificacion(
          idUsuario: notificarAUsuarioId,
          idCita: idCita,
          titulo: tituloNotificacion,
          mensaje: mensajeNotificacion,
          tipo: 'cambio_estado',
        );
      }
    } catch (e) {
      debugPrint('Error al cambiar estado de cita: $e');
    }
  }

  Future<void> procesarSolicitudesPendientes() async {
    try {
      final tiempoEspera = await _configuracion.obtenerTiempoEsperaMinutos();
      final query = await _firestore
          .collection('citas')
          .where('id_estado', isEqualTo: 'pendiente')
          .get();

      final citas = query.docs.map((doc) => CitaModel.fromMap(doc.data(), doc.id)).toList();
      if (citas.isEmpty) return;

      final grupos = <String, List<CitaModel>>{};
      for (final cita in citas) {
        final clave = '${cita.idMedico}::${cita.fechaHoraInicio.year}-${cita.fechaHoraInicio.month}-${cita.fechaHoraInicio.day}::${cita.fechaHoraInicio.hour}:${cita.fechaHoraInicio.minute}';
        grupos.putIfAbsent(clave, () => <CitaModel>[]).add(cita);
      }

      final ahora = DateTime.now();
      for (final grupo in grupos.values) {
        grupo.sort((a, b) => a.creadoEn.compareTo(b.creadoEn));
        final primera = grupo.first;
        final limite = primera.creadoEn.add(Duration(minutes: tiempoEspera));
        if (ahora.isBefore(limite)) continue;

        for (int i = 0; i < grupo.length; i++) {
          final cita = grupo[i];
          if (i == 0) {
            await cambiarEstadoCita(
              idCita: cita.uid,
              nuevoEstado: 'confirmada',
              idUsuario: 'sistema',
              motivoCambio: 'Confirmada automáticamente por tiempo de espera',
              notificarAUsuarioId: await _obtenerIdUsuarioPorPaciente(cita.idPaciente),
              tituloNotificacion: 'Cita confirmada',
              mensajeNotificacion: 'Su cita con Dr. ${cita.nombreMedico} ha sido confirmada para el ${_formatearFechaHora(cita.fechaHoraInicio)}.',
            );
          } else {
            await cambiarEstadoCita(
              idCita: cita.uid,
              nuevoEstado: 'cancelada',
              idUsuario: 'sistema',
              motivoCambio: 'Rechazada automáticamente porque otra solicitud fue aceptada primero',
              notificarAUsuarioId: await _obtenerIdUsuarioPorPaciente(cita.idPaciente),
              tituloNotificacion: 'Solicitud de cita rechazada',
              mensajeNotificacion: 'Su solicitud de cita fue rechazada automáticamente porque ya había una solicitud anterior aceptada para ese horario el ${_formatearFechaHora(ahora)}.',
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error al procesar solicitudes pendientes: $e');
    }
  }

  String _formatearFechaHora(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year} ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  Future<String?> _obtenerIdUsuarioPorPaciente(String idPaciente) async {
    try {
      final doc = await _firestore.collection('pacientes').doc(idPaciente).get();
      if (!doc.exists) return null;
      return doc.data()?['id_usuario'] as String?;
    } catch (e) {
      return null;
    }
  }

  Future<void> actualizarResultadoConsulta(String idCita, String resultado) async {
    await _firestore.collection('citas').doc(idCita).update({
      'resultado_consulta': resultado,
      'actualizado_en': FieldValue.serverTimestamp(),
    });
  }

  Future<List<CitaModel>> obtenerCitasPorPaciente(String idPaciente) async {
    final query = await _firestore
        .collection('citas')
        .where('id_paciente', isEqualTo: idPaciente)
        .get();
    final citas = query.docs.map((doc) => CitaModel.fromMap(doc.data(), doc.id)).toList();
    citas.sort((a, b) => b.fechaHoraInicio.compareTo(a.fechaHoraInicio));
    return citas;
  }

  Future<List<CitaModel>> obtenerCitasPorMedico(String idMedico, {DateTime? fecha}) async {
    final result = await _firestore
        .collection('citas')
        .where('id_medico', isEqualTo: idMedico)
        .get();

    var citas = result.docs.map((doc) => CitaModel.fromMap(doc.data(), doc.id)).toList();

    if (fecha != null) {
      final inicio = DateTime(fecha.year, fecha.month, fecha.day);
      final fin = inicio.add(const Duration(days: 1));
      citas = citas.where((c) =>
        !c.fechaHoraInicio.isBefore(inicio) && c.fechaHoraInicio.isBefore(fin)
      ).toList();
    }

    citas.sort((a, b) => a.fechaHoraInicio.compareTo(b.fechaHoraInicio));
    return citas;
  }

  Future<List<CitaModel>> obtenerCitasPorFecha(DateTime fecha) async {
    final inicio = DateTime(fecha.year, fecha.month, fecha.day);
    final fin = inicio.add(const Duration(days: 1));

    final query = await _firestore
        .collection('citas')
        .get();

    final citas = query.docs
        .map((doc) => CitaModel.fromMap(doc.data(), doc.id))
        .where((c) => !c.fechaHoraInicio.isBefore(inicio) && c.fechaHoraInicio.isBefore(fin))
        .toList();
    citas.sort((a, b) => a.fechaHoraInicio.compareTo(b.fechaHoraInicio));
    return citas;
  }

  Future<List<CitaModel>> buscarCitas({String? nombrePaciente, DateTime? fecha, String? idEstado}) async {
    final result = await _firestore.collection('citas').get();
    var citas = result.docs.map((doc) => CitaModel.fromMap(doc.data(), doc.id)).toList();

    if (fecha != null) {
      final inicio = DateTime(fecha.year, fecha.month, fecha.day);
      final fin = inicio.add(const Duration(days: 1));
      citas = citas.where((c) =>
        !c.fechaHoraInicio.isBefore(inicio) && c.fechaHoraInicio.isBefore(fin)
      ).toList();
    }

    if (idEstado != null && idEstado.isNotEmpty) {
      citas = citas.where((c) => c.idEstado == idEstado).toList();
    }

    if (nombrePaciente != null && nombrePaciente.isNotEmpty) {
      final busqueda = nombrePaciente.toLowerCase();
      citas = citas.where((c) => c.nombrePaciente.toLowerCase().contains(busqueda)).toList();
    }

    citas.sort((a, b) => a.fechaHoraInicio.compareTo(b.fechaHoraInicio));
    return citas;
  }
}
