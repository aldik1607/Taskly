import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

enum LoadingState { idle, loading, success, error }

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  LoadingState _state = LoadingState.idle;
  String _errorMessage = '';
  int _nextId = 1000;

  List<Task> get tasks => _tasks;
  LoadingState get state => _state;
  String get errorMessage => _errorMessage;

  Future<void> fetchTasks() async {
    _state = LoadingState.loading;
    notifyListeners();

    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/todos?_limit=20'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _tasks = data.map((json) => Task.fromJson(json)).toList();
        _state = LoadingState.success;
      } else {
        _errorMessage = 'Ошибка сервера: ${response.statusCode}';
        _state = LoadingState.error;
      }
    } catch (e) {
      _errorMessage = 'Нет соединения с интернетом. Проверьте подключение.';
      _state = LoadingState.error;
    }

    notifyListeners();
  }

  void toggleTask(int id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(completed: !_tasks[index].completed);
      notifyListeners();
    }
  }

  void removeTask(int id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void addTask(String title, Priority priority) {
    final task = Task(
      id: _nextId++,
      title: title,
      completed: false,
      priority: priority,
    );
    _tasks.insert(0, task);
    notifyListeners();
  }
}
