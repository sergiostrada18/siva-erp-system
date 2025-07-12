import 'package:flutter_test/flutter_test.dart';
import 'package:erp_system/models/proyecto.dart';
import 'package:erp_system/models/activity.dart';
import 'package:erp_system/providers/proyecto_provider.dart';
import 'package:erp_system/providers/activity_provider.dart';

void main() {
  group('Proyecto Model Tests', () {
    test('should create proyecto from json', () {
      final json = {
        '_id': '1',
        'project_id': 'PROJ-001',
        'name': 'Test Project',
        'description': 'Test Description',
        'status': 'enProgreso',
        'priority': 'alta',
        'start_date': '2024-01-01T00:00:00.000Z',
        'end_date': '2024-12-31T00:00:00.000Z',
        'progress_percentage': 50.0,
        'responsible_id': 'emp-001',
        'responsible_name': 'Test User',
        'team_members': ['emp-001', 'emp-002'],
        'budget': 10000.0,
        'tags': ['test', 'project'],
        'created_at': '2024-01-01T00:00:00.000Z',
        'updated_at': '2024-01-01T00:00:00.000Z',
      };

      final proyecto = Proyecto.fromJson(json);

      expect(proyecto.id, '1');
      expect(proyecto.projectId, 'PROJ-001');
      expect(proyecto.name, 'Test Project');
      expect(proyecto.status, ProjectStatus.enProgreso);
      expect(proyecto.priority, ProjectPriority.alta);
      expect(proyecto.progressPercentage, 50.0);
      expect(proyecto.budget, 10000.0);
    });

    test('should convert proyecto to json', () {
      final proyecto = Proyecto(
        id: '1',
        projectId: 'PROJ-001',
        name: 'Test Project',
        description: 'Test Description',
        status: ProjectStatus.enProgreso,
        priority: ProjectPriority.alta,
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 12, 31),
        progressPercentage: 50.0,
        responsibleId: 'emp-001',
        responsibleName: 'Test User',
        teamMembers: ['emp-001', 'emp-002'],
        budget: 10000.0,
        tags: ['test', 'project'],
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      final json = proyecto.toJson();

      expect(json['project_id'], 'PROJ-001');
      expect(json['name'], 'Test Project');
      expect(json['status'], 'enProgreso');
      expect(json['priority'], 'alta');
      expect(json['progress_percentage'], 50.0);
      expect(json['budget'], 10000.0);
    });

    test('should detect delayed project', () {
      final now = DateTime.now();
      final proyecto = Proyecto(
        id: '1',
        projectId: 'PROJ-001',
        name: 'Test Project',
        description: 'Test Description',
        status: ProjectStatus.enProgreso,
        priority: ProjectPriority.alta,
        startDate: now.subtract(const Duration(days: 60)),
        endDate: now.subtract(const Duration(days: 10)), // Delayed
        progressPercentage: 50.0,
        responsibleId: 'emp-001',
        responsibleName: 'Test User',
        teamMembers: [],
        budget: 10000.0,
        tags: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(proyecto.isDelayed(), true);
    });

    test('should detect at-risk project', () {
      final now = DateTime.now();
      final proyecto = Proyecto(
        id: '1',
        projectId: 'PROJ-001',
        name: 'Test Project',
        description: 'Test Description',
        status: ProjectStatus.enProgreso,
        priority: ProjectPriority.alta,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 30)),
        progressPercentage: 20.0, // Behind schedule
        responsibleId: 'emp-001',
        responsibleName: 'Test User',
        teamMembers: [],
        budget: 10000.0,
        tags: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(proyecto.isAtRisk(), true);
    });

    test('should calculate days remaining correctly', () {
      final now = DateTime.now();
      final proyecto = Proyecto(
        id: '1',
        projectId: 'PROJ-001',
        name: 'Test Project',
        description: 'Test Description',
        status: ProjectStatus.enProgreso,
        priority: ProjectPriority.alta,
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 20)),
        progressPercentage: 50.0,
        responsibleId: 'emp-001',
        responsibleName: 'Test User',
        teamMembers: [],
        budget: 10000.0,
        tags: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(proyecto.getDaysRemaining(), 20);
    });
  });

  group('Activity Model Tests', () {
    test('should create activity from json', () {
      final json = {
        '_id': '1',
        'activity_id': 'ACT-001',
        'project_id': 'PROJ-001',
        'name': 'Test Activity',
        'description': 'Test Description',
        'status': 'enProgreso',
        'priority': 'alta',
        'start_date': '2024-01-01T00:00:00.000Z',
        'end_date': '2024-01-31T00:00:00.000Z',
        'progress_percentage': 75.0,
        'assigned_to_id': 'emp-001',
        'assigned_to_name': 'Test User',
        'estimated_hours': 40.0,
        'actual_hours': 35.0,
        'dependencies': ['ACT-000'],
        'tags': ['test', 'activity'],
        'comments': ['Comment 1'],
        'created_at': '2024-01-01T00:00:00.000Z',
        'updated_at': '2024-01-01T00:00:00.000Z',
      };

      final activity = Activity.fromJson(json);

      expect(activity.id, '1');
      expect(activity.activityId, 'ACT-001');
      expect(activity.projectId, 'PROJ-001');
      expect(activity.name, 'Test Activity');
      expect(activity.status, ActivityStatus.enProgreso);
      expect(activity.priority, ActivityPriority.alta);
      expect(activity.progressPercentage, 75.0);
      expect(activity.estimatedHours, 40.0);
      expect(activity.actualHours, 35.0);
    });

    test('should detect overdue activity', () {
      final now = DateTime.now();
      final activity = Activity(
        id: '1',
        activityId: 'ACT-001',
        projectId: 'PROJ-001',
        name: 'Test Activity',
        description: 'Test Description',
        status: ActivityStatus.enProgreso,
        priority: ActivityPriority.alta,
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.subtract(const Duration(days: 2)), // Overdue
        progressPercentage: 50.0,
        assignedToId: 'emp-001',
        assignedToName: 'Test User',
        estimatedHours: 40.0,
        dependencies: [],
        tags: [],
        comments: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(activity.isOverdue(), true);
    });

    test('should detect activity due soon', () {
      final now = DateTime.now();
      final activity = Activity(
        id: '1',
        activityId: 'ACT-001',
        projectId: 'PROJ-001',
        name: 'Test Activity',
        description: 'Test Description',
        status: ActivityStatus.enProgreso,
        priority: ActivityPriority.alta,
        startDate: now.subtract(const Duration(days: 5)),
        endDate: now.add(const Duration(days: 1)), // Due soon
        progressPercentage: 50.0,
        assignedToId: 'emp-001',
        assignedToName: 'Test User',
        estimatedHours: 40.0,
        dependencies: [],
        tags: [],
        comments: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(activity.isDueSoon(), true);
    });

    test('should calculate efficiency ratio correctly', () {
      final now = DateTime.now();
      final activity = Activity(
        id: '1',
        activityId: 'ACT-001',
        projectId: 'PROJ-001',
        name: 'Test Activity',
        description: 'Test Description',
        status: ActivityStatus.completada,
        priority: ActivityPriority.alta,
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.subtract(const Duration(days: 1)),
        progressPercentage: 100.0,
        assignedToId: 'emp-001',
        assignedToName: 'Test User',
        estimatedHours: 40.0,
        actualHours: 35.0, // More efficient
        dependencies: [],
        tags: [],
        comments: [],
        createdAt: now,
        updatedAt: now,
      );

      expect(activity.getEfficiencyRatio(), closeTo(1.14, 0.01));
    });
  });

  group('Provider Tests', () {
    test('ProyectoProvider should filter projects by status', () {
      final provider = ProyectoProvider();
      
      // Simulate loading sample data
      provider.fetchProyectos();
      
      // Test status filter
      provider.setStatusFilter(ProjectStatus.enProgreso);
      final filteredProjects = provider.proyectos;
      
      expect(filteredProjects.every((p) => p.status == ProjectStatus.enProgreso), true);
    });

    test('ActivityProvider should filter activities by project', () {
      final provider = ActivityProvider();
      
      // Simulate loading sample data
      provider.fetchActivities();
      
      // Test project filter
      provider.setProjectFilter('1');
      final filteredActivities = provider.activities;
      
      expect(filteredActivities.every((a) => a.projectId == '1'), true);
    });

    test('ProyectoProvider should calculate statistics correctly', () {
      final provider = ProyectoProvider();
      
      // Simulate loading sample data
      provider.fetchProyectos();
      
      final stats = provider.getProjectsByStatus();
      final delayedProjects = provider.getDelayedProjects();
      final atRiskProjects = provider.getAtRiskProjects();
      final averageProgress = provider.getAverageProgress();
      
      expect(stats, isA<Map<String, int>>());
      expect(delayedProjects, isA<List<Proyecto>>());
      expect(atRiskProjects, isA<List<Proyecto>>());
      expect(averageProgress, isA<double>());
    });

    test('ActivityProvider should calculate statistics correctly', () {
      final provider = ActivityProvider();
      
      // Simulate loading sample data
      provider.fetchActivities();
      
      final stats = provider.getActivitiesByStatus();
      final overdueActivities = provider.getOverdueActivities();
      final dueSoonActivities = provider.getActivitiesDueSoon();
      final averageProgress = provider.getAverageProgress();
      
      expect(stats, isA<Map<String, int>>());
      expect(overdueActivities, isA<List<Activity>>());
      expect(dueSoonActivities, isA<List<Activity>>());
      expect(averageProgress, isA<double>());
    });
  });
}