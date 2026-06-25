# Week 06 · DI · Repository · 로컬 영속성

<!-- repo-banner -->
> 📦 이 저장소는 [**Flutter 12주 코드랩**](https://github.com/SangWook16074) 시리즈의 한 챕터입니다.
> 루트 저장소에서 git submodule로 묶여 있으며, 단독으로도 실행됩니다.
>
> ```bash
> flutter pub get && flutter run
> ```

5주차의 "할일" 앱을 한 단계 발전시킵니다.
- 저장 방식: **메모리 → shared_preferences(로컬 저장소)** 로 변경 → 앱을 껐다 켜도 할일이 남습니다.
- 조립 방식: **손으로 직접 주입 → get_it(DI)로 자동화** → main이 깔끔해집니다.

---

## 🎯 목표

- **DI(의존성 주입)** 가 무엇이고 왜 편한지 이해합니다.
- **get_it** 으로 부품(Repository·UseCase·Cubit)을 등록하고 꺼내 쓰는 법을 익힙니다.
- **Repository 패턴** 으로 "저장 방식"과 "화면"을 분리합니다.
- **shared_preferences** 로 데이터를 기기에 저장해, 앱을 재시작해도 유지되게 만듭니다.

---

## 🧰 사전 준비

- Flutter SDK 설치 (`flutter --version`으로 확인)
- 5주차("할일" 예제)를 한 번 따라가 본 경험이 있으면 좋습니다.
- 사용하는 패키지 3개:
  - `flutter_bloc` — Cubit으로 화면 상태 관리
  - `get_it` — DI 컨테이너(부품 보관소)
  - `shared_preferences` — 로컬 저장소

```bash
flutter pub add flutter_bloc get_it shared_preferences
flutter pub get
```

---

## 🪜 단계별 따라가기

### ① get_it이란? 왜 DI인가?

화면(`TodoCubit`)이 동작하려면 `UseCase`가 필요하고, `UseCase`는 `Repository`가 필요하고,
`Repository`는 `SharedPreferences`가 필요합니다. 이 "부품의 연결"을 **의존성**이라고 합니다.

5주차에는 이 연결을 **손으로** 했습니다.

```dart
// 5주차 방식(수동 주입): main에서 순서대로 조립
final prefs = await SharedPreferences.getInstance();
final repo = LocalTodoRepository(prefs);
final getTodos = GetTodos(repo);
final addTodo = AddTodo(repo);
// ... UseCase가 늘어날수록 길어짐 ...
final cubit = TodoCubit(getTodos: getTodos, addTodo: addTodo, /* ... */);
```

부품이 많아질수록 조립 코드가 길고, 어디서 무엇을 만드는지 추적하기 힘듭니다.

**get_it** 은 부품을 미리 "보관소"에 등록해 두고, 필요할 때 한 줄로 꺼내 쓰게 해줍니다.

```dart
// 6주차 방식(자동 주입): 등록해 두면 한 줄로 꺼냄
final cubit = getIt<TodoCubit>();
```

> ✅ 체크포인트: DI는 "내가 쓸 부품을 내가 만들지 않고, 밖에서 받아 쓰는 것"입니다.

### ② setupDi로 부품 등록하기 (`lib/di.dart`)

`setupDi()` 안에서 보관소(`getIt`)에 부품을 등록합니다. 등록 방식이 3가지 있습니다.

| 등록 방식 | 의미 | 어디에 쓰나 |
| --- | --- | --- |
| `registerSingleton` | 미리 만든 객체 1개를 계속 재사용 | SharedPreferences, Repository |
| `registerLazySingleton` | 처음 꺼낼 때 만들고 그 뒤 재사용(지연 생성) | UseCase |
| `registerFactory` | 꺼낼 때마다 **새 객체** 생성 | Cubit/Bloc(화면마다 새것) |

```dart
final getIt = GetIt.instance;

Future<void> setupDi() async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerSingleton<TodoRepository>(
    LocalTodoRepository(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton(() => GetTodos(getIt<TodoRepository>()));
  // ... 나머지 UseCase ...
  getIt.registerFactory(() => TodoCubit(/* UseCase 주입 */));
}
```

> ✅ 체크포인트: Cubit은 화면이 닫히면 `close`되므로, 화면이 열릴 때마다 새것을 주는 `registerFactory`가 알맞습니다.

### ③ shared_preferences로 Repository 구현 (`lib/features/todo/data/local_todo_repository.dart`)

shared_preferences는 **문자열 같은 단순 값**만 저장합니다. 그래서 할일 "목록"은 JSON으로 바꿔 저장합니다.

```
저장:   List<Todo> → List<Map> → jsonEncode → 문자열 1개로 저장
불러오기: 문자열 → jsonDecode → List<Map> → List<Todo>
```

`Todo`에 `toMap()` / `fromMap()`을 만들어 두면 변환이 간단해집니다.

> ✅ 체크포인트: `TodoRepository`(약속)는 그대로 두고 구현만 바꿨기 때문에, 화면·Cubit 코드는 한 줄도 안 고쳐도 됩니다.

### ④ 앱을 재시작해도 유지되게 하기 (`lib/main.dart`)

`SharedPreferences`는 Flutter 엔진과 통신하므로, `runApp` 전에 바인딩 초기화가 필요합니다.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 1) 바인딩 초기화
  await setupDi();                            // 2) 부품 등록(저장소 준비)
  runApp(const MyApp());
}
```

이제 할일을 추가하면 기기에 저장되고, **앱을 완전히 종료한 뒤 다시 켜도 그대로 남아 있습니다.**

> ⚠️ 흔한 오류: `WidgetsFlutterBinding.ensureInitialized()`를 빼먹으면
> `SharedPreferences.getInstance()`에서 "Binding has not yet been initialized" 류의 에러가 납니다.
> 또, `await setupDi()`를 기다리지 않고 `runApp`을 먼저 호출하면, 화면이 부품을 꺼낼 때
> "등록되지 않았다"는 get_it 에러가 날 수 있습니다.

---

## ▶️ 실행

```bash
flutter pub get
flutter analyze   # → No issues found! 이 나와야 합니다
flutter run
```

**로컬 저장 확인 방법**
1. 앱을 실행하고 할일을 몇 개 추가합니다.
2. 앱을 **완전히 종료**합니다. (백그라운드 스와이프 종료 / 시뮬레이터 재시작)
3. 다시 `flutter run` 또는 앱을 켭니다. → 추가했던 할일이 **그대로 남아 있으면 성공!**

> ℹ️ 테스트(`flutter test`)는 **12주차**에서 다룹니다. 지금은 직접 손으로 동작을 확인하는 데 집중하세요.

---

## 🚀 도전 과제

1. **할일 수정 기능**: `TodoRepository`에 `updateTitle(id, newTitle)`을 추가하고,
   UseCase·Cubit·화면(길게 누르면 수정 다이얼로그)까지 연결해 보세요.
2. **완료한 할일 일괄 삭제**: "완료된 항목 모두 지우기" 버튼을 만들어 보세요.
   (Repository에 `clearCompleted()`를 추가하고 DI에 UseCase 등록)
3. **저장소 갈아끼우기 실험**: `LocalTodoRepository` 대신 메모리에만 저장하는
   `InMemoryTodoRepository`를 만들고, `di.dart`에서 **등록 한 줄만** 바꿔 보세요.
   화면 코드를 전혀 안 고쳐도 동작이 바뀌는 것을 확인하면 Repository 패턴의 장점을 체감할 수 있습니다.

---

## 📚 함께 보기

- 전체 아키텍처 개요: [../docs/architecture.md](../docs/architecture.md)
