import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  Future<TasksViewModel> buildModel() async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Preparar demo',
          description: 'a',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        const Task(
          id: 2,
          title: 'Estudiar MVVM',
          description: 'b',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        const Task(
          id: 3,
          title: 'Preparar informe',
          description: 'c',
          priority: 'Baja',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();
    return model;
  }

  test('busca por título sin distinguir mayúsculas', () async {
    final model = await buildModel();
    model.setQuery('PREPARAR');

    expect(model.visibleTasks.length, 2);
  });

  test('solo pendientes oculta las completadas', () async {
    final model = await buildModel();
    model.setOnlyPending(true);

    expect(model.visibleTasks.length, 2);
    expect(model.visibleTasks.every((task) => !task.isCompleted), isTrue);
  });

  test('combina texto y solo pendientes', () async {
    final model = await buildModel();
    model.setQuery('informe');
    model.setOnlyPending(true);

    expect(model.visibleTasks.length, 1);
    expect(model.visibleTasks.first.id, 3);
  });

  test('cero resultados y limpiar recupera la lista completa', () async {
    final model = await buildModel();
    model.setQuery('zzz');
    expect(model.visibleTasks, isEmpty);

    model.clearFilters();
    expect(model.visibleTasks.length, 3);
    expect(model.query, '');
    expect(model.onlyPending, isFalse);
  });

  test('filtrar no borra las tareas originales', () async {
    final model = await buildModel();
    model.setQuery('zzz');

    expect(model.tasks.length, 3);
  });
}
