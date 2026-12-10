# TaskFlow

## TaskFlow

**Problema:** necesito organizar actividades académicas y saber cuáles faltan.
**Usuario objetivo:** estudiante que planifica entregas semanales.

TaskFlow es una app Flutter que lista, busca, filtra, crea, edita y elimina tareas usando una API REST de prueba (JSONPlaceholder).

### Historias de usuario
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer. *Criterio:* la lista muestra título, prioridad y estado.
2. Como estudiante, quiero abrir una tarea para leer su descripción. *Criterio:* al tocar una tarjeta aparece el detalle de esa tarea.
3. Como estudiante, quiero crear una tarea para registrar un pendiente. *Criterio:* el formulario valida y la lista muestra la tarea creada.
4. Como estudiante, quiero editar una tarea para corregir sus datos. *Criterio:* el cambio guardado aparece en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista. *Criterio:* después de confirmar, la tarea desaparece.
6. Como estudiante, quiero buscar y filtrar para encontrar una tarea rápido. *Criterio:* se puede buscar por título y mostrar solo pendientes.

### Modelo de datos
`Task`: `id` (entero), `title` (texto), `description` (texto), `priority` (Alta, Media o Baja), `isCompleted` (verdadero/falso), `userId` (entero del usuario de prueba).

## Requisitos
- Flutter SDK estable (probado con Flutter 3.47.9; el proyecto pide Dart `^3.13.7`).
- Android SDK y un emulador o un teléfono Android con depuración USB.
- Conexión a internet para consultar la API.

## Instalación
Desde la raíz del proyecto (la carpeta `taskflow`):

```
flutter pub get
flutter run
```

Si hay varios dispositivos, usa `flutter run -d <id>` (por ejemplo `flutter run -d emulator-5554`). La app necesita el permiso `INTERNET`, que ya está declarado en `android/app/src/main/AndroidManifest.xml`.

## Arquitectura
`View → ViewModel → Repository → TaskApiService → API`

- **View** (`presentation/`): pantallas que dibujan el estado y reciben los toques.
- **ViewModel** (`TasksViewModel`): guarda el estado (tareas, carga, error, filtros) y avisa a la vista con `notifyListeners`. Se provee con Provider.
- **Repository** (`TaskRepository`): contrato de datos. `RemoteTaskRepository` es el que usa la app; `LocalTaskRepository` queda como respaldo con datos locales.
- **TaskApiService**: cliente HTTP con Dio, con tiempos de espera de 10 s.

### Dónde empezar a leer
```
lib/
  main.dart                          arranque: crea repositorio, ViewModel y Provider
  app/taskflow_app.dart              rutas con go_router: / , /new , /task/:id , /settings
  core/
    app_theme.dart                   tema (color base índigo)
    task_failure.dart                errores entendibles para el usuario
    user_preferences.dart            nombre guardado con shared_preferences
    settings_screen.dart             pantalla de configuración
  features/tasks/
    domain/task.dart                 modelo Task y conversión desde JSON
    data/                            repositorios y TaskApiService
    presentation/                    lista, detalle, formulario, controles de búsqueda y ViewModel
test/                                pruebas del modelo, ViewModel, widgets y filtros
```

## API y limitaciones
- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoints usados:** `GET /todos?userId=2` (listar), `POST /todos` (crear), `PATCH /todos/:id` (editar), `DELETE /todos/:id` (eliminar).
- **Campos que llegan de la API:** `userId`, `id`, `title` y `completed`. `completed` se convierte a `isCompleted`.
- **Campos que la API no tiene:** `description` y `priority`. TaskFlow los completa con "Sin descripción (API)" y "Sin prioridad (API)", y solo se mantienen de forma local.

**Limitaciones conocidas**
- JSONPlaceholder **simula** las escrituras: responde como si guardara, pero **no conserva** los cambios. Al actualizar la lista o reiniciar la app, los datos vuelven a su valor original.
- El POST siempre devuelve el id 201, por lo que TaskFlow busca un id libre para la tarea creada. Editar una tarea recién creada puede fallar, porque ese id no existe en el servidor.
- Los títulos de la API están en latín de relleno (lorem ipsum).
- Marcar una tarea como completada solo cambia la copia en memoria.

