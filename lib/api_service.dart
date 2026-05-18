import 'dart:convert';
import 'package:http/http.dart' as http;
import 'task.dart'; 

class ApiService {
  // Your specific computer's IP address on your Wi-Fi network
  // Update this line in lib/api_service.dart
static const String baseUrl = 'http://10.210.3.95/ontrack';

  // 1. READ: Fetch all tasks
  Future<List<Task>> fetchTasks() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_tasks.php'));
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((task) => Task.fromJson(task)).toList();
      } else {
        throw Exception('Failed to load tasks');
      }
    } catch (e) {
      throw Exception('Error connecting to API: $e');
    }
  }

  // 2. UPDATE: Change completion status
  Future<void> updateTaskStatus(int id, bool isCompleted) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_task.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'id': id,
          'is_completed': isCompleted ? 1 : 0, 
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update task');
      }
    } catch (e) {
      throw Exception('Error updating task: $e');
    }
  }

  // 3. CREATE: Add a brand new task
  Future<void> addTask(String title, String description, String deadline) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_task.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'title': title,
          'description': description,
          'deadline': deadline,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to add new task');
      }
    } catch (e) {
      throw Exception('Error adding task: $e');
    }
  }
  // 5. EDIT: Update a task's text and time
  Future<void> editTask(int id, String title, String description, String deadline) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/edit_task.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'id': id,
          'title': title,
          'description': description,
          'deadline': deadline,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to edit task');
      }
    } catch (e) {
      throw Exception('Error editing task: $e');
    }
  }

  // 4. DELETE: Remove a task permanently
  Future<void> deleteTask(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_task.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({'id': id}),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to delete task');
      }
    } catch (e) {
      throw Exception('Error deleting task: $e');
    }
  }
}