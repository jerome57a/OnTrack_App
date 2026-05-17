import 'package:flutter/material.dart';
import 'api_service.dart';
import 'task.dart';

void main() {
  runApp(const OnTrackApp());
}

class OnTrackApp extends StatelessWidget {
  const OnTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OnTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Modernized Color Theme
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        
        // Soft gray background makes white cards pop
        scaffoldBackgroundColor: Colors.grey[100], 
        useMaterial3: true,
        
        // Using CardThemeData with decimals for strict Flutter versions
        cardTheme: CardThemeData(
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      home: const TaskListScreen(),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late Future<List<Task>> futureTasks;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureTasks = apiService.fetchTasks();
  }

  void _refreshTasks() {
    setState(() {
      futureTasks = apiService.fetchTasks();
    });
  }

  // --- REUSABLE DATE & TIME PICKER ---
  Future<void> _pickDateTime(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null && context.mounted) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        DateTime fullDateTime = DateTime(
          pickedDate.year, pickedDate.month, pickedDate.day,
          pickedTime.hour, pickedTime.minute
        );
        String formatted = "${fullDateTime.year}-${fullDateTime.month.toString().padLeft(2, '0')}-${fullDateTime.day.toString().padLeft(2, '0')} "
                         "${fullDateTime.hour.toString().padLeft(2, '0')}:${fullDateTime.minute.toString().padLeft(2, '0')}:00";
        controller.text = formatted;
      }
    }
  }

  // --- POPUP: ADD NEW TASK ---
  void _showAddTaskDialog(BuildContext context) {
    TextEditingController titleController = TextEditingController();
    TextEditingController descController = TextEditingController();
    TextEditingController dateController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text('Add New Task', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Task Title')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Date & Time', hintText: 'Tap to pick', suffixIcon: Icon(Icons.calendar_today)),
                onTap: () => _pickDateTime(context, dateController),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                String finalDate = dateController.text.isEmpty ? '2026-12-31 12:00:00' : dateController.text;
                await apiService.addTask(titleController.text, descController.text, finalDate);
                if (context.mounted) Navigator.pop(context);
                _refreshTasks();
              },
              child: const Text('Save Task'),
            ),
          ],
        );
      }
    );
  }

  // --- POPUP: EDIT/VIEW TASK ---
  void _showEditTaskDialog(BuildContext context, Task task) {
    TextEditingController titleController = TextEditingController(text: task.title);
    TextEditingController descController = TextEditingController(text: task.description);
    TextEditingController dateController = TextEditingController(text: task.deadline.toString().substring(0, 16) + ":00");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text('Edit Task', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Task Title')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Date & Time', suffixIcon: Icon(Icons.calendar_today)),
                onTap: () => _pickDateTime(context, dateController),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await apiService.editTask(task.id, titleController.text, descController.text, dateController.text);
                if (context.mounted) Navigator.pop(context);
                _refreshTasks();
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task updated!'), backgroundColor: Colors.green),
                  );
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- BEAUTIFIED APP BAR ---
      appBar: AppBar(
        toolbarHeight: 80, 
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.0)),
        ),
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.track_changes, size: 36, color: Colors.white), 
            SizedBox(width: 10),
            Text(
              'OnTrack',
              style: TextStyle(
                fontWeight: FontWeight.w900, 
                letterSpacing: 1.5, 
                fontSize: 28,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Task>>(
        future: futureTasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            
            // --- BEAUTIFIED EMPTY STATE ---
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'You are all caught up!',
                    style: TextStyle(fontSize: 20, color: Colors.grey[600], fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add a task.',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          List<Task> tasks = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                Task task = tasks[index];
                
                // --- BEAUTIFIED TASK CARDS ---
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    onTap: () => _showEditTaskDialog(context, task),
                    
                    leading: Transform.scale(
                      scale: 1.2, 
                      child: Checkbox(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)), 
                        activeColor: Theme.of(context).colorScheme.primary,
                        value: task.isCompleted,
                        onChanged: (bool? value) async {
                          if (value != null) {
                            await apiService.updateTaskStatus(task.id, value);
                            _refreshTasks();
                          }
                        },
                      ),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: task.isCompleted ? FontWeight.normal : FontWeight.bold,
                        color: task.isCompleted ? Colors.grey : Colors.black87,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          // Expanded prevents the text from breaking the screen layout!
                          Expanded(
                            child: Text(
                              task.deadline.toString().substring(0, 16),
                              style: TextStyle(color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis, 
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // --- UPDATED EDIT BUTTON COLOR ---
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blueGrey[500]), 
                          onPressed: () => _showEditTaskDialog(context, task),
                        ),
                        // --- UPDATED DELETE BUTTON COLOR ---
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: Colors.red[500]), 
                          onPressed: () async {
                            try {
                              await apiService.deleteTask(task.id);
                              _refreshTasks();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Task deleted successfully!'), backgroundColor: Colors.green)
                                );
                              }
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      
      // --- BEAUTIFIED FLOATING ACTION BUTTON ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 4.0,
      ),
    );
  }
}