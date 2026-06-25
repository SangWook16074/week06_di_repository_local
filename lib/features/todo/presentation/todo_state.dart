import '../domain/todo.dart';

// [상태(State)] 화면이 그릴 "현재 상황"을 담는 객체
//
// Cubit은 이 State를 화면에 흘려보냅니다. 화면은 State만 보고 UI를 그립니다.
// - loading: 데이터를 불러오는 중인지
// - todos: 현재 할일 목록
class TodoState {
  final bool loading;
  final List<Todo> todos;

  const TodoState({this.loading = false, this.todos = const []});

  // 처음 화면이 뜰 때의 기본 상태(로딩 중).
  factory TodoState.initial() => const TodoState(loading: true);

  // 일부 값만 바꾼 새 상태를 만드는 헬퍼.
  TodoState copyWith({bool? loading, List<Todo>? todos}) {
    return TodoState(
      loading: loading ?? this.loading,
      todos: todos ?? this.todos,
    );
  }
}
