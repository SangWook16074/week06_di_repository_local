import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/todo/data/local_todo_repository.dart';
import 'features/todo/domain/todo_repository.dart';
import 'features/todo/domain/usecases/add_todo.dart';
import 'features/todo/domain/usecases/get_todos.dart';
import 'features/todo/domain/usecases/remove_todo.dart';
import 'features/todo/domain/usecases/toggle_todo.dart';
import 'features/todo/presentation/todo_cubit.dart';

// [DI 컨테이너] get_it
//
// DI(Dependency Injection, 의존성 주입)란?
// - 어떤 객체가 필요로 하는 "부품"을, 그 객체가 직접 만들지 않고 밖에서 넣어주는 방식입니다.
// - 5주차에는 main에서 손으로 Repository -> UseCase -> Cubit 순서로 일일이 조립했습니다.
//   (수동 주입) 부품이 늘어날수록 조립 코드가 길고 복잡해집니다.
// - 6주차에는 get_it이라는 "부품 보관소(컨테이너)"에 미리 등록해 두고,
//   필요할 때 getIt<타입>() 한 줄로 꺼내 씁니다. (자동 주입)
//
// getIt: 앱 전체에서 공유하는 단 하나의 보관소 인스턴스입니다.
final getIt = GetIt.instance;

// setupDi(): 앱 시작 시 한 번 호출해서 모든 부품을 보관소에 등록합니다.
// main()에서 runApp 전에 await로 호출합니다.
Future<void> setupDi() async {
  // 1) SharedPreferences 준비
  //    getInstance()는 Future라서 await가 필요합니다.
  //    그래서 setupDi()도 async 함수로 만들었습니다.
  final prefs = await SharedPreferences.getInstance();

  // [registerSingleton] "이미 만든 객체 하나를 계속 재사용"
  //  - 보관소에 들어 있는 그 인스턴스를 매번 똑같이 돌려줍니다.
  //  - SharedPreferences나 Repository처럼, 앱 내내 하나만 있으면 되는 것에 적합합니다.
  getIt.registerSingleton<SharedPreferences>(prefs);

  // Repository도 싱글톤. TodoRepository 타입으로 등록하면,
  // 꺼낼 때 getIt<TodoRepository>()로 "약속"만 보고 꺼낼 수 있습니다.
  getIt.registerSingleton<TodoRepository>(
    LocalTodoRepository(getIt<SharedPreferences>()),
  );

  // [registerLazySingleton] "처음 꺼낼 때 만들고, 그다음부터는 재사용"
  //  - registerSingleton과 비슷하지만, 실제로 필요할 때까지 생성을 미룹니다(지연 생성).
  //  - UseCase는 상태가 없어 싱글톤으로 둬도 안전하고, 가벼우니 lazy로 등록합니다.
  getIt.registerLazySingleton(() => GetTodos(getIt<TodoRepository>()));
  getIt.registerLazySingleton(() => AddTodo(getIt<TodoRepository>()));
  getIt.registerLazySingleton(() => ToggleTodo(getIt<TodoRepository>()));
  getIt.registerLazySingleton(() => RemoveTodo(getIt<TodoRepository>()));

  // [registerFactory] "꺼낼 때마다 새 객체를 만든다"
  //  - getIt<TodoCubit>()를 호출할 때마다 매번 새 Cubit을 생성합니다.
  //  - Cubit/Bloc은 화면 생명주기에 묶이고, 화면이 닫히면 close 되므로,
  //    화면이 새로 열릴 때마다 "새것"을 주는 factory가 알맞습니다.
  getIt.registerFactory(
    () => TodoCubit(
      getTodos: getIt<GetTodos>(),
      addTodo: getIt<AddTodo>(),
      toggleTodo: getIt<ToggleTodo>(),
      removeTodo: getIt<RemoveTodo>(),
    ),
  );
}
