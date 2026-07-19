class MedicoModel {
  final String uid;
  final String nroMatricula;
  final String idUsuario;
  final String idEspecialidad;

  MedicoModel({
    required this.uid,
    required this.nroMatricula,
    required this.idUsuario,
    required this.idEspecialidad,
  });

  factory MedicoModel.fromMap(Map<String, dynamic> data, String documentId) {
    return MedicoModel(
      uid: documentId,
      nroMatricula: data['nro_matricula'] ?? '',
      idUsuario: data['id_usuario'] ?? '',
      idEspecialidad: data['id_especialidad'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nro_matricula': nroMatricula,
      'id_usuario': idUsuario,
      'id_especialidad': idEspecialidad,
    };
  }
}
