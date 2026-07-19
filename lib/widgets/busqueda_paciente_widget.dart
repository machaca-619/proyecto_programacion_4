import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_colors.dart';

class BusquedaPacienteWidget extends StatefulWidget {
  final void Function(Map<String, dynamic> paciente) onSeleccionado;
  final Color color;

  const BusquedaPacienteWidget({
    super.key,
    required this.onSeleccionado,
    this.color = AppColors.primary,
  });

  @override
  State<BusquedaPacienteWidget> createState() => _BusquedaPacienteWidgetState();
}

class _BusquedaPacienteWidgetState extends State<BusquedaPacienteWidget> {
  final _busquedaController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _resultados = [];
  bool _cargando = false;

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final termino = _busquedaController.text.trim();
    if (termino.isEmpty) return;

    setState(() => _cargando = true);

    final query = await _firestore
        .collection('usuarios')
        .where('id_rol', isEqualTo: 'paciente')
        .get();

    final busqueda = termino.toLowerCase();
    final resultados = query.docs.where((doc) {
      final data = doc.data();
      final nombre = '${data['nombre'] ?? ''} ${data['apellido'] ?? ''}'.toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      return nombre.contains(busqueda) || email.contains(busqueda);
    }).map((doc) => {'uid': doc.id, ...doc.data()}).toList();

    if (!mounted) return;
    setState(() {
      _resultados = resultados;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _busquedaController,
                decoration: InputDecoration(
                  labelText: 'Buscar paciente por nombre o email',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _buscar(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.search, color: widget.color),
              onPressed: _buscar,
            ),
          ],
        ),
        if (_cargando)
          const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
        ..._resultados.map((p) {
          return Card(
            margin: const EdgeInsets.only(top: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: widget.color.withValues(alpha: 0.1),
                child: Icon(Icons.person, color: widget.color),
              ),
              title: Text('${p['nombre']} ${p['apellido']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(p['email'] ?? '', style: const TextStyle(fontSize: 12)),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: widget.color),
              onTap: () => widget.onSeleccionado(p),
            ),
          );
        }),
      ],
    );
  }
}
