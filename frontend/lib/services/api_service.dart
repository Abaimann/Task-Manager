import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '../utils/constants.dart';

class ApiService {
  // Test connection
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.testConnection),
      ).timeout(ApiConstants.timeoutDuration);

      return json.decode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Get all tasks
  static Future<List<Task>> getTasks() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.readTasks),
      ).timeout(ApiConstants.timeoutDuration);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          List<Task> tasks = [];
          for (var item in data['data']) {
            tasks.add(Task.fromJson(item));
          }
          return tasks;
        }
      }
      return [];
    } catch (e) {
      print('Error getting tasks: $e');
      return [];
    }
  }

  // Get single task
  static Future<Task?> getTask(String id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.readSingleTask}?id=$id'),
      ).timeout(ApiConstants.timeoutDuration);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Task.fromJson(data['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error getting task: $e');
      return null;
    }
  }

  // Create task
  static Future<Map<String, dynamic>> createTask(Task task) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.createTask),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(task.toJson()),
      ).timeout(ApiConstants.timeoutDuration);

      return json.decode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating task: $e',
      };
    }
  }

  // Update task
  static Future<Map<String, dynamic>> updateTask(Task task) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConstants.updateTask),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(task.toJson()),
      ).timeout(ApiConstants.timeoutDuration);

      return json.decode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error updating task: $e',
      };
    }
  }

  // Delete task
  static Future<Map<String, dynamic>> deleteTask(String id) async {
    try {
      final response = await http.delete(
        Uri.parse(ApiConstants.deleteTask),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': id}),
      ).timeout(ApiConstants.timeoutDuration);

      return json.decode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error deleting task: $e',
      };
    }
  }

  // Toggle task completion
  static Future<Map<String, dynamic>> toggleTaskCompletion(Task task) async {
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      deadline: task.deadline,
      priority: task.priority,
      isCompleted: !task.isCompleted,
      hasReminder: task.hasReminder,
    );
    
    return await updateTask(updatedTask);
  }
}