flu# Documentación del Proyecto: Sistema de Gestión de Consultorio Médico

## 1. Descripción general

Este proyecto es una aplicación multiplataforma desarrollada en Flutter que utiliza Firebase Firestore como backend. Está diseñada para gestionar:

- Usuarios con roles diferenciados
- Solicitudes y confirmaciones de citas médicas
- Agenda del médico
- Historial clínico de pacientes
- Notificaciones de cambios de estado
- Trazabilidad de cambios en las citas

La aplicación corre en Android, Web y Windows, y contiene interfaces separadas para Administrador, Secretaria, Médico y Paciente.

## 2. Tecnologías usadas

- Flutter (Dart)
- Firebase Core
- Cloud Firestore
- Firebase Analytics
- Crypto (para hash de contraseñas SHA-256)
- Flutter Material Design

## 3. Estructura de carpetas principal

```
lib/
├─ main.dart
├─ login_screen.dart
├─ register_screen.dart
├─ home_admin.dart
├─ home_medico.dart
├─ home_secretaria.dart
├─ home_paciente.dart
├─ config/
│  └─ app_colors.dart
├─ models/
├─ services/
├─ screens/
│  ├─ admin/
│  ├─ medico/
│  ├─ secretaria/
│  └─ paciente/
├─ utils/
└─ widgets/
```

## 4. Módulos y pantallas principales

### 4.1 Inicio y registro

- `main.dart`: inicializa Firebase, ejecuta `FirestoreSeedService.inicializar()` y arranca la app en `LoginScreen`.
- `login_screen.dart`: formulario de inicio de sesión, validación de usuario y contraseña, redirección según rol.
- `register_screen.dart`: registro de pacientes con creación de usuario, paciente y historial inicial.

### 4.2 Panel administrador

- `home_admin.dart`: menú principal para administrador.
- `screens/admin/gestionar_usuarios_screen.dart`: crear, editar, filtrar y desactivar usuarios.
- `screens/admin/gestionar_roles_screen.dart`: gestión de roles.
- `screens/admin/gestionar_especialidades_screen.dart`: gestión de especialidades.

### 4.3 Panel secretaria

- `home_secretaria.dart`: menú principal de secretaria.
- `screens/secretaria/registrar_cita_screen.dart`: agendar nueva cita por secretaria.
- `screens/secretaria/citas_del_dia_screen.dart`: ver citas por día y aceptar/rechazar solicitudes.
- `screens/secretaria/gestionar_solicitudes_screen.dart`: gestionar solicitudes pendientes de pacientes.
- `screens/secretaria/busqueda_citas_screen.dart`: buscar citas por paciente, fecha y estado.
- `screens/secretaria/gestionar_horarios_screen.dart`: administración de horarios de médicos.

### 4.4 Panel médico

- `home_medico.dart`: menú principal de médico.
- `screens/medico/agenda_medico_screen.dart`: agenda del médico con vista de hoy y semanal.
- `screens/medico/mis_pacientes_screen.dart`: listado de pacientes.
- `screens/medico/historial_clinico_screen.dart`: historial clínico de pacientes.
- `screens/medico/marcar_cita_completada_screen.dart`: formulario para completar la cita médica.

### 4.5 Panel paciente

- `home_paciente.dart`: menú principal de paciente.
- `screens/paciente/solicitar_cita_screen.dart`: flujo para solicitar cita.
- `screens/paciente/mis_citas_screen.dart`: visualización de las citas del paciente.
- `screens/paciente/mi_historial_screen.dart`: historial médico personal.

## 5. Roles del sistema

- `administrador`
- `secretaria`
- `medico`
- `paciente`

### Permisos y comportamiento por rol

- **Administrador**: gestiona usuarios, roles y especialidades; puede ver citas.
- **Secretaria**: recibe solicitudes de cita de pacientes, confirma o rechaza citas, agenda citas, consulta citas diarias y horarios.
- **Médico**: revisa agenda, atiende citas confirmadas, completa consulta y guarda historial médico.
- **Paciente**: solicita citas, visualiza sus citas y su historial.

## 6. Flujo de citas

### 6.1 Estados de cita

Las citas manejan los siguientes estados principales:

- `pendiente`: cita solicitada por paciente.
- `confirmada`: secretaria acepta la solicitud.
- `completada`: médico registra la consulta finalizada.
- `cancelada`: cita rechazada o anulada.
- `no_asistio`: paciente no asistió a la consulta.

### 6.2 Ciclo de vida de una cita

1. El paciente solicita una cita desde `SolicitarCitaScreen`.
2. La cita se crea con estado `pendiente` en `citas`.
3. La secretaria ve la solicitud en `GestionarSolicitudesScreen` o `CitasDelDiaScreen`.
4. La secretaria puede:
   - aceptar la cita → estado `confirmada`
   - rechazar la cita → estado `cancelada`
5. El médico revisa su agenda en `AgendaMedicoScreen`.
6. El médico atiende la cita confirmada y registra diagnóstico, tratamiento y notas.
7. Al guardar, la cita pasa a `completada` y se agrega una entrada al historial del paciente.

## 7. Servicios principales

### 7.1 `AuthService`

Responsable de:

- inicio de sesión de usuario
- registro de pacientes
- hash de contraseñas SHA-256
- obtención de permisos por rol

### 7.2 `CitaService`

Responsable de:

- crear citas en Firestore
- cambiar estado de citas
- buscar citas por paciente, médico, fecha y estado
- actualizar resultado de consulta

### 7.3 `HistorialService`

Responsable de:

- crear historial vacío al registrar paciente
- agregar entradas al historial cuando se completa una consulta
- obtener historial y entradas por paciente

### 7.4 `MedicoService`

