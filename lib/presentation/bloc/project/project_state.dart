import 'package:assignment/data/models/project.dart';

enum ProjectStatus { initial, loading, success, empty, error }

class ProjectState {
  final ProjectStatus status;
  final List<Project> projects;
  final String? errorMessage;
  final bool isAdmin;

  ProjectState({
    required this.status,
    this.projects = const [],
    this.errorMessage,
    this.isAdmin = false,
  });

  factory ProjectState.initial() {
    return ProjectState(status: ProjectStatus.initial);
  }

  ProjectState copyWith({
    ProjectStatus? status,
    List<Project>? projects,
    String? errorMessage,
    bool? isAdmin,
  }) {
    return ProjectState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      errorMessage: errorMessage ?? this.errorMessage,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}