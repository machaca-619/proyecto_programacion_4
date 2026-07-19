import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../utils/firestore_utils.dart';

class CitaModel {
  final String uid;
  final DateTime fechaHoraInicio;
  final DateTime fechaHoraFin;
  final String motivoConsulta;
  final String idPaciente;
  final String idMedico;
  final String idEspecialidad;
  final String idEstado;
  final String nombrePaciente;
  final String nombreMedico;
  final String? resultadoConsulta;
  final String? gestionadaPorId;
  final String? gestionadaPorNombre;
  final String? gestionDetalle;
  final DateTime creadoEn;
  final DateTime? actualizadoEn;

  CitaModel({
    required this.uid,
    required this.fechaHoraInicio,
    required this.fechaHoraFin,
    required this.motivoConsulta,
    required this.idPaciente,
    required this.idMedico,
    required this.idEspecialidad,
    required this.idEstado,
    required this.nombrePaciente,
    required this.nombreMedico,
    this.resultadoConsulta,
    this.gestionadaPorId,
    this.gestionadaPorNombre,
    this.gestionDetalle,
    required this.creadoEn,
    this.actualizadoEn,
  });

  factory CitaModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CitaModel(
      uid: documentId,
      fechaHoraInicio: FirestoreUtils.parseTimestamp(data['fecha_hora_inicio']),
      fechaHoraFin: FirestoreUtils.parseTimestamp(data['fecha_hora_fin']),
      motivoConsulta: data['motivo_consulta'] ?? '',
      idPaciente: data['id_paciente'] ?? '',
      idMedico: data['id_medico'] ?? '',
      idEspecialidad: data['id_especialidad'] ?? '',
      idEstado: data['id_estado'] ?? '',
      nombrePaciente: data['nombre_paciente'] ?? '',
      nombreMedico: data['nombre_medico'] ?? '',
      resultadoConsulta: data['resultado_consulta'],
      gestionadaPorId: data['gestionada_por_id'],
      gestionadaPorNombre: data['gestionada_por_nombre'],
      gestionDetalle: data['gestion_detalle'],
      creadoEn: FirestoreUtils.parseTimestamp(data['creado_en']),
      actualizadoEn: FirestoreUtils.parseTimestampNullable(data['actualizado_en']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fecha_hora_inicio': fs.Timestamp.fromDate(fechaHoraInicio),
      'fecha_hora_fin': fs.Timestamp.fromDate(fechaHoraFin),
      'motivo_consulta': motivoConsulta,
      'id_paciente': idPaciente,
      'id_medico': idMedico,
      'id_especialidad': idEspecialidad,
      'id_estado': idEstado,
      'nombre_paciente': nombrePaciente,
      'nombre_medico': nombreMedico,
      'resultado_consulta': resultadoConsulta,
      'gestionada_por_id': gestionadaPorId,
      'gestionada_por_nombre': gestionadaPorNombre,
      'gestion_detalle': gestionDetalle,
      'creado_en': fs.Timestamp.fromDate(creadoEn),
      'actualizado_en': actualizadoEn != null ? fs.Timestamp.fromDate(actualizadoEn!) : null,
    };
  }
}
