import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/app_colors.dart';
import '../../models/usuario_model.dart';
import '../../services/auth_service.dart';
import '../../services/paciente_service.dart';
import '../../services/historial_service.dart';
import '../../services/especialidad_service.dart';
import '../../services/rol_service.dart';
import '../../widgets/empty_state_widget.dart';

class GestionarUsuariosScreen extends StatefulWidget {
  const GestionarUsuariosScreen({super.key});

  @override
  State<GestionarUsuariosScreen> createState() => _GestionarUsuariosScreenState();
}

class _GestionarUsuariosScreenState extends State<GestionarUsuariosScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RolService _rolService = RolService();

  List<UsuarioModel> _usuarios = [];
  List<UsuarioModel> _filtrados = [];
  Map<String, String> _rolesNombres = {};
  bool _cargando = true;
  String _filtroRol = '';
  final _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);

    final results = await Future.wait([
      _rolService.obtenerMapaRoles(),
      _firestore.collection('usuarios').get(),
    ]);

    final roles = results[0] as Map<String, String>;
    final usersSnap = results[1] as QuerySnapshot;
    final usuarios = usersSnap.docs
        .map((doc) => UsuarioModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));

    if (!mounted) return;
    setState(() {
      _rolesNombres = roles;
      _usuarios = usuarios;
      _aplicarFiltros();
      _cargando = false;
    });
  }

  void _aplicarFiltros() {
    var lista = List<UsuarioModel>.from(_usuarios);

    if (_filtroRol.isNotEmpty) {
      lista = lista.where((u) => u.idRol == _filtroRol).toList();
    }

    final busqueda = _busquedaController.text.trim().toLowerCase();
    if (busqueda.isNotEmpty) {
      lista = lista.where((u) {
        final nombre = '${u.nombre} ${u.apellido}'.toLowerCase();
        return nombre.contains(busqueda) || u.email.toLowerCase().contains(busqueda);
      }).toList();
    }

    _filtrados = lista;
  }

  void _mostrarFormularioCrear() async {
    final nombreCtrl = TextEditingController();
    final apellidoCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final matriculaCtrl = TextEditingController();
    String rolSeleccionado = _rolesNombres.keys.isNotEmpty ? _rolesNombres.keys.first : 'paciente';

    final especialidades = await EspecialidadService().obtenerEspecialidades();
    String? especialidadSeleccionada;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Crear Usuario'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombreCtrl, decoration: InputDecoration(labelText: 'Nombre', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: apellidoCtrl, decoration: InputDecoration(labelText: 'Apellido', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: telefonoCtrl, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: passwordCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: rolSeleccionado,
                  decoration: InputDecoration(labelText: 'Rol', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: _rolesNombres.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (val) => setDialogState(() {
                    rolSeleccionado = val!;
                    if (val != 'medico') {
                      especialidadSeleccionada = null;
                      matriculaCtrl.clear();
                    }
                  }),
                ),
                if (rolSeleccionado == 'medico') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: matriculaCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nro. Matrícula',
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: especialidadSeleccionada,
                    decoration: InputDecoration(
                      labelText: 'Especialidad *',
                      prefixIcon: const Icon(Icons.local_hospital_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: especialidades.map((esp) => DropdownMenuItem(value: esp.uid, child: Text(esp.nombre))).toList(),
                    onChanged: (val) => setDialogState(() => especialidadSeleccionada = val),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                if (nombreCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nombre y email son requeridos'), backgroundColor: Colors.redAccent));
                  return;
                }
                if (passwordCtrl.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La contraseña debe tener al menos 6 caracteres'), backgroundColor: Colors.redAccent));
                  return;
                }
                if (rolSeleccionado == 'medico' && especialidadSeleccionada == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una especialidad para el médico'), backgroundColor: Colors.redAccent));
                  return;
                }
                final usuarioRef = await _firestore.collection('usuarios').add({
                  'nombre': nombreCtrl.text.trim(),
                  'apellido': apellidoCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'telefono': telefonoCtrl.text.trim(),
                  'password_hash': AuthService.hashPassword(passwordCtrl.text),
                  'id_rol': rolSeleccionado,
                  'estado_cuenta': true,
                  'creado_en': FieldValue.serverTimestamp(),
                  'actualizado_en': FieldValue.serverTimestamp(),
                });

                if (rolSeleccionado == 'paciente') {
                  final pacienteId = await PacienteService().crearPaciente(usuarioRef.id);
                  await HistorialService().crearHistorialVacio(pacienteId, usuarioRef.id);
                } else if (rolSeleccionado == 'medico') {
                  await _firestore.collection('medicos').add({
                    'nro_matricula': matriculaCtrl.text.trim(),
                    'id_usuario': usuarioRef.id,
                    'id_especialidad': especialidadSeleccionada!,
                  });
                } else if (rolSeleccionado == 'secretaria') {
                  await _firestore.collection('secretarias').add({
                    'id_usuario': usuarioRef.id,
                    'creado_en': FieldValue.serverTimestamp(),
                  });
                }

                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _cargar();
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarFormularioEditar(UsuarioModel user) {
    final nombreCtrl = TextEditingController(text: user.nombre);
    final apellidoCtrl = TextEditingController(text: user.apellido);
    final emailCtrl = TextEditingController(text: user.email);
    final telefonoCtrl = TextEditingController(text: user.telefono);
    final passwordCtrl = TextEditingController();
    bool estadoCuenta = user.estadoCuenta;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Editar Usuario'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombreCtrl, decoration: InputDecoration(labelText: 'Nombre', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: apellidoCtrl, decoration: InputDecoration(labelText: 'Apellido', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: telefonoCtrl, decoration: InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                TextField(controller: passwordCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Nueva contraseña (dejar vacío para no cambiar)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Rol:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        _rolesNombres[user.idRol] ?? user.idRol,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Cuenta activa'),
                  value: estadoCuenta,
                  onChanged: (val) => setDialogState(() => estadoCuenta = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                if (passwordCtrl.text.isNotEmpty && passwordCtrl.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La contraseña debe tener al menos 6 caracteres'), backgroundColor: Colors.redAccent));
                  return;
                }
                final datos = <String, dynamic>{
                  'nombre': nombreCtrl.text.trim(),
                  'apellido': apellidoCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'telefono': telefonoCtrl.text.trim(),
                  'estado_cuenta': estadoCuenta,
                  'actualizado_en': FieldValue.serverTimestamp(),
                };
                if (passwordCtrl.text.isNotEmpty) {
                  datos['password_hash'] = AuthService.hashPassword(passwordCtrl.text);
                }
                await _firestore.collection('usuarios').doc(user.uid).update(datos);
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

  Future<void> _eliminar(UsuarioModel user) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text('¿Eliminar a "${user.nombre} ${user.apellido}"? Esta acción no se puede deshacer.'),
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
      await _firestore.collection('usuarios').doc(user.uid).delete();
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
        title: const Text('Gestionar Usuarios'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _mostrarFormularioCrear,
        child: const Icon(Icons.person_add),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _busquedaController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o email...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(_aplicarFiltros),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _filtroRol,
                    decoration: InputDecoration(
                      hintText: 'Rol',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem(value: '', child: Text('Todos')),
                      ..._rolesNombres.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))),
                    ],
                    onChanged: (val) => setState(() {
                      _filtroRol = val ?? '';
                      _aplicarFiltros();
                    }),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _filtrados.isEmpty
                    ? const EmptyStateWidget(icon: Icons.people_outline, mensaje: 'No se encontraron usuarios')
                    : RefreshIndicator(
                        onRefresh: _cargar,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _filtrados.length,
                          itemBuilder: (context, index) {
                            final user = _filtrados[index];
                            final rolNombre = _rolesNombres[user.idRol] ?? user.idRol;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor: user.estadoCuenta ? AppColors.primary.withValues(alpha: 0.1) : Colors.grey.shade200,
                                  child: Icon(Icons.person, color: user.estadoCuenta ? AppColors.primary : Colors.grey),
                                ),
                                title: Text('${user.nombre} ${user.apellido}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user.email, style: const TextStyle(fontSize: 12)),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.accent.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(rolNombre, style: const TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.bold)),
                                        ),
                                        const SizedBox(width: 8),
                                        if (!user.estadoCuenta)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                                            child: const Text('Inactivo', style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.edit, color: AppColors.primary, size: 20), onPressed: () => _mostrarFormularioEditar(user)),
                                    IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20), onPressed: () => _eliminar(user)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
