# Sistema de Gestión de Consultorio Médico

Aplicación multiplataforma desarrollada en Flutter con Firebase Firestore para gestionar citas médicas, usuarios, roles, notificaciones y el historial clínico.

## Resumen

Este proyecto implementa un sistema de gestión de consultorio con los siguientes roles:

- **Administrador**: gestiona usuarios, roles, especialidades y puede visualizar citas.
- **Secretaria**: recibe solicitudes de cita, las confirma o rechaza, agenda citas y revisa la agenda diaria.
- **Médico**: revisa su agenda, atiende citas confirmadas y completa el historial médico del paciente.
- **Paciente**: crea una cuenta, solicita citas, revisa sus citas y su historial clínico.

## Tecnologías

- Flutter (Dart)
- Firebase Core
- Firebase Firestore
- Firebase Analytics
- Crypto para hash de contraseñas

## Estructura del proyecto

Carpeta principal más relevante:

- `lib/`
  - `main.dart`: entrada del proyecto, inicializa Firebase y seed.
  - `login_screen.dart`: pantalla de autenticación.
  - `register_screen.dart`: registro de pacientes.
  - `home_admin.dart`: panel de administrador.
  - `home_medico.dart`: panel de médico.
  - `home_secretaria.dart`: panel de secretaria.
  - `home_paciente.dart`: panel de paciente.
  - `models/`: definiciones de modelos de datos.
  - `services/`: lógica de negocio y acceso a Firestore.
  - `screens/`: pantallas y flujos específicos por rol.
  - `widgets/`: componentes reutilizables.

## Características principales

- Autenticación custom basada en Firestore.
- Registro de pacientes con creación de perfil y historial vacío.
- Solicitud de citas por paciente con selección de especialidad, médico, fecha y hora.
- Gestión de horarios y disponibilidad de médicos.
- Flujo de citas con estados:
  - `pendiente`: cita solicitada por paciente.
  - `confirmada`: secretaria aprueba la cita.
  - `completada`: médico registra la consulta.
  - `cancelada`: cita rechazada o anulada.
  - `no_asistio`: el paciente no asistió.
- Notificaciones cuando cambian los estados de las citas.
- Historial médico del paciente registrado tras cada consulta completada.

## Flujo de uso

### 1. Paciente

1. Inicia sesión o crea cuenta.
2. Solicita cita seleccionando:
   - especialidad,
   - médico,
   - fecha,
   - hora,
   - motivo de consulta.
3. La cita se guarda con estado `pendiente`.
4. El paciente puede ver el estado de sus citas en `Mis Citas`.

### 2. Secretaria

1. Revisa `Solicitudes Pendientes` y `Citas del Día`.
2. Acepta una solicitud, cambiando la cita a `confirmada`.
3. Rechaza una solicitud con motivo, quedando la cita en estado `cancelada`.
4. Puede buscar citas por paciente, fecha y estado.

### 3. Médico

1. Consulta su agenda en `Mi Agenda`.
2. Ve las citas confirmadas.
3. Atiende la cita con el botón `Atender`.
4. Completa la consulta registrando diagnóstico, tratamiento y notas.
5. El sistema cambia la cita a `completada` y guarda la entrada en el historial.

## Componentes clave

### Servicios

- `AuthService`: login, registro de paciente, hash de contraseña y permisos de rol.
- `CitaService`: creación de citas, cambio de estado, obtención y búsqueda de citas.
- `HistorialService`: gestión del historial clínico.
- `MedicoService`: obtención de datos de médicos.
- `PacienteService`: obtención de datos de pacientes.

### Modelos relevantes

- `UsuarioModel`: representa usuarios del sistema.
- `CitaModel`: representa citas médicas.
- `MedicoModel`, `PacienteModel`, `EspecialidadModel`, `HistorialMedicoModel`.

### Pantallas principales

- `LoginScreen`: acceso por correo y contraseña.
- `RegisterScreen`: registro de paciente.
- `HomeAdmin`, `HomeSecretaria`, `HomeMedico`, `HomePaciente`.
- `AgendaMedicoScreen`: agenda del médico y botón de atención.
- `SolicitarCitaScreen`: flujo de solicitud de cita.
- `GestionarSolicitudesScreen`: aprobación/rechazo de solicitudes.
- `MarcarCitaCompletadaScreen`: formulario para completar la cita.

## Instalación y ejecución

1. Asegúrate de tener Flutter instalado.
2. Desde la raíz del proyecto:

```bash
flutter pub get
flutter run
```

3. Para web:

```bash
flutter run -d chrome
```

4. Si modificas Firebase o el seed:

- El archivo `lib/firebase_options.dart` debe estar configurado con tu proyecto Firebase.
- El servicio `FirestoreSeedService` crea datos iniciales en Firestore si no existen.

## Base de datos Firestore

Colecciones principales:

- `usuarios`
- `pacientes`
- `medicos`
- `especialidades`
- `horarios`
- `citas`
- `notificaciones`
- `detalle_permiso_rol`
- `estado_cita`

## Notas importantes

- Las contraseñas se almacenan con hash SHA-256 en Firestore.
- El registro de usuarios crea automáticamente un paciente y su historial vacío.
- El rol `administrador` es el único que puede crear usuarios con roles diferentes.
- El flujo de cita ejecuta trazabilidad en cada cambio de estado.

## Recomendaciones

- Usa `flutter analyze` regularmente para validar el código.
- Revisa los estados de cita antes de modificar la lógica de agenda.
- Si necesitas agregar un nuevo rol o permiso, actualiza `detalle_permiso_rol` y los checks en UI.

---

Documentación generada a partir de la implementación actual del proyecto.
