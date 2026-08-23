import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/project/project_bloc.dart';
import '../bloc/project/project_event.dart';
import '../../../data/models/project.dart';

class CreateProjectScreen extends StatefulWidget {
  final Project? project;
  const CreateProjectScreen({super.key, this.project});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _statusController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.project?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.project?.description ?? '',
    );
    _statusController = TextEditingController(
      text: widget.project?.status ?? 'active',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.project != null;

    return GestureDetector(
      onTap: (){
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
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
            isEditing ? 'Edit Project' : 'Create Project',
            style: TextStyle(
              color: Colors.white,
              fontSize: SizeConfig.blockSizeHorizontal * 5.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Roboto_Bold_Font',
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                getProjectNameField(SizeConfig.screenHeight,SizeConfig.screenWidth),
                const SizedBox(height: 16),
                getDescriptionField(SizeConfig.screenHeight,SizeConfig.screenWidth),
                const SizedBox(height: 16),
                getDropDownButton(SizeConfig.screenHeight,SizeConfig.screenWidth),
                const SizedBox(height: 24),
                getCreateButton(SizeConfig.screenHeight,SizeConfig.screenWidth,isEditing ? 'Update Project' : 'Create Project'),

              ],
            ),
          ),
        ),
      ),
    );
  }

  /*widget for project name field*/
  Widget getProjectNameField(double parentHeight, double parentWidth){
    return Padding(
      padding: EdgeInsets.only(top: parentHeight*.02),
      child: TextFormField(
        controller: _nameController,
        decoration:   InputDecoration(
          labelText: 'Project Name',
          prefixIcon: Icon(Icons.folder),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),

        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a project name';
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

  /*widget for dropdown button*/
  Widget getDropDownButton(double parentHeight, double parentWidth){
    return  DropdownButtonFormField<String>(
      value: _statusController.text,
      decoration: InputDecoration(
        labelText: 'Status',
        prefixIcon: Icon(Icons.badge),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: const [
        DropdownMenuItem(value: 'active', child: Text('Active')),
        DropdownMenuItem(value: 'archived', child: Text('Archived')),
      ],
      onChanged: (value) {
        _statusController.text = value ?? 'active';
      },
    );
  }


  Widget getCreateButton(double parentHeight, double parentWidth,String text){
    return GestureDetector(
      onTap: (){
        _saveProject();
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


  void _saveProject() {
    if (_formKey.currentState?.validate() ?? false) {
      final project = Project(
        id: widget.project?.id ?? 'proj_${DateTime.now().millisecondsSinceEpoch}',
        orgId: widget.project?.orgId ?? 'org_a1b2c3',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        taskCount: widget.project?.taskCount ?? 0,
        status: _statusController.text,
        createdAt: widget.project?.createdAt ?? DateTime.now().toIso8601String(),
      );

      if (widget.project != null) {
        context.read<ProjectBloc>().add(ProjectUpdate(project));
      } else {
        context.read<ProjectBloc>().add(ProjectCreate(project));
      }

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _statusController.dispose();
    super.dispose();
  }
}