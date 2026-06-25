import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/todo.dart';
import '../domain/usecases/add_todo.dart';
import '../domain/usecases/get_todos.dart';
import '../domain/usecases/remove_todo.dart';
import '../domain/usecases/toggle_todo.dart';
import 'todo_state.dart';

// [Cubit] 화면의 "두뇌"
//
// Cubit은 flutter_bloc이 제공하는 가벼운 상태 관리 도구입니다.
// 화면에서 일어난 일(버튼 클릭 등)을 받아 UseCase를 실행하고,
// 그 결과로 새 TodoState를 emit(방출)하면 화면이 자동으로 다시 그려집니다.
//
// 핵심: Cubit은 UseCase에만 의존합니다.
// "shared_preferences에 어떻게 저장하는지"는 전혀 모릅니다. (관심사 분리)
class TodoCubit extends Cubit<TodoState> {
  final GetTodos getTodos;
  final AddTodo addTodo;
  final ToggleTodo toggleTodo;
  final RemoveTodo removeTodo;

  // 필요한 UseCase들을 생성자로 주입받습니다.
  // 이 UseCase들은 di.dart(get_it)가 알아서 만들어 넣어줍니다.
  TodoCubit({
    required this.getTodos,
    required this.addTodo,
    required this.toggleTodo,
    required this.removeTodo,
  }) : super(TodoState.initial());

  // 저장된 할일을 불러와 화면에 반영합니다.
  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final todos = await getTodos();
    emit(state.copyWith(loading: false, todos: todos));
  }

  // 새 할일을 추가한 뒤 목록을 다시 불러옵니다.
  Future<void> add(String title) async {
    if (title.trim().isEmpty) return; // 빈 제목은 무시
    final todo = Todo(
      // 간단히 시각을 id로 사용합니다(입문용). 실무에선 uuid 등을 씁니다.
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
    );
    await addTodo(todo);
    await load();
  }

  // 완료/미완료를 뒤집은 뒤 목록을 다시 불러옵니다.
  Future<void> toggle(String id) async {
    await toggleTodo(id);
    await load();
  }

  // 삭제한 뒤 목록을 다시 불러옵니다.
  Future<void> remove(String id) async {
    await removeTodo(id);
    await load();
  }
}
