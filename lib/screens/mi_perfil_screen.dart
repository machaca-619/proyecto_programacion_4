import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_colors.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';

class MiPerfilScreen extends StatefulWidget {
  final UsuarioModel usuario;
  final Color barColor;

  const MiPerfilScreen({super.key, required this.usuario, this.barColor = AppColors.primary});

  @override
  State<MiPerfilScreen> createState() => _MiPerfilScreenState();
}

class _MiPerfilScreenState extends State<MiPerfilScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late TextEditingController _nombreCtrl;
  late TextEditingController _apellidoCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _telefonoCtrl;
  final _passwordCtrl = TextEditingController();
  bool _editando = false;
  bool _guardando = false;
  String _rolNombre = '';

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.usuario.nombre);
    _apellidoCtrl = TextEditingController(text: widget.usuario.apellido);
    _emailCtrl = TextEditingController(text: widget.usuario.email);
    _telefonoCtrl = TextEditingController(text: widget.usuario.telefono);
    _cargarRol();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarRol() async {
    final doc = await _firestore.collection('roles').doc(widget.usuario.idRol).get();
    if (doc.exists && mounted) {
      setState(() => _rolNombre = doc.data()?['nombre'] ?? widget.usuario.idRol);
    }
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);

    final nuevoEmail = _emailCtrl.text.trim();
    if (nuevoEmail != widget.usuario.email) {
      final existente = await _firestore
          .collection('usuarios')
          .where('email', isEqualTo: nuevoEmail)
          .limit(1)
          .get();
      if (existente.docs.isNotEmpty && existente.docs.first.id != widget.usuario.uid) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ese correo ya está en uso por otro usuario'), backgroundColor: Colors.redAccent),
        );
        setState(() => _guardando = false);
        return;
      }
    }

    final datos = <String, dynamic>{
      'nombre': _nombreCtrl.text.trim(),
      'apellido': _apellidoCtrl.text.trim(),
      'email': nuevoEmail,
      'telefono': _telefonoCtrl.text.trim(),
      'actualizado_en': FieldValue.serverTimestamp(),
    };

    if (_passwordCtrl.text.isNotEmpty) {
      if (_passwordCtrl.text.length < 6) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La contraseña debe tener al menos 6 caracteres'), backgroundColor: Colors.redAccent),
        );
        setState(() => _guardando = false);
        return;
      }
      datos['password_hash'] = AuthService.hashPassword(_passwordCtrl.text);
    }

    await _firestore.collection('usuarios').doc(widget.usuario.uid).update(datos);

    if (!mounted) return;
    setState(() {
      _editando = false;
      _guardando = false;
      _passwordCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil actualizado'), backgroundColor: AppColors.accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: widget.barColor,
        foregroundColor: Colors.white,
        title: const Text('Mi Perfil'),
        actions: [
          if (!_editando)
            IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => _editando = true)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: widget.barColor.withValues(alpha: 0.15),
              child: Icon(Icons.person, size: 50, color: widget.barColor),
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.usuario.nombre} ${widget.usuario.apellido}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(_rolNombre, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
            _buildCampo('Nombre', _nombreCtrl, Icons.person_outline),
            _buildCampo('Apellido', _apellidoCtrl, Icons.person_outline),
            _buildCampo('Email', _emailCtrl, Icons.email_outlined),
            _buildCampo('Teléfono', _telefonoCtrl, Icons.phone_outlined),
            if (_editando) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Nueva contraseña (opcional)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _editando = false;
                        _nombreCtrl.text = widget.usuario.nombre;
                        _apellidoCtrl.text = widget.usuario.apellido;
                        _emailCtrl.text = widget.usuario.email;
                        _telefonoCtrl.text = widget.usuario.telefono;
                        _passwordCtrl.clear();
                      }),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: widget.barColor, foregroundColor: Colors.white),
                      onPressed: _guardando ? null : _guardar,
                      child: _guardando
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCampo(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: !_editando,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: !_editando,
          fillColor: _editando ? null : Colors.grey.shade100,
        ),
      ),
    );
  }
}
