import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:assignment/data/models/task.dart';
import 'package:assignment/presentation/bloc/project/project_bloc.dart';
import 'package:assignment/presentation/bloc/project/project_event.dart';
import 'package:assignment/presentation/bloc/project/project_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import 'create_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isLoading = true;
  Task? _task;

  @override
  void initState() {
    super.initState();
    // ✅ Load task when screen opens
    _loadTask();
  }

  void _loadTask() {
    final taskState = context.read<TaskBloc>().state;

    // Check if task exists in current state
    try {
      final task = taskState.tasks.firstWhere(
            (t) => t.id == widget.taskId,
      );
      setState(() {
        _task = task;
        _isLoading = false;
      });
      return;
    } catch (e) {
      // Task not found in state, need to load it
      print("⚠️ Task not found in state, loading from repository...");
    }

    // ✅ If task not found, load it directly from repository
    _loadTaskFromRepository();
  }

  Future<void> _loadTaskFromRepository() async {
    try {
      // Get all projects first
      final projectState = context.read<ProjectBloc>().state;
      if (projectState.status == ProjectStatus.success) {
        // Try to find which project this task belongs to
        // We need to load tasks for all projects
        for (var project in projectState.projects) {
          context.read<TaskBloc>().add(TaskLoad(project.id));
        }

        // Wait a bit for tasks to load
        await Future.delayed(Duration(milliseconds: 500));

        // Try again to find the task
        final newState = context.read<TaskBloc>().state;
        try {
          final task = newState.tasks.firstWhere(
                (t) => t.id == widget.taskId,
          );
          setState(() {
            _task = task;
            _isLoading = false;
          });
          return;
        } catch (e) {
          // Still not found
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task not found'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        // If projects not loaded, load them first
        context.read<ProjectBloc>().add(ProjectLoad());
        await Future.delayed(Duration(milliseconds: 500));
        _loadTaskFromRepository();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading task: $e'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: CommonColor.BLACK_COLOR,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          title: Text(
            'Task Detail',
            style: TextStyle(
              color: Colors.white,
              fontSize: SizeConfig.blockSizeHorizontal * 5.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Roboto_Bold_Font',
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_task == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: CommonColor.BLACK_COLOR,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          title: Text(
            'Task Detail',
            style: TextStyle(
              color: Colors.white,
              fontSize: SizeConfig.blockSizeHorizontal * 5.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Roboto_Bold_Font',
            ),
          ),
        ),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    final task = _task!;
    final taskState = context.watch<TaskBloc>().state;

    final assignee = task.assigneeId != null && taskState.users != null
        ? taskState.users![task.assigneeId!]
        : null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        backgroundColor: CommonColor.BLACK_COLOR,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        title: Text(
          'Task Detail',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.blockSizeHorizontal * 5.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto_Bold_Font',
          ),
        ),
        actions: [
          if (taskState.isAdmin)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateTaskScreen(task: task),
                  ),
                ).then((_) {
                  context.read<TaskBloc>().add(TaskRefresh(task.projectId));
                  _loadTask();
                });
              },
            ),
          if (taskState.isAdmin)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _showDeleteDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getTitleLayout(task.title),
            const SizedBox(height: 5),
            _buildInfoCard(
              icon: Icons.check_circle,
              label: 'Status',
              value: _getStatusLabel(task.status),
              color: _getStatusColor(task.status),
            ),
            const SizedBox(height: 5),
            _buildInfoCard(
              icon: Icons.priority_high,
              label: 'Priority',
              value: _getPriorityLabel(task.priority),
              color: _getPriorityColor(task.priority),
            ),
            const SizedBox(height: 5),
            _buildInfoCard(
              icon: Icons.person,
              label: 'Assignee',
              value: assignee?.name ?? 'Unassigned',
              color: Colors.blue,
            ),
            const SizedBox(height: 5),
            if (task.dueDate != null)
              _buildInfoCard(
                icon: Icons.calendar_today,
                label: 'Due Date',
                value: _formatDate(task.dueDate!),
                color: Colors.orange,
              ),
            const SizedBox(height: 5),
            getDescriptionLayout(task.description),
            _buildActionButtons(task),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  // ✅ Rest of the methods remain same...

  Widget getTitleLayout(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: CommonColor.BLACK_COLOR.withOpacity(0.1),
            spreadRadius: 2.5,
            blurRadius: 2,
            offset: const Offset(0.0, 0.0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Title',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: CommonColor.BLACK_COLOR.withOpacity(0.1),
            spreadRadius: 2.5,
            blurRadius: 2,
            offset: const Offset(0.0, 0.0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getDescriptionLayout(String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: CommonColor.BLACK_COLOR.withOpacity(0.1),
            spreadRadius: 2.5,
            blurRadius: 2,
            offset: const Offset(0.0, 0.0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Task task) {
    return Column(
      children: [
        Row(
          children: [
            getUpdateButton(task),
            const SizedBox(width: 12),
            getPriorityButton(task),
          ],
        ),
        const SizedBox(height: 12),
        getAssignButton(task),
      ],
    );
  }

  Widget getUpdateButton(Task task) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () => _showStatusDialog(task),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Update Status'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 45),
        ),
      ),
    );
  }

  Widget getPriorityButton(Task task) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () => _showPriorityDialog(task),
        icon: const Icon(Icons.priority_high),
        label: const Text('Priority'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 45),
        ),
      ),
    );
  }

  Widget getAssignButton(Task task) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton.icon(
        onPressed: () => _showAssigneeDialog(task),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: Text(
          'Assign User',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.blockSizeHorizontal * 4.0,
            fontFamily: "Roboto_Medium_Font",
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: CommonColor.IMG_BG_COLOR_TWO,
          minimumSize: const Size(0, 45),
        ),
      ),
    );
  }

  void _showStatusDialog(Task task) {
    final statuses = ['todo', 'in_progress', 'review', 'done'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            return ListTile(
              title: Text(_getStatusLabel(status)),
              leading: Radio<String>(
                value: status,
                groupValue: task.status,
                onChanged: (value) {
                  Navigator.pop(context);
                  context.read<TaskBloc>().add(
                    TaskUpdateStatus(
                      task.id,
                      value!,
                      task.projectId,
                    ),
                  );
                  _loadTask();
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showPriorityDialog(Task task) {
    final priorities = ['low', 'medium', 'high', 'urgent'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Update Priority'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: priorities.map((priority) {
            return ListTile(
              title: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(priority),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(_getPriorityLabel(priority)),
                ],
              ),
              leading: Radio<String>(
                value: priority,
                groupValue: task.priority,
                onChanged: (value) {
                  Navigator.pop(context);
                  context.read<TaskBloc>().add(
                    TaskUpdatePriority(
                      task.id,
                      value!,
                      task.projectId,
                    ),
                  );
                  _loadTask();
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showAssigneeDialog(Task task) {
    final taskState = context.read<TaskBloc>().state;
    final users = taskState.users?.values.toList() ?? [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Assign User'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                      spreadRadius: 2.5,
                      blurRadius: 2,
                      offset: const Offset(0.0, 0.0),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      title: const Text('Unassigned'),
                      trailing: task.assigneeId == null
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        context.read<TaskBloc>().add(
                          TaskAssign(task.id, null, task.projectId),
                        );
                        _loadTask();
                      },
                    ),
                  ),
                ),
              ),
              ...users.map((user) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                        spreadRadius: 2.5,
                        blurRadius: 2,
                        offset: const Offset(0.0, 0.0),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        title: Text(user.name),
                        subtitle: Text(user.email),
                        trailing: task.assigneeId == user.id
                            ? const Icon(Icons.check, color: Colors.green)
                            : null,
                        onTap: () {
                          Navigator.pop(context);
                          context.read<TaskBloc>().add(
                            TaskAssign(task.id, user.id, task.projectId),
                          );
                          _loadTask();
                        },
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    final taskState = context.read<TaskBloc>().state;
    final task = taskState.tasks.firstWhere(
          (t) => t.id == widget.taskId,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<TaskBloc>().add(
                TaskDelete(widget.taskId, task.projectId),
              );
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'todo':
        return 'To Do';
      case 'in_progress':
        return 'In Progress';
      case 'review':
        return 'Review';
      case 'done':
        return 'Done';
      default:
        return status;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      case 'urgent':
        return 'Urgent';
      default:
        return priority;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'todo':
        return Colors.grey;
      case 'in_progress':
        return Colors.blue;
      case 'review':
        return Colors.orange;
      case 'done':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'urgent':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}