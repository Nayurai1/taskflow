# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/Nayurai1/taskflow
- APK: [taskflow-release.apk](taskflow-release.apk) (en esta misma carpeta `docs` del repositorio)
- Problema que resuelve: los estudiantes necesitan organizar sus actividades académicas y saber cuáles faltan. TaskFlow permite listar, buscar, filtrar, crear, editar y eliminar tareas desde el celular, y recuerda el nombre del usuario entre sesiones.
- Usuario objetivo: estudiante que planifica entregas semanales.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/lista.png)
Lista de tareas cargada desde la API, con búsqueda por título y el filtro "Solo pendientes".

![Detalle de una tarea](capturas/detalle.png)
Detalle de la tarea elegida, con las acciones de marcar, editar y eliminar.

![Formulario y validación](capturas/formulario.png)
Formulario de nueva tarea, con validación del título.

![Error recuperable y Reintentar](capturas/error.png)
Mensaje de error cuando no hay conexión, con el botón Reintentar para recuperar la lista.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API. Las pantallas dibujan el estado, `TasksViewModel` lo guarda y avisa los cambios (con Provider), el repositorio define el contrato de datos y `TaskApiService` hace las llamadas HTTP con Dio.
- API y endpoints utilizados: JSONPlaceholder (`https://jsonplaceholder.typicode.com`). `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/:id` para editar y `DELETE /todos/:id` para eliminar.
- Flujo comprobado: listar tareas, abrir el detalle, crear, editar y eliminar una tarea, provocar un error sin conexión y recuperarse con Reintentar, buscar y filtrar, y guardar el nombre del usuario en Configuración.
- Pruebas: `flutter analyze` sin problemas y `flutter test` con 14 pruebas pasando, sin conexión a internet (modelo, ViewModel, formulario, lista y filtros).
- Limitación conocida: JSONPlaceholder simula las escrituras. Responde como si guardara, pero no conserva los cambios; al actualizar la lista o reiniciar la app, los datos vuelven a su valor original. Además, la API no tiene descripción ni prioridad, así que esos campos se manejan solo de forma local