## Estados de la lista
- **Carga:** indicador circular mientras se espera la respuesta.
- **Éxito:** una tarjeta por cada tarea.
- **Vacío:** la consulta terminó bien con cero tareas; se muestra "Todavía no hay tareas para mostrar." y el botón Actualizar.
- **Error:** la consulta falló; se muestra el mensaje y el botón Reintentar.

Vacío y error son distintos: una lista vacía es una respuesta válida, y un error significa que no sabemos qué tareas hay.

## Manejo de errores y recuperación
El repositorio traduce cada error técnico a un `TaskFailure` con un mensaje entendible, y el ViewModel lo muestra en pantalla.

| Situación | Mensaje mostrado |
| --- | --- |
| Tiempo de espera agotado | El servidor tardó demasiado. |
| La API responde con un código HTTP de error | La API respondió con HTTP X. |
| No hay respuesta (sin internet) | Revisa tu conexión a internet. |
| Datos con formato inesperado | La API devolvió datos inesperados. |

**Cómo se provoca cada error:** con el modo avión activado y pulsando Actualizar (sin conexión), y cambiando temporalmente `/todos` por `/ruta-inexistente` en `TaskApiService` (HTTP 404). Ese cambio no se deja en el código.

Mientras se envía un POST, PATCH o DELETE, los botones se deshabilitan con la bandera `isSaving`, para evitar tareas duplicadas.

## Operaciones de escritura (CRUD)
- **Crear:** `POST /todos` con el título, `completed: false` y el `userId`.
- **Editar el título:** `PATCH /todos/:id`.
- **Eliminar:** `DELETE /todos/:id`, con un diálogo de confirmación.

La lista se actualiza solo después de que el servidor responde con éxito. Si una operación falla, se muestra un mensaje de error y no se anuncia éxito.

## Búsqueda y filtros
La lista permite buscar por título (sin distinguir mayúsculas) y activar "Solo pendientes". Ambas opciones se combinan, y "Limpiar filtros" recupera la lista completa.

- El filtro es una **lista derivada** (`visibleTasks`): solo cambia qué se muestra. La lista original no se modifica y no se vuelve a consultar la API.
- Si ninguna tarea coincide, se muestra "No hay resultados para estos filtros.".
- Accesibilidad: los botones de icono tienen `tooltip` y los íconos de estado llevan etiqueta semántica (Completada / Pendiente); el estado no depende solo del color.

## Preferencias locales
El nombre mostrado se guarda con `SharedPreferencesAsync` bajo la clave `user_name` y se recupera al cerrar y volver a abrir la app. Se edita en Configuración (botón de engranaje de la lista). Si no hay nada guardado, se muestra `Estudiante`.

Es una **preferencia local y no sensible**, no una sesión autenticada: la API de práctica no exige autenticación, así que no se guarda ningún token ni contraseña.

## Pruebas
```
dart format lib test
flutter analyze
flutter test
```

Las pruebas se ejecutan sin internet, porque usan un `FakeTaskRepository` en memoria.

| Archivo | Qué comprueba |
| --- | --- |
| `task_model_test.dart` | Conversión de JSON: `completed` a `isCompleted` y valores por defecto de `description` y `priority` |
| `tasks_view_model_test.dart` | Estado vacío, carga correcta, mensaje de un `TaskFailure` y error inesperado |
| `task_widgets_test.dart` | Validación del formulario, lista vacía y lista con error y Reintentar |
| `tasks_filter_test.dart` | Búsqueda sin distinguir mayúsculas, solo pendientes, combinación, cero resultados y limpiar |

## Capturas

| Lista | Detalle |
| --- | --- |
| ![Lista de tareas](docs/capturas/lista.png) | ![Detalle de una tarea](docs/capturas/detalle.png) |

| Formulario | Manejo de errores |
| --- | --- |
| ![Formulario de nueva tarea](docs/capturas/formulario.png) | ![Error con botón Reintentar](docs/capturas/error.png) |