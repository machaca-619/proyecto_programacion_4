class HorarioMedicoModel {
  final String uid;
  final int diaSemana;
  final String horaInicio;
  final String horaFin;
  final bool estado;
  final String idMedico;

  HorarioMedicoModel({
    required this.uid,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFin,
    required this.estado,
    required this.idMedico,
  });

  factory HorarioMedicoModel.fromMap(Map<String, dynamic> data, String documentId) {
    return HorarioMedicoModel(
      uid: documentId,
      diaSemana: data['dia_semana'] ?? 0,
      horaInicio: data['hora_inicio'] ?? '',
      horaFin: data['hora_fin'] ?? '',
      estado: data['estado'] ?? true,
      idMedico: data['id_medico'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dia_semana': diaSemana,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'estado': estado,
      'id_medico': idMedico,
    };
  }
}
