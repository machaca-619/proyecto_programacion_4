import 'package:cloud_firestore/cloud_firestore.dart';

class ConfiguracionSistemaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _coleccion = 'configuracion_sistema';
  static const String _documento = 'configuracion';

  Future<int> obtenerTiempoEsperaMinutos() async {
    try {
      final doc = await _firestore.collection(_coleccion).doc(_documento).get();
      if (!doc.exists) return 15;
      final valor = doc.data()?['tiempo_espera_minutos'];
      if (valor is int) return valor;
      if (valor is num) return valor.toInt();
      return 15;
    } catch (e) {
      return 15;
    }
  }

  Future<void> actualizarTiempoEsperaMinutos(int minutos) async {
    await _firestore.collection(_coleccion).doc(_documento).set({
      'tiempo_espera_minutos': minutos,
      'actualizado_en': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
