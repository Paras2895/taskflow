import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:assignment/data/models/task.dart';
import 'package:assignment/presentation/screens/create_task_screen.dart';
import 'package:assignment/presentation/screens/task_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/project/project_bloc.dart';
import '../bloc/project/project_state.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(TaskLoad(widget.projectId));
  }

  @override
  Widget build(BuildContext context) {
    final project = context.watch<ProjectBloc>().state.projects
        .firstWhere((p) => p.id == widget.projectId);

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
          project.name,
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
            onPressed: () {
              context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
            },
          ),
        ],
      ),
    /*  appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
            },
          ),
        ],
      ),*/
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.description,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text('${project.taskCount} tasks'),
                  backgroundColor: Colors.grey[200],
                ),
              ],
            ),
          ),
          const Divider(),

          // Task List
          Expanded(
            child: BlocBuilder<TaskBloc, TaskState>(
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
                            'No tasks in this project',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create a task to get started',
                            style: TextStyle(color: Colors.grey[600]),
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
                              onPressed: () {
                                context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );

                  case TaskStatus.success:
                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
                      },
                      child: _buildTaskList(state.tasks),
                    );

                  default:
                    return const SizedBox.shrink();
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreateTaskScreen(projectId: widget.projectId,),

            ),
          ).then((_) {
            context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
          });
        },
        child: const Icon(Icons.add_task,color: Colors.white,),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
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
                offset: Offset(0.0, 0.0),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                leading: _buildPriorityIndicator(task.priority),
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.status == 'done'
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildStatusChip(task.status),
                        const SizedBox(width: 8),
                        if (task.dueDate != null)
                          Text(
                            'Due: ${_formatDate(task.dueDate!)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                trailing: task.assigneeId != null
                    ? Icon(Icons.person, color: Colors.grey[400])
                    : null,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskDetailScreen(taskId: task.id),
                    ),
                  ).then((_) {
                    context.read<TaskBloc>().add(TaskRefresh(widget.projectId));
                  });
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriorityIndicator(String priority) {
    Color color;
    switch (priority) {
      case 'urgent':
        color = Colors.red;
        break;
      case 'high':
        color = Colors.orange;
        break;
      case 'medium':
        color = Colors.blue;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      width: 4,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    String label;
    Color color;
    switch (status) {
      case 'todo':
        label = 'To Do';
        color = Colors.grey;
        break;
      case 'in_progress':
        label = 'In Progress';
        color = Colors.blue;
        break;
      case 'review':
        label = 'Review';
        color = Colors.orange;
        break;
      case 'done':
        label = 'Done';
        color = Colors.green;
        break;
      default:
        label = status;
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
        ),
      ),
    );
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