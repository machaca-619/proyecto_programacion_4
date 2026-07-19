import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/app_colors.dart';
import '../../models/especialidad_model.dart';
import '../../services/especialidad_service.dart';

class GestionarEspecialidadesScreen extends StatefulWidget {
  const GestionarEspecialidadesScreen({super.key});

  @override
  State<GestionarEspecialidadesScreen> createState() => _GestionarEspecialidadesScreenState();
}

class _GestionarEspecialidadesScreenState extends State<GestionarEspecialidadesScreen> {
  final EspecialidadService _service = EspecialidadService();
  List<EspecialidadModel> _especialidades = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final lista = await _service.obtenerEspecialidades();
    if (!mounted) return;
    setState(() {
      _especialidades = lista;
      _cargando = false;
    });
  }

  void _mostrarFormulario({EspecialidadModel? especialidad}) {
    final nombreController = TextEditingController(text: especialidad?.nombre ?? '');
    final descripcionController = TextEditingController(text: especialidad?.descripcion ?? '');
    final esEditar = especialidad != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(esEditar ? 'Editar Especialidad' : 'Nueva Especialidad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descripcionController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final nombre = nombreController.text.trim();
              final descripcion = descripcionController.text.trim();
              if (nombre.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('El nombre es requerido'), backgroundColor: Colors.redAccent),
                );
                return;
              }

              if (esEditar) {
                await _service.actualizarEspecialidad(especialidad.uid, nombre, descripcion);
              } else {
                await _service.crearEspecialidad(nombre, descripcion);
              }
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              _cargar();
            },
            child: Text(esEditar ? 'Guardar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar(EspecialidadModel especialidad) async {
    final medicosRef = await FirebaseFirestore.instance
        .collection('medicos')
        .where('id_especialidad', isEqualTo: especialidad.uid)
        .limit(1)
        .get();

    if (medicosRef.docs.isNotEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se puede eliminar: hay médicos asignados a esta especialidad'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!mounted) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Especialidad'),
        content: Text('¿Eliminar "${especialidad.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _service.eliminarEspecialidad(especialidad.uid);
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Gestionar Especialidades'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _mostrarFormulario(),
        child: const Icon(Icons.add),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _especialidades.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.local_hospital, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay especialidades', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _especialidades.length,
                  itemBuilder: (context, index) {
                    final esp = _especialidades[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.local_hospital, color: AppColors.primary),
                        ),
                        title: Text(esp.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(esp.descripcion, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppColors.primary),
                              onPressed: () => _mostrarFormulario(especialidad: esp),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _eliminar(esp),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
