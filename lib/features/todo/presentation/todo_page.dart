import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di.dart';
import 'todo_cubit.dart';
import 'todo_state.dart';

// [화면] 할일 목록 페이지
//
// 이 위젯은 "그리기"에만 집중합니다.
// - 저장/불러오기 같은 일은 Cubit에게 시키고,
// - Cubit이 보내주는 TodoState를 받아 화면을 그립니다.
class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider: 이 화면에 Cubit을 공급합니다.
    // get_it(getIt)에서 미리 만들어 둔 TodoCubit을 꺼내와 사용합니다.
    // create 안에서 load()를 호출해 저장된 할일을 바로 불러옵니다.
    return BlocProvider(
      create: (_) => getIt<TodoCubit>()..load(),
      child: const _TodoView(),
    );
  }
}

class _TodoView extends StatelessWidget {
  const _TodoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('할일 (로컬 저장)')),
      // BlocBuilder: TodoState가 바뀔 때마다 화면을 다시 그립니다.
      body: BlocBuilder<TodoCubit, TodoState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.todos.isEmpty) {
            return const Center(child: Text('할일이 없어요. 아래 + 버튼으로 추가해 보세요!'));
          }
          return ListView.builder(
            itemCount: state.todos.length,
            itemBuilder: (context, index) {
              final todo = state.todos[index];
              return ListTile(
                leading: Checkbox(
                  value: todo.done,
                  onChanged: (_) => context.read<TodoCubit>().toggle(todo.id),
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context.read<TodoCubit>().remove(todo.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // 할일 추가 다이얼로그.
  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    // 다이얼로그 안에서도 같은 Cubit을 쓰기 위해 미리 참조를 받아둡니다.
    final cubit = context.read<TodoCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('할일 추가'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: '무엇을 할까요?'),
            onSubmitted: (value) {
              cubit.add(value);
              Navigator.pop(dialogContext);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                cubit.add(controller.text);
                Navigator.pop(dialogContext);
              },
              child: const Text('추가'),
            ),
          ],
        );
      },
    );
  }
}
