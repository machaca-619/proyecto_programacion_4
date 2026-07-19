import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/horario_medico_model.dart';
import 'configuracion_sistema_service.dart';

class HorarioService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ConfiguracionSistemaService _configuracion = ConfiguracionSistemaService();

  Future<String> crearHorario({
    required int diaSemana,
    required String horaInicio,
    required String horaFin,
    required String idMedico,
  }) async {
    final docRef = await _firestore.collection('horarios_medico').add({
      'dia_semana': diaSemana,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'estado': true,
      'id_medico': idMedico,
    });
    return docRef.id;
  }

  Future<void> actualizarHorario(String uid, Map<String, dynamic> datos) async {
    await _firestore.collection('horarios_medico').doc(uid).update(datos);
  }

  Future<void> toggleEstado(String uid, bool nuevoEstado) async {
    await _firestore.collection('horarios_medico').doc(uid).update({
      'estado': nuevoEstado,
    });
  }

  Future<void> eliminarHorario(String uid) async {
    await _firestore.collection('horarios_medico').doc(uid).delete();
  }

  Future<List<HorarioMedicoModel>> obtenerHorariosPorMedico(String idMedico) async {
    final query = await _firestore
        .collection('horarios_medico')
        .where('id_medico', isEqualTo: idMedico)
        .get();
    return query.docs
        .map((doc) => HorarioMedicoModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<HorarioMedicoModel>> obtenerHorariosActivos(String idMedico) async {
    final query = await _firestore
        .collection('horarios_medico')
        .where('id_medico', isEqualTo: idMedico)
        .where('estado', isEqualTo: true)
        .get();
    return query.docs
        .map((doc) => HorarioMedicoModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<String?> crearReservaHorario({
    required String idMedico,
    required String idPaciente,
    required String idUsuario,
    required DateTime fechaHoraInicio,
    required DateTime fechaHoraFin,
  }) async {
    final idReserva = _buildReservaId(idMedico, fechaHoraInicio);
    try {
      final creada = await _firestore.runTransaction<bool>((transaction) async {
        final ref = _firestore.collection('reservas_horarios').doc(idReserva);
        final snapshot = await transaction.get(ref);
        if (snapshot.exists) {
          return false;
        }

        transaction.set(ref, {
          'id_medico': idMedico,
          'id_paciente': idPaciente,
          'id_usuario': idUsuario,
          'fecha_hora_inicio': Timestamp.fromDate(fechaHoraInicio),
          'fecha_hora_fin': Timestamp.fromDate(fechaHoraFin),
          'estado': 'activa',
          'creado_en': FieldValue.serverTimestamp(),
        });
        return true;
      });

      return creada ? idReserva : null;
    } catch (e) {
      debugPrint('Error al crear reserva de horario: $e');
      return null;
    }
  }

  Future<void> cancelarReservaHorario(String uid) async {
    await _firestore.collection('reservas_horarios').doc(uid).delete();
  }

  Future<void> expirarReservasVencidas() async {
    try {
      final tiempoEspera = await _configuracion.obtenerTiempoEsperaMinutos();
      final limite = DateTime.now().subtract(Duration(minutes: tiempoEspera));
      final reservas = await _firestore
          .collection('reservas_horarios')
          .where('estado', isEqualTo: 'activa')
          .get();

      for (final reserva in reservas.docs) {
        final data = reserva.data();
        final creadoEn = data['creado_en'];
        if (creadoEn is! Timestamp) continue;
        if (creadoEn.toDate().isAfter(limite)) continue;
        await reserva.reference.delete();
      }
    } catch (e) {
      debugPrint('Error al expirar reservas: $e');
    }
  }

  String _buildReservaId(String idMedico, DateTime fechaHoraInicio) {
    return '${idMedico}_${fechaHoraInicio.year}${fechaHoraInicio.month.toString().padLeft(2, '0')}${fechaHoraInicio.day.toString().padLeft(2, '0')}_${fechaHoraInicio.hour.toString().padLeft(2, '0')}${fechaHoraInicio.minute.toString().padLeft(2, '0')}';
  }

  Future<List<String>> obtenerHorasDisponibles(String idMedico, DateTime fecha) async {
    try {
      final diaSemana = fecha.weekday;

      final horarios = await _firestore
          .collection('horarios_medico')
          .where('id_medico', isEqualTo: idMedico)
          .where('dia_semana', isEqualTo: diaSemana)
          .where('estado', isEqualTo: true)
          .get();

      if (horarios.docs.isEmpty) return [];

      final List<String> slots = [];
      for (var doc in horarios.docs) {
        final data = doc.data();
        final inicio = (data['hora_inicio'] as String?) ?? '';
        final fin = (data['hora_fin'] as String?) ?? '';
        if (inicio.isEmpty || fin.isEmpty) continue;
        slots.addAll(_generarSlots(inicio, fin, 30));
      }

      final inicioDia = DateTime(fecha.year, fecha.month, fecha.day);
      final finDia = inicioDia.add(const Duration(days: 1));

      final citasExistentes = await _firestore
          .collection('citas')
          .where('id_medico', isEqualTo: idMedico)
          .get();

      final horasOcupadas = <String>{};
      for (var cita in citasExistentes.docs) {
        final data = cita.data();
        final estado = data['id_estado'] ?? '';
        if (estado == 'cancelada' || estado == 'no_asistio') continue;
        final ts = data['fecha_hora_inicio'];
        if (ts is! Timestamp) continue;
        final dt = ts.toDate();
        if (dt.isBefore(inicioDia) || !dt.isBefore(finDia)) continue;
        horasOcupadas.add('${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}');
      }

      final reservas = await _firestore
          .collection('reservas_horarios')
          .where('id_medico', isEqualTo: idMedico)
          .where('estado', isEqualTo: 'activa')
          .get();

      for (var reserva in reservas.docs) {
        final data = reserva.data();
        final ts = data['fecha_hora_inicio'];
        if (ts is! Timestamp) continue;
        final dt = ts.toDate();
        if (dt.isBefore(inicioDia) || !dt.isBefore(finDia)) continue;
        horasOcupadas.add('${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}');
      }

      slots.removeWhere((slot) => horasOcupadas.contains(slot));
      return slots;
    } catch (e) {
      debugPrint('Error al obtener horas disponibles: $e');
      return [];
    }
  }

  List<String> _generarSlots(String horaInicio, String horaFin, int intervaloMinutos) {
    final partsInicio = horaInicio.split(':');
    final partsFin = horaFin.split(':');
    var minutos = int.parse(partsInicio[0]) * 60 + int.parse(partsInicio[1]);
    final minutosFin = int.parse(partsFin[0]) * 60 + int.parse(partsFin[1]);

    final List<String> slots = [];
    while (minutos + intervaloMinutos <= minutosFin) {
      final h = (minutos ~/ 60).toString().padLeft(2, '0');
      final m = (minutos % 60).toString().padLeft(2, '0');
      slots.add('$h:$m');
      minutos += intervaloMinutos;
    }
    return slots;
  }

  String nombreDiaSemana(int dia) {
    const dias = {
      1: 'Lunes',
      2: 'Martes',
      3: 'Miércoles',
      4: 'Jueves',
      5: 'Viernes',
      6: 'Sábado',
      7: 'Domingo',
    };
    return dias[dia] ?? '';
  }
}
