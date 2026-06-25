import 'dart:convert'; // jsonEncode / jsonDecode 사용

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/todo.dart';
import '../domain/todo_repository.dart';

// [Repository 구현체] LocalTodoRepository
//
// domain의 TodoRepository "약속"을 shared_preferences로 실제 구현합니다.
// 5주차에서는 List를 메모리에만 들고 있었기 때문에, 앱을 끄면 데이터가 사라졌습니다.
// 6주차에서는 shared_preferences에 저장하므로 앱을 껐다 켜도 데이터가 유지됩니다.
//
// shared_preferences는 작은 키-값 데이터를 기기에 저장하는 도구입니다.
// 문자열/숫자/불리언 등 단순 값만 저장할 수 있어서,
// 할일 "목록(List)"은 다음과 같이 변환해서 저장합니다.
//   List<Todo> -> List<Map> -> jsonEncode -> 문자열 1개로 저장
//   불러올 때는 반대로: 문자열 -> jsonDecode -> List<Map> -> List<Todo>
class LocalTodoRepository implements TodoRepository {
  // 저장할 때 사용할 "키". 이 키로 값을 넣고 빼냅니다.
  static const String _storageKey = 'todos';

  final SharedPreferences prefs;

  // SharedPreferences 인스턴스를 밖에서 주입받습니다(생성자 주입).
  // 이렇게 하면 이 클래스가 직접 SharedPreferences를 초기화하지 않아도 되고,
  // di.dart에서 한 번 만든 인스턴스를 재사용할 수 있습니다.
  LocalTodoRepository(this.prefs);

  // [내부 헬퍼] 현재 저장된 할일 목록을 읽어옵니다.
  List<Todo> _read() {
    final raw = prefs.getString(_storageKey);
    // 저장된 적이 없으면(null) 빈 목록을 돌려줍니다.
    if (raw == null || raw.isEmpty) return [];

    // 문자열 -> List<dynamic> -> List<Todo>
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => Todo.fromMap(e as Map<String, dynamic>)).toList();
  }

  // [내부 헬퍼] 할일 목록을 통째로 저장합니다.
  Future<void> _write(List<Todo> todos) async {
    // List<Todo> -> List<Map> -> 문자열
    final encoded = jsonEncode(todos.map((t) => t.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  @override
  Future<List<Todo>> getTodos() async => _read();

  @override
  Future<void> addTodo(Todo todo) async {
    final todos = _read();
    todos.add(todo);
    await _write(todos);
  }

  @override
  Future<void> toggleTodo(String id) async {
    final todos = _read();
    final updated = todos
        .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
        .toList();
    await _write(updated);
  }

  @override
  Future<void> removeTodo(String id) async {
    final todos = _read();
    todos.removeWhere((t) => t.id == id);
    await _write(todos);
  }
}
