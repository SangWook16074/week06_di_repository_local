import '../todo_repository.dart';

// [UseCase] 할일 삭제하기
class RemoveTodo {
  final TodoRepository repository;

  RemoveTodo(this.repository);

  Future<void> call(String id) => repository.removeTodo(id);
}
