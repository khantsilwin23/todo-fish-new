import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

// ========== MODELS ==========
class Task {
  int? id;
  String title;
  String description;
  DateTime dateTime;
  bool isCompleted;
  bool hasClaimedCoin;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isCompleted = false,
    this.hasClaimedCoin = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'hasClaimedCoin': hasClaimedCoin ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dateTime: DateTime.parse(map['dateTime']),
      isCompleted: map['isCompleted'] == 1,
      hasClaimedCoin: map['hasClaimedCoin'] == 1,
    );
  }
}

class Fish {
  String name;
  int coinCount;
  int level;
  double size;

  Fish({
    required this.name,
    required this.coinCount,
    required this.level,
    required this.size,
  });

  void feed() {
    coinCount++;
    if (coinCount % 5 == 0) {
      level++;
    }
    size = 50 + (level * 10) + (coinCount * 0.5);
    if (size > 200) size = 200;
  }
}

// ========== ANIMATED FISH WIDGET ==========
class AnimatedFish extends StatefulWidget {
  final double size;
  final String name;
  final int level;
  final Color? color;

  const AnimatedFish({
    Key? key,
    required this.size,
    required this.name,
    required this.level,
    this.color,
  }) : super(key: key);

  @override
  State<AnimatedFish> createState() => _AnimatedFishState();
}

