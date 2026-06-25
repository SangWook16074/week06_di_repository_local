import 'package:flutter/material.dart';

import 'di.dart';
import 'features/todo/presentation/todo_page.dart';

// [앱 진입점] main()
//
// 6주차의 핵심: runApp 전에 DI 준비를 끝내야 합니다.
//
// 1) WidgetsFlutterBinding.ensureInitialized()
//    - main()에서 runApp 전에 Flutter 엔진과 통신하는 코드(예: SharedPreferences)를
//      쓰려면, 먼저 Flutter 바인딩을 초기화해야 합니다.
//    - 이 줄이 없으면 SharedPreferences.getInstance()에서 에러가 납니다.
//
// 2) await setupDi()
//    - get_it 보관소에 SharedPreferences, Repository, UseCase, Cubit을 모두 등록합니다.
//    - SharedPreferences 준비가 끝날 때까지 기다려야 하므로 await가 필요합니다.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDi();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week06 DI · Repository · Local',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // 화면은 TodoPage 하나만 둡니다. 나머지 조립은 di.dart가 담당합니다.
      home: const TodoPage(),
    );
  }
}
