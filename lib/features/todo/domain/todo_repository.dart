import 'todo.dart';

// [Repository 추상화] TodoRepository
//
// "Repository(저장소)"는 데이터를 어디에/어떻게 저장하고 불러올지를 책임지는 약속입니다.
// 여기서는 "어떻게"는 정하지 않고, "무엇을 할 수 있는지"만 정의합니다. (= 인터페이스)
//
// 왜 추상 클래스로 만들까요?
// - 화면(presentation)과 비즈니스 로직(usecase)은 이 "약속"에만 의존합니다.
// - 실제 구현(메모리, shared_preferences, 서버 등)은 나중에 자유롭게 갈아끼울 수 있습니다.
// - 5주차에는 메모리 구현, 6주차에는 shared_preferences 구현으로 바꿔도
//   이 인터페이스를 쓰는 코드는 한 줄도 고칠 필요가 없습니다.
abstract class TodoRepository {
  // 저장된 모든 할일을 불러옵니다.
  Future<List<Todo>> getTodos();

  // 새 할일을 추가합니다.
  Future<void> addTodo(Todo todo);

  // 완료/미완료 상태를 뒤집습니다.
  Future<void> toggleTodo(String id);

  // 할일을 삭제합니다.
  Future<void> removeTodo(String id);
}
