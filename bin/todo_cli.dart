import 'dart:convert';
import 'dart:io';

class Todo{
  int id;
  String title;
  bool isDone;

  Todo({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  Map<String, dynamic> toJson(){
    return {
      'id':id,
      'title':title,
      'isDone':isDone,
    };
  }

  factory Todo.fromJson(Map<String,dynamic> json){
    return Todo(
      id: json['id'],
      title: json['title'],
      isDone: json['isDone'],
    );
  }
}

class TodoService {

 final String filePath = 'todos.json';
 Future<List<Todo>> loadTodos() async {
  final file = File(filePath);

  if (!await file.exists()){
    return [];
  }

  final content = await file.readAsString();
  final List data = jsonDecode(content);

  return data.map((e) => Todo.fromJson(e)).toList();
 } 

 Future<void> saveTodos(List<Todo> todos) async {
  final file = File(filePath);
  final data = todos.map((e) => e.toJson()).toList();
  await file.writeAsString(jsonEncode(data));
 }
}

void main(List<String> arguments) async {
  final service = TodoService();

  if (arguments.isEmpty) {
    printUsage();
    return;
  }

  final command = arguments[0];
  final todos = await service.loadTodos();

  switch (command) {
    case 'add':
      final title = arguments.sublist(1).join(' ');
      if (title.isEmpty) {
        print('Vui lòng nhập nội dung todo');
        return;
      }
      final newTodo = Todo(
        id: todos.isEmpty ? 1 : todos.last.id + 1,
        title: title,
      );
      todos.add(newTodo);
      await service.saveTodos(todos);
      print('Đã thêm todo');
      break;

    case 'list':
      if (todos.isEmpty) {
        print('Danh sách trống');
        return;
      }
      for (var todo in todos) {
        print('${todo.id}. ${todo.title}');
      }
      break;

    case 'delete':
      final id = int.tryParse(arguments[1]);
      todos.removeWhere((t) => t.id == id);
      await service.saveTodos(todos);
      print('Đã xóa todo $id');
      break;

    default:
      printUsage();
  }
}

void printUsage() {
  print('''
 Todo CLI App
Commands:
  add <title>     Thêm todo
  list            Xem danh sách
  delete <id>     Xóa todo
''');
}
