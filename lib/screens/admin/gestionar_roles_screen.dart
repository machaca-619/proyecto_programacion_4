import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/rol_service.dart';
import '../../widgets/empty_state_widget.dart';

class GestionarRolesScreen extends StatefulWidget {
  const GestionarRolesScreen({super.key});

  @override
  State<GestionarRolesScreen> createState() => _GestionarRolesScreenState();
}

class _GestionarRolesScreenState extends State<GestionarRolesScreen> {
  final RolService _rolService = RolService();

  List<Map<String, dynamic>> _roles = [];
  Map<String, List<String>> _permisosRol = {};
  List<Map<String, dynamic>> _todosPermisos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);

    final results = await Future.wait([
      _rolService.obtenerRoles(),
      _rolService.obtenerPermisos(),
      _rolService.obtenerPermisosDeRoles(),
    ]);

    if (!mounted) return;
    setState(() {
      _roles = results[0] as List<Map<String, dynamic>>;
      _todosPermisos = results[1] as List<Map<String, dynamic>>;
      _permisosRol = results[2] as Map<String, List<String>>;
      _cargando = false;
    });
  }

  String _nombrePermiso(String idPermiso) {
    final p = _todosPermisos.where((p) => p['uid'] == idPermiso).firstOrNull;
    return p?['nombre'] ?? idPermiso;
  }

  void _mostrarFormulario({Map<String, dynamic>? rol}) {
    final nombreCtrl = TextEditingController(text: rol?['nombre'] ?? '');
    final descripcionCtrl = TextEditingController(text: rol?['descripcion'] ?? '');
    final esEditar = rol != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(esEditar ? 'Editar Rol' : 'Crear Rol'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombreCtrl, decoration: InputDecoration(labelText: 'Nombre', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 12),
            TextField(controller: descripcionCtrl, maxLines: 2, decoration: InputDecoration(labelText: 'Descripción', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final nombre = nombreCtrl.text.trim();
              if (nombre.isEmpty) return;
              if (esEditar) {
                await _rolService.actualizarRol(rol['uid'], nombre, descripcionCtrl.text.trim());
              } else {
                await _rolService.crearRol(nombre, descripcionCtrl.text.trim());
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

  void _editarPermisos(Map<String, dynamic> rol) {
    final idRol = rol['uid'] as String;
    final permisosActuales = Set<String>.from(_permisosRol[idRol] ?? []);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Permisos: ${rol['nombre']}'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: _todosPermisos.map((p) {
                final idPermiso = p['uid'] as String;
                return CheckboxListTile(
                  title: Text(p['nombre'] ?? idPermiso),
                  value: permisosActuales.contains(idPermiso),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setDialogState(() {
                      if (val == true) {
                        permisosActuales.add(idPermiso);
                      } else {
                        permisosActuales.remove(idPermiso);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                await _rolService.guardarPermisosDeRol(idRol, permisosActuales);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _cargar();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Gestionar Roles'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _mostrarFormulario(),
        child: const Icon(Icons.add),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _roles.isEmpty
              ? const EmptyStateWidget(icon: Icons.admin_panel_settings, mensaje: 'No hay roles configurados')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _roles.length,
                  itemBuilder: (context, index) {
                    final rol = _roles[index];
                    final idRol = rol['uid'] as String;
                    final permisos = _permisosRol[idRol] ?? [];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                        ),
                        title: Text(rol['nombre'] ?? idRol, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(rol['descripcion'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Permisos asignados:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 8),
                                if (permisos.isEmpty)
                                  const Text('Sin permisos asignados', style: TextStyle(color: Colors.grey, fontSize: 12))
                                else
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: permisos.map((p) => Chip(
                                      label: Text(_nombrePermiso(p), style: const TextStyle(fontSize: 11)),
                                      backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                                      visualDensity: VisualDensity.compact,
                                    )).toList(),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _editarPermisos(rol),
                                      icon: const Icon(Icons.security, size: 18),
                                      label: const Text('Permisos'),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => _mostrarFormulario(rol: rol),
                                      icon: const Icon(Icons.edit, size: 18),
                                      label: const Text('Editar'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
