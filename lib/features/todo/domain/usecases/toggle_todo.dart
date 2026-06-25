import '../todo_repository.dart';

// [UseCase] 완료/미완료 토글하기
class ToggleTodo {
  final TodoRepository repository;

  ToggleTodo(this.repository);

  Future<void> call(String id) => repository.toggleTodo(id);
}