class _AnimatedFishState extends State<AnimatedFish>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _swimAnimation;
  late Animation<double> _tailAnimation;
  late Animation<double> _bubbleAnimation;

  // Fish colors based on level
  final List<Color> _levelColors = [
    Colors.orange,
    Colors.lightBlue,
    Colors.purple,
    Colors.green,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _swimAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 10, end: -5), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: -5, end: 0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _tailAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: -0.1, end: 0.1), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 0.1, end: -0.1), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _bubbleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color getFishColor() {
    int index = (widget.level - 1) % _levelColors.length;
    return widget.color ?? _levelColors[index];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size + 40,
      height: widget.size + 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Bubbles
          Positioned(
            right: 10,
            bottom: 10,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: 1 - _bubbleAnimation.value,
                  child: Transform.translate(
                    offset: Offset(0, -30 * _bubbleAnimation.value),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.lightBlue.withOpacity(0.6),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Animated Fish
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _swimAnimation.value),
                child: Transform.rotate(
                  angle: _tailAnimation.value,
                  child: _buildFishBody(),
                ),
              );
            },
          ),

          // Fish Name
          Positioned(
            bottom: -25,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: getFishColor().withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.name,
                style: TextStyle(
                  color: getFishColor(),
                  fontSize: widget.size * 0.08,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFishBody() {
    final fishColor = getFishColor();
    final eyeSize = widget.size * 0.08;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Fish Body
        Container(
          width: widget.size,
          height: widget.size * 0.6,
          decoration: BoxDecoration(
            color: fishColor,
            borderRadius: BorderRadius.circular(widget.size * 0.3),
            boxShadow: [
              BoxShadow(
                color: fishColor.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        ),

        // Fish Tail
        Positioned(
          left: -widget.size * 0.2,
          child: Transform.rotate(
            angle: sin(_controller.value * 2 * pi) * 0.3,
            child: Container(
              width: widget.size * 0.3,
              height: widget.size * 0.4,
              decoration: BoxDecoration(
                color: fishColor.withOpacity(0.8),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(widget.size * 0.2),
                  bottomRight: Radius.circular(widget.size * 0.2),
                ),
              ),
            ),
          ),
        ),

        // Fish Fin (Top)
        Positioned(
          top: -widget.size * 0.1,
          left: widget.size * 0.2,
          child: Transform.rotate(
            angle: -0.3,
            child: Container(
              width: widget.size * 0.2,
              height: widget.size * 0.15,
              decoration: BoxDecoration(
                color: fishColor.withOpacity(0.7),
                borderRadius: BorderRadius.circular(widget.size * 0.1),
              ),
            ),
          ),
        ),

        // Fish Fin (Bottom)
        Positioned(
          bottom: -widget.size * 0.1,
          left: widget.size * 0.2,
          child: Transform.rotate(
            angle: 0.3,
            child: Container(
              width: widget.size * 0.2,
              height: widget.size * 0.15,
              decoration: BoxDecoration(
                color: fishColor.withOpacity(0.7),
                borderRadius: BorderRadius.circular(widget.size * 0.1),
              ),
            ),
          ),
        ),

        // Fish Eye
        Positioned(
          right: widget.size * 0.2,
          child: Container(
            width: eyeSize,
            height: eyeSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: Center(
              child: Container(
                width: eyeSize * 0.5,
                height: eyeSize * 0.5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),

        // Level Badge
        Positioned(
          top: -10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber,
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Text(
              'Lv.${widget.level}',
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.size * 0.06,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ========== PROVIDERS ==========
class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  Database? _database;

  TaskProvider() {
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), 'todo.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, description TEXT, dateTime TEXT, isCompleted INTEGER, hasClaimedCoin INTEGER)',
        );
      },
      version: 1,
    );

    await loadTasks();
  }

  Future<void> loadTasks() async {
    if (_database == null) return;

    final List<Map<String, dynamic>> maps = await _database!.query('tasks');
    _tasks = List.generate(maps.length, (i) => Task.fromMap(maps[i]));
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    if (_database == null) return;

    final id = await _database!.insert('tasks', task.toMap());
    task.id = id;
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    if (_database == null) return;

    await _database!.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    if (_database == null) return;

    await _database!.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> toggleComplete(int id, Function onCoinEarned) async {
    final task = _tasks.firstWhere((t) => t.id == id);
    task.isCompleted = !task.isCompleted;
    if (task.isCompleted && !task.hasClaimedCoin) {
      onCoinEarned();
      task.hasClaimedCoin = true;
    }
    await updateTask(task);
  }
}

class FishProvider with ChangeNotifier {
  Fish? _fish;
  Fish? get fish => _fish;

  int _coins = 0;
  int get coins => _coins;

  FishProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _coins = prefs.getInt('coins') ?? 0;

    _fish = Fish(
      name: prefs.getString('fishName') ?? 'Bubbles',
      coinCount: prefs.getInt('fishCoins') ?? 0,
      level: prefs.getInt('fishLevel') ?? 1,
      size: prefs.getDouble('fishSize') ?? 50.0,
    );

    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coins', _coins);
    if (_fish != null) {
      await prefs.setString('fishName', _fish!.name);
      await prefs.setInt('fishCoins', _fish!.coinCount);
      await prefs.setInt('fishLevel', _fish!.level);
      await prefs.setDouble('fishSize', _fish!.size);
    }
  }

  void addCoin() {
    _coins++;
    _saveData();
    notifyListeners();
  }

  Future<bool> feedFish() async {
    if (_coins > 0 && _fish != null) {
      _coins--;
      _fish!.feed();
      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  void renameFish(String name) {
    if (_fish != null && name.isNotEmpty) {
      _fish!.name = name;
      _saveData();
      notifyListeners();
    }
  }
}

// ========== MAIN APP ==========
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => FishProvider()),
      ],
      child: MaterialApp(
        title: 'Todo Fish App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ========== SCREENS ==========
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final fishProvider = Provider.of<FishProvider>(context);

    final incompleteTasks =
        taskProvider.tasks.where((t) => !t.isCompleted).toList();
    final completedTasks =
        taskProvider.tasks.where((t) => t.isCompleted).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Only for Hsu'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tasks'),
              Tab(text: 'Completed'),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text('${fishProvider.coins}'),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.pets),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const FishScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Tasks Tab
            incompleteTasks.isEmpty
                ? const Center(child: Text('No tasks yet. Add some!'))
                : ListView.builder(
                    itemCount: incompleteTasks.length,
                    itemBuilder: (context, index) {
                      final task = incompleteTasks[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          title: Text(task.title),
                          subtitle: Text(task.description),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check,
                                    color: Colors.green),
                                onPressed: () {
                                  taskProvider.toggleComplete(
                                    task.id!,
                                    fishProvider.addCoin,
                                  );
                                },
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  taskProvider.deleteTask(task.id!);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Completed Tab
            completedTasks.isEmpty
                ? const Center(child: Text('No completed tasks'))
                : ListView.builder(
                    itemCount: completedTasks.length,
                    itemBuilder: (context, index) {
                      final task = completedTasks[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        color: Colors.green[50],
                        child: ListTile(
                          title: Text(
                            task.title,
                            style: const TextStyle(
                                decoration: TextDecoration.lineThrough),
                          ),
                          subtitle: Text(task.description),
                          leading: task.hasClaimedCoin
                              ? const Icon(Icons.monetization_on,
                                  color: Colors.amber)
                              : const Icon(Icons.monetization_on_outlined),
                          // ADDED DELETE BUTTON HERE
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              taskProvider.deleteTask(task.id!);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddTaskDialog(context, taskProvider),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context, TaskProvider taskProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                final task = Task(
                  title: _titleController.text,
                  description: _descController.text,
                  dateTime: DateTime.now(),
                );
                taskProvider.addTask(task);
                _titleController.clear();
                _descController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class FishScreen extends StatelessWidget {
  const FishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fishProvider = Provider.of<FishProvider>(context);
    final fish = fishProvider.fish;

    if (fish == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Fish'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${fishProvider.coins}'),
              ],
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Fish
            AnimatedFish(
              size: fish.size,
              name: fish.name,
              level: fish.level,
            ),

            const SizedBox(height: 32),

            // Fish Info
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.pets),
                      title: Text('Name: ${fish.name}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showRenameDialog(context, fishProvider);
                        },
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.star),
                      title: Text('Level: ${fish.level}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.scale),
                      title: Text('Size: ${fish.size.toStringAsFixed(1)}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.monetization_on),
                      title: Text('Coins Eaten: ${fish.coinCount}'),
                    ),
                  ],
                ),
              ),
            ),

            // Feed Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: fishProvider.coins > 0
                    ? () async {
                        final fed = await fishProvider.feedFish();
                        if (fed) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Fish fed successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      }
                    : null,
                icon: const Icon(Icons.restaurant),
                label: Text(
                    'Feed Fish (1 coin) - ${fishProvider.coins} available'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.orange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, FishProvider fishProvider) {
    final TextEditingController controller = TextEditingController(
      text: fishProvider.fish?.name ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Fish'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter fish name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                fishProvider.renameFish(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
