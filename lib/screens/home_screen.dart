import 'package:flutter/material.dart';
import 'add_important_task_screen.dart';
import 'add_normal_task_screen.dart';
import 'task_list_screen.dart';
import 'setting_screen.dart';
import 'login_screen.dart';
import '../database/database_helper.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int completedCount = 0;
  int incompleteCount = 0;
  bool isLoading = true;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  Map<String, int> dailyTasksData = {}; // Data grafik: date -> count

  @override
  void initState() {
    super.initState();
    loadStatistics();
    
    // Animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Start animations after load
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _fadeController.forward();
        _slideController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> loadStatistics() async {
    try {
      final allTasks = await getAllTasks();
      
      int completed = allTasks.where((task) => task.isCompleted == 1).length;
      int incomplete = allTasks.where((task) => task.isCompleted == 0).length;

      // Get daily tasks data for graph
      Map<String, int> dailyData = await getCompletedTasksPerDay();

      setState(() {
        completedCount = completed;
        incompleteCount = incomplete;
        dailyTasksData = dailyData;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading statistics: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<List<Task>> getAllTasks() async {
    final db = await DatabaseHelper.instance.database;
    List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // Get completed tasks count for last 7 days
  Future<Map<String, int>> getCompletedTasksPerDay() async {
    final db = await DatabaseHelper.instance.database;
    Map<String, int> dailyData = {};
    
    // Initialize last 7 days with 0
    DateTime now = DateTime.now();
    final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    
    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dayName = days[date.weekday % 7]; // weekday: 1=Monday, 7=Sunday
      dailyData[dayName] = 0;
    }
    
    // Query completed tasks
    List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'is_completed = ?',
      whereArgs: [1],
    );
    
    // Count tasks by date
    for (var map in maps) {
      String createdDate = map['created_date'] as String;
      DateTime taskDate = DateTime.parse(createdDate);
      DateTime today = DateTime.now();
      
      // Check if task is within last 7 days
      int daysAgo = today.difference(taskDate).inDays;
      if (daysAgo >= 0 && daysAgo < 7) {
        String dayName = days[taskDate.weekday % 7];
        dailyData[dayName] = (dailyData[dayName] ?? 0) + 1;
      }
    }
    
    return dailyData;
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryTeal = Color(0xFF4A9B7F);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A9B7F)))
          : CustomScrollView(
              slivers: [
                // Custom Header with Greeting
                SliverAppBar(
                  expandedHeight: 50,
                  floating: false,
                  pinned: true,
                  backgroundColor: primaryTeal,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        color: primaryTeal,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: FadeTransition(
                        opacity: _fadeController,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Text(
                              'Halo, User! 👋',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Body Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Statistics Cards with Animation
                        ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0)
                              .animate(_slideController),
                          child: Row(
                            children: [
                              Expanded(
                                child: statisticCard(
                                  title: 'Selesai',
                                  total: '$completedCount',
                                  color: const Color(0xFF4CAF50),
                                  icon: Icons.check_circle_outline,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: statisticCard(
                                  title: 'Belum Selesai',
                                  total: '$incompleteCount',
                                  color: const Color(0xFFE74C3C),
                                  icon: Icons.pending_actions,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Graph Section
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Grafik Tugas Selesai (7 Hari)',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E50),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 150,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    graphBar('Sen', dailyTasksData['Sen']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Sel', dailyTasksData['Sel']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Rab', dailyTasksData['Rab']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Kam', dailyTasksData['Kam']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Jum', dailyTasksData['Jum']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Sab', dailyTasksData['Sab']?.toDouble() ?? 0, primaryTeal),
                                    graphBar('Min', dailyTasksData['Min']?.toDouble() ?? 0, primaryTeal),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Menu Buttons
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.2,
                          children: [
                            // Tambah Tugas Penting
                            menuButton(
                              title: 'Tambah\nTugas Penting',
                              icon: Icons.warning_rounded,
                              color: const Color(0xFFE74C3C),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AddImportantTaskScreen(),
                                  ),
                                ).then((_) {
                                  loadStatistics();
                                });
                              },
                            ),

                            // Tambah Tugas Biasa
                            menuButton(
                              title: 'Tambah\nTugas Biasa',
                              icon: Icons.add_task_rounded,
                              color: const Color(0xFF4CAF50),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AddNormalTaskScreen(),
                                  ),
                                ).then((_) {
                                  loadStatistics();
                                });
                              },
                            ),

                            // Daftar Tugas
                            menuButton(
                              title: 'Daftar\nTugas',
                              icon: Icons.list_alt_rounded,
                              color: const Color(0xFFF39C12),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const TaskListScreen(),
                                  ),
                                ).then((_) {
                                  loadStatistics();
                                });
                              },
                            ),

                            // Pengaturan
                            menuButton(
                              title: 'Pengaturan',
                              icon: Icons.settings_rounded,
                              color: primaryTeal,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SettingsScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }


  // =========================
  // CARD STATISTIK
  // =========================
  Widget statisticCard({
    required String title,
    required String total,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7F8C8D),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            total,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // BAR GRAFIK
  // =========================
  Widget graphBar(String day, double value, Color color) {
    // Max height is 130, scale based on max value (min max is 5 to avoid too small bars)
    double maxValue = dailyTasksData.values.isEmpty
        ? 5
        : (dailyTasksData.values.reduce((a, b) => a > b ? a : b).toDouble() + 2);
    double barHeight = (value / maxValue) * 130;
    
    // Minimum bar height for visual clarity
    if (barHeight < 10 && value > 0) {
      barHeight = 10;
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 35,
          height: barHeight,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: value > 0
              ? Center(
                  child: Text(
                    '${value.toInt()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 12),
        Text(
          day,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF7F8C8D),
          ),
        ),
      ],
    );
  }

  // =========================
  // BUTTON MENU
  // =========================
  Widget menuButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      splashColor: color.withOpacity(0.2),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 42,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C3E50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}