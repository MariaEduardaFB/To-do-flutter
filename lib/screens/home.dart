import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/todo_item.dart';
// add_task.dart not needed when using inline add form

class Todo {
  final String id;
  final String title;
  final String? description;
  bool done;

  Todo({required this.id, required this.title, this.description, this.done = false});

  factory Todo.fromJson(Map<String, dynamic> j) => Todo(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String?,
        done: j['done'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'done': done,
      };
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];
  String filter = 'All';
  final TextEditingController _newTitleController = TextEditingController();

  @override
  void dispose() {
    _newTitleController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('todos');
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      setState(() => todos = list.map((e) => Todo.fromJson(e as Map<String, dynamic>)).toList());
    } catch (_) {
      // ignore parse errors
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(todos.map((t) => t.toJson()).toList());
    await prefs.setString('todos', raw);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filteredTodos();

    return Scaffold(
      backgroundColor: const Color(0xFFF8EEF8),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 145, 53, 161),
        title: const Text(
          'Lista de Tarefas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => filter = value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'All', child: Text('Todas')),
              PopupMenuItem(value: 'Active', child: Text('Ativas')),
              PopupMenuItem(value: 'Completed', child: Text('Concluídas')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Nova tarefa - card no topo
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Text('Nova Tarefa', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _newTitleController,
                      decoration: InputDecoration(
                        hintText: 'Digite sua tarefa...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color.fromARGB(255, 145, 53, 161)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color.fromARGB(255, 145, 53, 161),
                        side: const BorderSide(color: Color.fromARGB(255, 145, 53, 161)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () {
                        final v = _newTitleController.text.trim();
                        if (v.isEmpty) return;
                        final todo = Todo(id: DateTime.now().toIso8601String(), title: v);
                        setState(() => todos.add(todo));
                        _saveTodos();
                        _newTitleController.clear();
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text('Adicionar Tarefa'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Contador e filtro linha
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Suas Tarefas:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Você tem ${todos.length} tarefas', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() => filter = value);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'All', child: Text('Todas')),
                    PopupMenuItem(value: 'Active', child: Text('Ativas')),
                    PopupMenuItem(value: 'Completed', child: Text('Concluídas')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('Nenhuma tarefa encontrada'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final t = visible[index];
                      return TodoItem(
                        todo: t,
                        onChanged: (checked) {
                          setState(() => t.done = checked);
                          _saveTodos();
                        },
                        onEdit: () {
                          // Hook para sala de aula
                        },
                        onDelete: () {
                          setState(() => todos.removeWhere((e) => e.id == t.id));
                          _saveTodos();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      // no FAB - inline add form used
    );
  }

  List<Todo> _filteredTodos() {
    if (filter == 'Active') return todos.where((t) => !t.done).toList();
    if (filter == 'Completed') return todos.where((t) => t.done).toList();
    return todos;
  }
}
