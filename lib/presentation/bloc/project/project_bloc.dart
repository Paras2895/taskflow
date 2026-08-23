import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/mock_data_source.dart';
import '../../../data/repositories/mock_repository.dart';
import '../../../core/services/app_preferences.dart';
import '../../../data/models/project.dart';
import 'project_event.dart';
import 'project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {

  final MockDataSource _dataSource = MockDataSource();
  late final MockRepository _repository;
  bool _isInitialized = false;

  ProjectBloc() : super(ProjectState.initial()) {
    // ✅ Register handlers FIRST
    on<ProjectLoad>(_onLoad);
    on<ProjectRefresh>(_onRefresh);
    on<ProjectCreate>(_onCreate);
    on<ProjectUpdate>(_onUpdate);
    on<ProjectDelete>(_onDelete);

    // ✅ Then initialize
    _init();
  }

  Future<void> _init() async {
    if (_isInitialized) return;
    await _dataSource.loadMockData();
    _repository = MockRepository(_dataSource);
    await _repository.initialize();
    _isInitialized = true;

    // ✅ Now safe to add event (handler is registered)
    add(ProjectLoad());
  }

  Future<void> _onLoad(
      ProjectLoad event,
      Emitter<ProjectState> emit,
      ) async {
    emit(state.copyWith(status: ProjectStatus.loading));

    try {
      if (!_isInitialized) {
        await _init();
      }

      final orgId = await AppPreferences.getOrgId();
      if (orgId.isEmpty) {
        emit(state.copyWith(
          status: ProjectStatus.error,
          errorMessage: 'No organization found',
        ));
        return;
      }

      final projects = _repository.getProjectsForOrg(orgId);
      final userId = await AppPreferences.getUserId();
      final isAdmin = _repository.isUserAdmin(userId, orgId);

      if (projects.isEmpty) {
        emit(state.copyWith(
          status: ProjectStatus.empty,
          isAdmin: isAdmin,
        ));
      } else {
        emit(state.copyWith(
          status: ProjectStatus.success,
          projects: projects,
          isAdmin: isAdmin,
        ));
      }
    } catch (e) {
      final cached = await AppPreferences.getCachedProjects();
      if (cached.isNotEmpty) {
        try {
          final List<dynamic> decoded = json.decode(cached);
          final projects = decoded.map((p) => Project.fromJson(p as Map<String, dynamic>)).toList();

          if (projects.isNotEmpty) {
            emit(state.copyWith(
              status: ProjectStatus.success,
              projects: projects,
              isAdmin: false,
            ));
            return;
          }
        } catch (e) {
          print('❌ Cache parse error: $e');
        }
      }

      emit(state.copyWith(
        status: ProjectStatus.error,
        errorMessage: 'Failed to load projects: ${e.toString()}',
      ));
    }
  }

  Future<void> _onRefresh(
      ProjectRefresh event,
      Emitter<ProjectState> emit,
      ) async {
    add(ProjectLoad());
  }

  Future<void> _onCreate(
      ProjectCreate event,
      Emitter<ProjectState> emit,
      ) async {
    try {
      await _repository.createProject(event.project);
      add(ProjectLoad());
    } catch (e) {
      emit(state.copyWith(
        status: ProjectStatus.error,
        errorMessage: 'Failed to create project: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdate(
      ProjectUpdate event,
      Emitter<ProjectState> emit,
      ) async {
    try {
      await _repository.updateProject(event.project);
      add(ProjectLoad());
    } catch (e) {
      emit(state.copyWith(
        status: ProjectStatus.error,
        errorMessage: 'Failed to update project: ${e.toString()}',
      ));
    }
  }

  Future<void> _onDelete(
      ProjectDelete event,
      Emitter<ProjectState> emit,
      ) async {
    try {
      final userId = await AppPreferences.getUserId();
      final orgId = await AppPreferences.getOrgId();

      if (!_repository.isUserAdmin(userId, orgId)) {
        emit(state.copyWith(
          status: ProjectStatus.error,
          errorMessage: 'Only admins can delete projects',
        ));
        return;
      }

      await _repository.deleteProject(event.projectId);
      add(ProjectLoad());
    } catch (e) {
      emit(state.copyWith(
        status: ProjectStatus.error,
        errorMessage: 'Failed to delete project: ${e.toString()}',
      ));
    }
  }
}