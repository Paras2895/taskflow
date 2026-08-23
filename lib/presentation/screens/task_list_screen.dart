import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:assignment/data/models/project.dart';
import 'package:assignment/data/models/task.dart';
import 'package:assignment/presentation/bloc/project/project_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../bloc/project/project_bloc.dart';
import '../bloc/project/project_state.dart';
import 'create_task_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String? _selectedProjectId;
  String _selectedStatus = 'all';
  String _selectedPriority = 'all';

  @override
  void initState() {
    super.initState();
    // ✅ Directly load tasks after a small delay
    Future.delayed(Duration(milliseconds: 300), () {
      if (mounted) {
        _loadTasks();
      }
    });
  }

  void _loadTasks() {
    final projectState = context.read<ProjectBloc>().state;
    if (projectState.status == ProjectStatus.success) {
      for (var project in projectState.projects) {
        context.read<TaskBloc>().add(TaskLoad(project.id));
      }
    } else {
      context.read<ProjectBloc>().add(ProjectLoad());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CommonColor.BLACK_COLOR,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        title: Text(
          'All Tasks',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.blockSizeHorizontal * 5.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto_Bold_Font',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadTasks,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildTaskList(SizeConfig.screenHeight, SizeConfig.screenWidth),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: () {
          _showCreateTaskDialog(context);
        },
        child: const Icon(Icons.add_task, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: BlocListener<ProjectBloc, ProjectState>(
        listener: (context, projectState) {
          if (projectState.status == ProjectStatus.success) {
            for (var project in projectState.projects) {
              context.read<TaskBloc>().add(TaskLoad(project.id));
            }
          }
        },
        child: Column(
          children: [
            getProjectFilter(),
            const SizedBox(height: 8),
            Row(
              children: [
                getStatusFilter(),
                const SizedBox(width: 8),
                getPriorityFilter(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget getProjectFilter() {
    return BlocBuilder<ProjectBloc, ProjectState>(
      builder: (context, projectState) {
        if (projectState.status != ProjectStatus.success) {
          return const SizedBox.shrink();
        }

        return DropdownButtonFormField<String>(
          dropdownColor: Colors.white,
          value: _selectedProjectId,
          decoration: InputDecoration(
            labelText: 'Filter by Project',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('All Projects'),
            ),
            ...projectState.projects.map((project) {
              return DropdownMenuItem(
                value: project.id,
                child: Text(project.name),
              );
            }),
          ],
          onChanged: (value) {
            setState(() {
              _selectedProjectId = value;
            });
            _loadTasks();
          },
        );
      },
    );
  }

  Widget getStatusFilter() {
    return Expanded(
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.white,
        value: _selectedStatus,
        decoration: InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('All Status')),
          DropdownMenuItem(value: 'todo', child: Text('To Do')),
          DropdownMenuItem(
            value: 'in_progress',
            child: Text('In Progress'),
          ),
          DropdownMenuItem(value: 'review', child: Text('Review')),
          DropdownMenuItem(value: 'done', child: Text('Done')),
        ],
        onChanged: (value) {
          setState(() {
            _selectedStatus = value!;
          });
          _loadTasks();
        },
      ),
    );
  }

  Widget getPriorityFilter() {
    return Expanded(
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.white,
        value: _selectedPriority,
        decoration: InputDecoration(
          labelText: 'Priority',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('All Priority')),
          DropdownMenuItem(value: 'low', child: Text('Low')),
          DropdownMenuItem(value: 'medium', child: Text('Medium')),
          DropdownMenuItem(value: 'high', child: Text('High')),
          DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
        ],
        onChanged: (value) {
          setState(() {
            _selectedPriority = value!;
          });
          _loadTasks();
        },
      ),
    );
  }

  Widget _buildTaskList(double parentHeight, double parentWidth) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        switch (state.status) {
          case TaskStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case TaskStatus.empty:
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'No Tasks Found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create a task or change your filters',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.only(left: parentWidth * .2, right: parentWidth * .2),
                    child: ElevatedButton(
                      onPressed: _loadTasks,
                      child: const Text('Refresh'),
                    ),
                  ),
                ],
              ),
            );

          case TaskStatus.error:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 60, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? 'Error loading tasks',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadTasks,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );

          case TaskStatus.success:
            final filteredTasks = _filterTasks(state.tasks);
            if (filteredTasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.filter_alt_off, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      'No tasks match your filters',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedProjectId = null;
                          _selectedStatus = 'all';
                          _selectedPriority = 'all';
                        });
                        _loadTasks();
                      },
                      child: const Text('Clear Filters'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                _loadTasks();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  final assignee = state.users?[task.assigneeId];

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
                          contentPadding: EdgeInsets.zero,
                          leading: Padding(
                            padding: EdgeInsets.only(left: parentWidth * .02),
                            child: Container(
                              width: 4,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _getPriorityColor(task.priority),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.status == 'done' ? TextDecoration.lineThrough : null,
                              color: Colors.black,
                              fontSize: SizeConfig.blockSizeHorizontal * 4.0,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Roboto_Medium_Font",
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      task.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: parentHeight * .01),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 4,
                                      children: [
                                        _buildStatusChip(task.status),
                                        _buildPriorityChip(task.priority),
                                        if (assignee != null)
                                          Chip(
                                            label: Text(
                                              assignee.name,
                                              style: TextStyle(
                                                fontSize: SizeConfig.blockSizeHorizontal * 3.0,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: "Roboto_Medium_Font",
                                              ),
                                            ),
                                            padding: EdgeInsets.zero,
                                            materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                            visualDensity: VisualDensity.compact,
                                          ),
                                      ],
                                    ),
                                    if (task.dueDate != null)
                                      Padding(
                                        padding: EdgeInsets.only(top: parentHeight * .01),
                                        child: Chip(
                                          label: Text(
                                            _formatDate(task.dueDate!),
                                            style: TextStyle(
                                              fontSize: SizeConfig.blockSizeHorizontal * 3.0,
                                              fontWeight: FontWeight.w600,
                                              fontFamily: "Roboto_Medium_Font",
                                            ),
                                          ),
                                          padding: EdgeInsets.zero,
                                          materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskDetailScreen(taskId: task.id),
                              ),
                            ).then((_) => _loadTasks());
                          },
                          trailing: PopupMenuButton<String>(
                            color: Colors.white,
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CreateTaskScreen(
                                      task: task,
                                      projectId: task.projectId,
                                    ),
                                  ),
                                ).then((_) => _loadTasks());
                              } else if (value == 'delete') {
                                _showDeleteDialog(context, task);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 18),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red, size: 18),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );

          default:
            return const Center(
              child: CircularProgressIndicator(),
            );
        }
      },
    );
  }

  List<Task> _filterTasks(List<Task> tasks) {
    var filtered = tasks;

    if (_selectedProjectId != null) {
      filtered = filtered.where((task) => task.projectId == _selectedProjectId).toList();
    }

    if (_selectedStatus != 'all') {
      filtered = filtered.where((task) => task.status == _selectedStatus).toList();
    }

    if (_selectedPriority != 'all') {
      filtered = filtered.where((task) => task.priority == _selectedPriority).toList();
    }

    return filtered;
  }

  Widget _buildStatusChip(String status) {
    Map<String, dynamic> statusMap = {
      'todo': {'label': 'To Do', 'color': Colors.grey},
      'in_progress': {'label': 'In Progress', 'color': Colors.blue},
      'review': {'label': 'Review', 'color': Colors.orange},
      'done': {'label': 'Done', 'color': Colors.green},
    };

    final data = statusMap[status] ?? {'label': status, 'color': Colors.grey};
    final color = data['color'] as Color;

    return Chip(
      label: Text(
        data['label'],
        style: TextStyle(
          fontSize: SizeConfig.blockSizeHorizontal * 3.0,
          fontWeight: FontWeight.w600,
          fontFamily: "Roboto_Medium_Font",
          color: color,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildPriorityChip(String priority) {
    Map<String, dynamic> priorityMap = {
      'low': {'label': 'Low', 'color': Colors.grey},
      'medium': {'label': 'Medium', 'color': Colors.blue},
      'high': {'label': 'High', 'color': Colors.orange},
      'urgent': {'label': 'Urgent', 'color': Colors.red},
    };

    final data = priorityMap[priority] ?? {'label': priority, 'color': Colors.grey};
    final color = data['color'] as Color;

    return Chip(
      label: Text(
        data['label'],
        style: TextStyle(
          fontSize: SizeConfig.blockSizeHorizontal * 3.0,
          fontWeight: FontWeight.w600,
          fontFamily: "Roboto_Medium_Font",
          color: color,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'urgent': return Colors.red;
      case 'high': return Colors.orange;
      case 'medium': return Colors.blue;
      default: return Colors.grey;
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

  void _showDeleteDialog(BuildContext context, Task task) {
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
              context.read<TaskBloc>().add(TaskDelete(task.id, task.projectId));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showCreateTaskDialog(BuildContext context) {
    final projectState = context.read<ProjectBloc>().state;
    if (projectState.status != ProjectStatus.success || projectState.projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please create a project first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Select Project',
          style: TextStyle(
            color: Colors.black,
            fontSize: SizeConfig.blockSizeHorizontal * 5.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto_Bold_Font',
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: projectState.projects.map((project) {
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
                      title: Text(project.name),
                      subtitle: Text('${project.taskCount} tasks'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateTaskScreen(projectId: project.id),
                          ),
                        ).then((_) => _loadTasks());
                      },
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}