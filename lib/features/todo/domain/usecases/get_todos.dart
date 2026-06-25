import '../todo.dart';
import '../todo_repository.dart';

// [UseCase] 할일 목록 가져오기
//
// "UseCase(유스케이스)"는 앱이 하는 하나의 동작을 나타냅니다. ("할일을 불러온다")
// 지금은 Repository를 그대로 호출하기만 해서 단순해 보이지만,
// 나중에 "정렬", "필터", "권한 확인" 같은 규칙이 생기면 여기에 모읍니다.
//
// 입문 단계에서는 "동작 하나 = 클래스 하나"라는 구조를 익히는 것이 목적입니다.
class GetTodos {
  final TodoRepository repository;

  GetTodos(this.repository);

  // call()을 정의하면 객체를 함수처럼 호출할 수 있습니다. 예) getTodos()
  Future<List<Todo>> call() => repository.getTodos();
}
