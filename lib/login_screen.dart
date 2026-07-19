import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'services/auth_service.dart';
import 'models/usuario_model.dart';
import 'register_screen.dart';
import 'home_admin.dart';
import 'home_medico.dart';
import 'home_secretaria.dart';
import 'home_paciente.dart';
import 'home_camillero.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscureText = true;
  bool _isLoading = false; // Estado para mostrar un indicador de carga

  // Instanciamos el servicio de autenticación que creamos
  final AuthService _authService = AuthService();

  static const primaryMedicalColor = AppColors.primary;
  static const accentMedicalColor = AppColors.accent;
  static const backgroundColor = AppColors.background;

  void _iniciarSesion() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Mostramos el círculo de carga
      });

      String email = _emailController.text.trim();
      String password = _passwordController.text;

      UsuarioModel? usuario = await _authService.loginUsuario(email, password);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      if (usuario != null) {
        // 2. Si el usuario existe, extraemos sus permisos cruzando con la tabla 'roles'
        List<String> susPermisos = await _authService.obtenerPermisosDelRol(usuario.idRol);

        debugPrint("¡Conexión Exitosa!");
        debugPrint("Bienvenido: ${usuario.nombre}");
        debugPrint("Rol asignado: ${usuario.idRol}");
        debugPrint("Permisos cargados en la App: $susPermisos");

        if (mounted) {
          Widget destino;
          switch (usuario.idRol) {
            case 'administrador':
              destino = HomeAdmin(usuario: usuario, permisos: susPermisos);
              break;
            case 'medico':
              destino = HomeMedico(usuario: usuario, permisos: susPermisos);
              break;
            case 'secretaria':
              destino = HomeSecretaria(usuario: usuario, permisos: susPermisos);
              break;
              case 'camillero':
              destino = HomeCamillero(usuario: usuario, permisos: susPermisos);
              break;
            case 'paciente':
            default:
              destino = HomePaciente(usuario: usuario, permisos: susPermisos);
              break;
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => destino),
          );
        }
      } else {
        // Si el correo ingresado no coincide con ningún documento en la colección 'usuarios'
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: Correo o contraseña incorrectos.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icono / Logo del Consultorio
                Icon(
                  Icons.local_hospital_rounded,
                  size: 80,
                  color: primaryMedicalColor,
                ),
                const SizedBox(height: 12),
                Text(
                  "Historial Clínico",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryMedicalColor,
                  ),
                ),
                const Text(
                  "Gestión de Citas y Pacientes",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '¿No tienes cuenta?',
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: Text(
                        'Crear cuenta',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 67, 12, 168),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Campo de Usuario / Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Correo Electrónico',
                    prefixIcon: Icon(Icons.email_outlined, color: primaryMedicalColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryMedicalColor, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese su correo';
                    }
                    if (!value.contains('@')) {
                      return 'Ingrese un correo electrónico válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Campo de Contraseña
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock_outline_rounded, color: primaryMedicalColor),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryMedicalColor, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingrese su contraseña';
                    }
                    if (value.length < 6) {
                      return 'La contraseña debe tener al menos 6 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // Botón de Ingreso con indicador de carga
                ElevatedButton(
                  onPressed: _isLoading ? null : _iniciarSesion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryMedicalColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading 
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Iniciar Sesión',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                ),
                
                const SizedBox(height: 16),
                
                // Texto informativo inferior
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Recuperar Contraseña'),
                        content: const Text('Contacte al administrador del sistema para restablecer su contraseña.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Entendido'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(color: accentMedicalColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}