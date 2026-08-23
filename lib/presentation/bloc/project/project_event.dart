import 'package:assignment/data/models/project.dart';

abstract class ProjectEvent {}

class ProjectLoad extends ProjectEvent {}

class ProjectCreate extends ProjectEvent {
  final Project project;
  ProjectCreate(this.project);
}

class ProjectUpdate extends ProjectEvent {
  final Project project;
  ProjectUpdate(this.project);
}

class ProjectDelete extends ProjectEvent {
  final String projectId;
  ProjectDelete(this.projectId);
}

class ProjectRefresh extends ProjectEvent {}
