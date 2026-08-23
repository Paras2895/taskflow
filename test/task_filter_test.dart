import 'package:assignment/data/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Task Filter Tests', () {
    List<Task> tasks = [];

    setUp(() {
      tasks = [
        Task(
          id: '1',
          projectId: 'proj_1',
          title: 'Task 1',
          description: 'Desc 1',
          status: 'done',
          priority: 'high',
          createdAt: '2025-12-02T09:00:00Z',
        ),
        Task(
          id: '2',
          projectId: 'proj_1',
          title: 'Task 2',
          description: 'Desc 2',
          status: 'todo',
          priority: 'low',
          createdAt: '2025-12-02T09:00:00Z',
        ),
        Task(
          id: '3',
          projectId: 'proj_2',
          title: 'Task 3',
          description: 'Desc 3',
          status: 'in_progress',
          priority: 'urgent',
          createdAt: '2025-12-02T09:00:00Z',
        ),
      ];
    });

    test('Filter by status should return correct tasks', () {
      final filtered = tasks.where((t) => t.status == 'done').toList();
      expect(filtered.length, 1);
      expect(filtered.first.id, '1');
    });

    test('Filter by priority should return correct tasks', () {
      final filtered = tasks.where((t) => t.priority == 'low').toList();
      expect(filtered.length, 1);
      expect(filtered.first.id, '2');
    });

    test('Filter by project should return correct tasks', () {
      final filtered = tasks.where((t) => t.projectId == 'proj_1').toList();
      expect(filtered.length, 2);
      expect(filtered[0].id, '1');
      expect(filtered[1].id, '2');
    });

    test('Multiple filters should work together', () {
      var filtered = tasks
          .where((t) => t.projectId == 'proj_1')
          .where((t) => t.status == 'todo')
          .toList();
      expect(filtered.length, 1);
      expect(filtered.first.id, '2');
    });
  });
}