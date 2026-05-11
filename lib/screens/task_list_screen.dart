import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/task.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() =>
      _TaskListScreenState();
}

class _TaskListScreenState
    extends State<TaskListScreen> {

  List<Task> tasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      final db = await DatabaseHelper.instance.database;
      List<Map<String, dynamic>> maps = await db.query('tasks');
      
      setState(() {
        tasks = List.generate(maps.length, (i) => Task.fromMap(maps[i]));
        isLoading = false;
      });
    } catch (e) {
      print('Error loading tasks: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> updateTaskStatus(Task task, bool completed) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.update(
        'tasks',
        {'is_completed': completed ? 1 : 0},
        where: 'id = ?',
        whereArgs: [task.id],
      );

      // Refresh list
      loadTasks();
    } catch (e) {
      print('Error updating task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A9B7F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Tugas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4A9B7F),
              ),
            )
          : tasks.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada daftar tugas disini',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    bool isImportant = task.category == 'important';
                    bool isCompleted = task.isCompleted == 1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              // Checkbox
                              Checkbox(
                                value: isCompleted,
                                activeColor:
                                    isImportant ? const Color(0xFFE74C3C) : const Color(0xFF4CAF50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                onChanged: (value) {
                                  if (value != null) {
                                    updateTaskStatus(task, value);
                                  }
                                },
                              ),

                              const SizedBox(width: 12),

                              // Task Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title
                                    Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: isCompleted
                                            ? const Color(0xFFBDC3C7)
                                            : const Color(0xFF2C3E50),
                                        decoration: isCompleted
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    // Date & Category
                                    Row(
                                      children: [
                                        Text(
                                          task.dueDate,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF95A5A6),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isImportant
                                                ? const Color(0xFFE74C3C).withOpacity(0.1)
                                                : const Color(0xFF4CAF50).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isImportant
                                                    ? Icons.arrow_forward_ios
                                                    : Icons.arrow_forward_ios,
                                                size: 10,
                                                color: isImportant
                                                    ? const Color(0xFFE74C3C)
                                                    : const Color(0xFF4CAF50),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                isImportant ? 'Penting' : 'Biasa',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: isImportant
                                                      ? const Color(0xFFE74C3C)
                                                      : const Color(0xFF4CAF50),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Arrow Icon
                              // onTap: () => _showDeleteConfirm(context, task),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: isImportant
                                    ? const Color(0xFFE74C3C)
                                    : const Color(0xFF4CAF50),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  // void _showDeleteConfirm(BuildContext context, Task task) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         title: const Text(
  //           'Hapus Tugas',
  //           style: TextStyle(
  //             fontSize: 18,
  //             fontWeight: FontWeight.bold,
  //             color: Color(0xFF2C3E50),
  //           ),
  //         ),
  //         content: const Text(
  //           'Anda yakin ingin menghapus tugas ini?',
  //           style: TextStyle(
  //             fontSize: 14,
  //             color: Color(0xFF7F8C8D),
  //           ),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text(
  //               'Batal',
  //               style: TextStyle(
  //                 color: Color(0xFF7F8C8D),
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ),
  //           TextButton(
  //             onPressed: () async {
  //               Navigator.pop(context);
  //               await deleteTask(task.id!);
  //               loadTasks();
  //             },
  //             child: const Text(
  //               'Hapus',
  //               style: TextStyle(
  //                 color: Color(0xFFE74C3C),
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  //
  // Future<void> deleteTask(int taskId) async {
  //   try {
  //     final db = await DatabaseHelper.instance.database;
  //     await db.delete(
  //       'tasks',
  //       where: 'id = ?',
  //       whereArgs: [taskId],
  //     );
  //   } catch (e) {
  //     print('Error deleting task: $e');
  //   }
  // }
}