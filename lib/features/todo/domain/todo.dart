// [도메인 모델] Todo
//
// "도메인(domain)"은 앱이 다루는 핵심 개념을 담는 영역입니다.
// 여기서는 화면 디자인이나 저장 방식과 상관없이, "할일이란 무엇인가?"만 정의합니다.
// - id: 할일을 구분하는 고유 값
// - title: 할일 내용
// - done: 완료 여부
//
// 이 클래스는 SharedPreferences 같은 저장 기술을 전혀 모릅니다.
// 그래서 나중에 저장 방식을 바꿔도 이 파일은 그대로 둘 수 있습니다.
class Todo {
  final String id;
  final String title;
  final bool done;

  const Todo({required this.id, required this.title, this.done = false});

  // 일부 값만 바꾼 "복사본"을 만드는 헬퍼.
  // Todo는 final 필드(불변)라서, 값을 바꾸려면 새 객체를 만들어야 합니다.
  Todo copyWith({String? id, String? title, bool? done}) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  // [JSON 직렬화] 객체 -> Map
  // SharedPreferences는 문자열만 저장할 수 있습니다.
  // 그래서 Todo를 Map으로 바꾼 뒤(jsonEncode로) 문자열로 만들어 저장합니다.
  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'done': done};
  }

  // [JSON 역직렬화] Map -> 객체
  // 저장된 문자열을 다시 Todo 객체로 되살릴 때 사용합니다.
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as String,
      title: map['title'] as String,
      done: map['done'] as bool,
    );
  }
}
