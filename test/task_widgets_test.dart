import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

Widget _app(TasksViewModel model, Widget home) {
  return ChangeNotifierProvider<TasksViewModel>.value(
    value: model,
    child: MaterialApp(home: home),
  );
}

void main() {
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await tester.pumpWidget(_app(model, const TaskFormScreen()));

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título para la tarea.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    await tester.pumpWidget(_app(model, const TaskListScreen()));

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista muestra el error y el botón Reintentar', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('El servidor tardó demasiado.'),
      ),
    );
    await model.loadTasks();
    await tester.pumpWidget(_app(model, const TaskListScreen()));

    expect(find.text('El servidor tardó demasiado.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