Responsable de:

- obtener datos de médicos por usuario
- consulta de especialidades y horarios relacionados con médicos

### 7.5 `PacienteService`

Responsable de:

- obtener paciente por usuario
- obtener id de usuario desde paciente
- crear paciente asociado al usuario

### 7.6 `NotificacionService`

Responsable de:

- crear notificaciones de cambio de estado
- enviar alertas a usuarios afectados por la cita

### 7.7 `TrazabilidadService`

Responsable de:

- registrar cambios de estado de cita con motivo y usuario responsable

### 7.8 `FirestoreSeedService`

Responsable de:

- inicializar datos semilla en Firestore
- crear roles, permisos, especialidades, estados de cita y usuarios iniciales si no existen

## 8. Modelos

Archivo de modelos en `lib/models/` y sus responsabilidades:

- `usuario_model.dart`: datos de usuario, rol, estado de cuenta.
- `cita_model.dart`: datos de cita, paciente, médico, estado y resultado de consulta.
- `medico_model.dart`: datos específicos de médico y especialidad.
- `paciente_model.dart`: datos de paciente.
- `especialidad_model.dart`: especialidades médicas.
- `horario_medico_model.dart`: horarios disponibles de médicos.
- `historial_medico_model.dart`: historial clínico del paciente.
- `entrada_historial_model.dart`: entradas individuales del historial.
- `notificacion_model.dart`: notificaciones de sistema.
- `rol_model.dart`: roles de usuario.
- `permiso_model.dart`: permisos disponibles.
- `detalle_permiso_rol_model.dart`: relación entre roles y permisos.
- `estado_cita_model.dart`: estados de cita definidos.
- `trazabilidad_cita_model.dart`: registro de cambios en las citas.

## 9. Base de datos Firestore

Colecciones principales esperadas:

- `usuarios`
- `pacientes`
- `medicos`
- `secretarias`
- `especialidades`
- `horarios`
- `programacion_horario`
- `citas`
- `notificaciones`
- `historiales`
- `entradas_historial`
- `roles`
- `permisos`
- `detalle_permiso_rol`
- `estado_cita`
- `trazabilidad_cita`

### Campos importantes en `usuarios`

- `nombre`
- `apellido`
- `email`
- `telefono`
- `password_hash`
- `id_rol`
- `estado_cuenta`
- `creado_en`
- `actualizado_en`

### Campos importantes en `citas`

- `fecha_hora_inicio`
- `fecha_hora_fin`
- `motivo_consulta`
- `id_paciente`
- `id_medico`
- `id_especialidad`
- `id_estado`
- `nombre_paciente`
- `nombre_medico`
- `resultado_consulta`
- `creado_en`
- `actualizado_en`

## 10. Instalación y ejecución

### Requisitos previos

- Flutter instalado en la máquina.
- Conexión a un proyecto Firebase compatible.
- Archivo `firebase_options.dart` configurado correctamente.

### Pasos

1. Abre una terminal en la carpeta raíz del proyecto.
2. Ejecuta:

```bash
flutter pub get
```

3. Ejecuta la aplicación:

```bash
flutter run
```

4. Para ejecutar en web:

```bash
flutter run -d chrome
```

## 11. Flujo de uso por rol

### 11.1 Administrador

- Inicia sesión.
- Accede a `Gestionar Usuarios` para crear y editar cuentas.
- Controla `Gestionar Roles` y `Especialidades`.
- Visualiza citas generales desde `Ver Citas`.

### 11.2 Secretaria

- Inicia sesión.
- Ve `Solicitudes Pendientes` para aceptar o rechazar solicitudes de pacientes.
- Usa `Citas del Día` para manejar citas del calendario y confirmar solicitudes.
- Agenda citas manualmente si es necesario.
- Revisa horarios de médicos.

### 11.3 Médico

- Inicia sesión.
- Accede a `Mi Agenda`.
- Atender citas confirmadas con el botón `Atender`.
- Completa y registra la consulta en `MarcarCitaCompletadaScreen`.
- Revisa `Mis Pacientes` y `Historial Clínico`.

### 11.4 Paciente

- Registra su cuenta y accede.
- Solicita citas mediante `Solicitar Cita`.
- Consulta el estado de sus citas en `Mis Citas`.
- Revisa el historial médico en `Mi Historial Médico`.

## 12. Puntos clave del sistema

- El sistema no usa Firebase Authentication; el login es custom sobre `usuarios`.
- Las contraseñas se guardan como hash en la colección `usuarios`.
- El rol `paciente` se asigna automáticamente al registrar usuario desde la app.
- Sólo el administrador puede crear usuarios con roles distintos a paciente.
- Las citas pasan por un flujo ordenado de estados para controlar la validación y atención.
- Cada cambio de estado se registra en trazabilidad y puede disparar notificaciones.

## 13. Notas de implementación

- `AgendaMedicoScreen` muestra el botón `Atender` solo para citas confirmadas y programadas a partir de la fecha actual.
- `GestionarSolicitudesScreen` accede a citas con estado `pendiente`.
- `CitaService.buscarCitas(...)` permite filtrar por fecha, estado y nombre de paciente.
- `MarcarCitaCompletadaScreen` guarda el resultado de la consulta y actualiza el estado a `completada`.

## 14. Recomendaciones para ampliar el proyecto

- Añadir Firebase Authentication para mayor seguridad.
- Crear roles y permisos dinámicos desde UI.
- Implementar notificaciones push reales.
- Agregar validaciones de business rules en backend o funciones cloud.
- Mejorar la administración de horarios con horarios recurrentes y bloqueos.

---

> Este documento describe el proyecto completo según los archivos y flujos existentes en el código fuente actual.
