import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('carga tareas y deja de cargar', () async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Primera tarea',
          description: 'Descripción de prueba',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();

    expect(model.tasks.length, 1);
    expect(model.isLoading, isFalse);
    expect(model.errorMessage, isNull);
    expect(model.isEmpty, isFalse);
  });

  test('muestra el mensaje de un TaskFailure', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await model.loadTasks();

    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.tasks, isEmpty);
    expect(model.isLoading, isFalse);
  });

  test('un error desconocido muestra un mensaje genérico', () async {
    final model = TasksViewModel(
      FakeTaskRepository([], failure: StateError('algo raro')),
    );
    await model.loadTasks();

    expect(model.errorMessage, 'Ocurrió un problema inesperado.');
  });
}
