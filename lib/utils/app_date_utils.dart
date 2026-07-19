class AppDateUtils {
  static const _dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
  static const _diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

  static String formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String formatHora(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String formatFechaHora(DateTime d) => '${formatFecha(d)} ${formatHora(d)}';

  static String formatDiaSemana(DateTime d) =>
      '${_dias[d.weekday - 1]} ${d.day}/${d.month}';

  static String formatDiaCorto(DateTime d) =>
      '${_diasCortos[d.weekday - 1]} ${d.day} ${_meses[d.month - 1]} ${d.year}';
}
