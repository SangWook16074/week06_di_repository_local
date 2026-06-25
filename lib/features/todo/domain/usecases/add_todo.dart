import '../todo.dart';
import '../todo_repository.dart';

// [UseCase] 할일 추가하기
class AddTodo {
  final TodoRepository repository;

  AddTodo(this.repository);

  Future<void> call(Todo todo) => repository.addTodo(todo);
}
