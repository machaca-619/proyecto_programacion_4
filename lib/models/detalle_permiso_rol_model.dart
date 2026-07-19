class DetallePermisoRolModel {
  final String uid;
  final String idRol;
  final String idPermiso;

  DetallePermisoRolModel({
    required this.uid,
    required this.idRol,
    required this.idPermiso,
  });

  factory DetallePermisoRolModel.fromMap(Map<String, dynamic> data, String documentId) {
    return DetallePermisoRolModel(
      uid: documentId,
      idRol: data['id_rol'] ?? '',
      idPermiso: data['id_permiso'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_rol': idRol,
      'id_permiso': idPermiso,
    };
  }
}
