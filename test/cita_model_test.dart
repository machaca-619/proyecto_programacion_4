import 'package:flutter_test/flutter_test.dart';
import 'package:prueba_2/models/cita_model.dart';

void main() {
  test('CitaModel preserves secretary management information', () {
    final cita = CitaModel(
      uid: 'cita-1',
      fechaHoraInicio: DateTime(2026, 7, 1, 10, 0),
      fechaHoraFin: DateTime(2026, 7, 1, 10, 30),
      motivoConsulta: 'Dolor de cabeza',
      idPaciente: 'paciente-1',
      idMedico: 'medico-1',
      idEspecialidad: 'esp-1',
      idEstado: 'confirmada',
      nombrePaciente: 'Juan Pérez',
      nombreMedico: 'Dr. Gómez',
      creadoEn: DateTime(2026, 7, 1, 9, 0),
      gestionadaPorId: 'secretaria-1',
      gestionadaPorNombre: 'Ana López',
      gestionDetalle: 'Aceptada por secretaria',
    );

    final mapa = cita.toMap();
    final reconstruida = CitaModel.fromMap(mapa, 'cita-1');

    expect(reconstruida.gestionadaPorId, 'secretaria-1');
    expect(reconstruida.gestionadaPorNombre, 'Ana López');
    expect(reconstruida.gestionDetalle, 'Aceptada por secretaria');
  });
}
