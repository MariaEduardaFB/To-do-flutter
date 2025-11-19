import 'package:flutter/material.dart';
import '../screens/home.dart';

class TodoItem extends StatefulWidget {
  final Todo todo;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TodoItem({Key? key, required this.todo, required this.onChanged, this.onEdit, this.onDelete}) : super(key: key);

  @override
  State<TodoItem> createState() => _TodoItemState();
}

class _TodoItemState extends State<TodoItem> {
  late bool checked;

  @override
  void initState() {
    super.initState();
    checked = widget.todo.done;
  }

  @override
  void didUpdateWidget(covariant TodoItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    checked = widget.todo.done;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                checked = !checked;
              });
              widget.onChanged(checked);
            },
            child: Container(
              decoration: BoxDecoration(
                color: checked ? const Color.fromARGB(255, 13, 111, 241) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: checked ? Colors.transparent : const Color.fromARGB(255, 13, 111, 241)),
              ),
              padding: const EdgeInsets.all(6),
              child: Icon(
                checked ? Icons.task_alt : Icons.check_box_outline_blank,
                color: checked ? Colors.white : const Color.fromARGB(255, 13, 111, 241),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.todo.title,
                  style: TextStyle(
                    decoration: checked ? TextDecoration.lineThrough : null,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.todo.description != null) ...[
                  const SizedBox(height: 4),
                  Text(widget.todo.description!),
                ]
              ],
            ),
          ),
          IconButton(
            onPressed: () => widget.onDelete?.call(),
            icon: const Icon(Icons.delete, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}
