import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../../../data/models/task.dart';

class CreateTaskScreen extends StatefulWidget {
  final Task? task;
  final String? projectId;

  const CreateTaskScreen({super.key, this.task, this.projectId});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedStatus;
  late String _selectedPriority;
  late String? _selectedAssignee;
  late String? _dueDate;

  List<String> _statusOptions = ['todo', 'in_progress', 'review', 'done'];
  List<String> _priorityOptions = ['low', 'medium', 'high', 'urgent'];
  List<String> _assigneeOptions = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    _selectedStatus = widget.task?.status ?? 'todo';
    _selectedPriority = widget.task?.priority ?? 'medium';
    _selectedAssignee = widget.task?.assigneeId;
    _dueDate = widget.task?.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    final taskState = context.watch<TaskBloc>().state;
    final users = taskState.users?.values.toList() ?? [];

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
          widget.task != null ? 'Edit Task' : 'Create Task',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.blockSizeHorizontal * 5.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto_Bold_Font',
          ),
        ),
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state.status == TaskStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Error'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  getTaskTitleField(SizeConfig.screenHeight,SizeConfig.screenWidth),
                  const SizedBox(height: 16),
                  getDescriptionField(SizeConfig.screenHeight,SizeConfig.screenWidth),
                  const SizedBox(height: 16),
                  getStatusDropDownButton(SizeConfig.screenHeight,SizeConfig.screenWidth),
                  const SizedBox(height: 16),
                  getPriorityDropDownButton(SizeConfig.screenHeight,SizeConfig.screenWidth),
                  const SizedBox(height: 16),
                  getAssignedToDropDownButton(SizeConfig.screenHeight,SizeConfig.screenWidth,users),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Due Date'),
                    subtitle: Text(
                      _dueDate != null
                          ? _formatDate(_dueDate!)
                          : 'No due date set',
                    ),
                    leading: const Icon(Icons.calendar_today),
                    onTap: _selectDueDate,
                  ),
                  const SizedBox(height: 24),
                  getCreateButton(SizeConfig.screenHeight,SizeConfig.screenWidth,widget.task != null ? 'Update Task' : 'Create Task'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /*widget for task title name field*/
  Widget getTaskTitleField(double parentHeight, double parentWidth){
    return Padding(
      padding: EdgeInsets.only(top: parentHeight*.02),
      child: TextFormField(
        controller: _titleController,
        decoration:   InputDecoration(
          labelText: 'Task Title',
          prefixIcon: Icon(Icons.title),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),

        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a task title';
          }
          return null;
        },
      ),
    );
  }


  /*widget for description field*/
  Widget getDescriptionField(double parentHeight, double parentWidth){
    return TextFormField(
      textAlignVertical: TextAlignVertical.top,
      controller: _descriptionController,
      maxLines:3,
      decoration:   InputDecoration(
        counterText: '',
        labelText: 'Description',
        alignLabelWithHint: true,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(bottom: 50),
          child: Icon(Icons.description),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      // autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a description';
        }
        return null;
      },
    );
  }

  /*widget for status dropdown button*/
  Widget getStatusDropDownButton(double parentHeight, double parentWidth){
    return  DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      value: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'Status',
        prefixIcon: Icon(Icons.check_circle),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: _statusOptions.map((status) {
        return DropdownMenuItem(
          value: status,
          child: Text(_getStatusLabel(status)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedStatus = value!;
        });
      },
    );
  }


  /*widget for priority dropdown button*/
  Widget getPriorityDropDownButton(double parentHeight, double parentWidth){
    return  DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      value: _selectedPriority,
      decoration: InputDecoration(
        labelText: 'Priority',
        prefixIcon: Icon(Icons.priority_high),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: _priorityOptions.map((priority) {
        return DropdownMenuItem(
          value: priority,
          child: Row(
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
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedPriority = value!;
        });
      },
    );
  }

  /*widget for assigned to dropdown button*/
  Widget getAssignedToDropDownButton(double parentHeight, double parentWidth, List users){
    return  DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      value: _selectedAssignee,
      decoration: InputDecoration(
        labelText: 'Assign To',
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: [
        const DropdownMenuItem(
          value: null,
          child: Text('Unassigned'),
        ),
        ...users.map((user) {
          return DropdownMenuItem(
            value: user.id,
            child: Text(user.name),
          );
        }),
      ],
      onChanged: (value) {
        setState(() {
          _selectedAssignee = value;
        });
      },
    );
  }


  Widget getCreateButton(double parentHeight, double parentWidth,String text){
    return GestureDetector(
      onTap: (){
        _saveTask();
      },
      child: Container(
        height: parentHeight*.05,
        width: parentWidth*.84,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CommonColor.BOTTOM_RED,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: CommonColor.BOTTOM_RED.withOpacity(0.2),
              spreadRadius: 5,
              blurRadius: 10,
              offset: const Offset(0.0, 10.0),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(left: parentWidth*.02,right: parentWidth*.02),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: SizeConfig.blockSizeHorizontal*4.0,
              fontWeight: FontWeight.w500,
              fontFamily: "PoppinsBold",
            ),
          ),
        ),
      ),
    );
  }



  void _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate != null ? DateTime.parse(_dueDate!) : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked.toIso8601String().split('T').first;
      });
    }
  }

  void _saveTask() {
    if (_formKey.currentState?.validate() ?? false) {
      final projectId = widget.task?.projectId ?? widget.projectId;
      if (projectId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Project ID is required'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final task = Task(
        id: widget.task?.id ?? 'task_${DateTime.now().millisecondsSinceEpoch}',
        projectId: projectId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _selectedStatus,
        priority: _selectedPriority,
        assigneeId: _selectedAssignee,
        dueDate: _dueDate,
        createdAt: widget.task?.createdAt ?? DateTime.now().toIso8601String(),
      );

      if (widget.task != null) {
        context.read<TaskBloc>().add(TaskUpdate(task, projectId));
      } else {
        context.read<TaskBloc>().add(TaskCreate(task, projectId));
      }

      Navigator.pop(context);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'todo': return 'To Do';
      case 'in_progress': return 'In Progress';
      case 'review': return 'Review';
      case 'done': return 'Done';
      default: return status;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'low': return 'Low';
      case 'medium': return 'Medium';
      case 'high': return 'High';
      case 'urgent': return 'Urgent';
      default: return priority;
    }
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

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}