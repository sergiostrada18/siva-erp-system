import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/safety_incident.dart';

// Events
abstract class HSEEvent extends Equatable {
  const HSEEvent();

  @override
  List<Object?> get props => [];
}

class LoadSafetyIncidents extends HSEEvent {
  final IncidentStatus? status;
  final IncidentSeverity? severity;

  const LoadSafetyIncidents({this.status, this.severity});

  @override
  List<Object?> get props => [status, severity];
}

class CreateSafetyIncident extends HSEEvent {
  final SafetyIncident incident;

  const CreateSafetyIncident({required this.incident});

  @override
  List<Object> get props => [incident];
}

class UpdateSafetyIncident extends HSEEvent {
  final SafetyIncident incident;

  const UpdateSafetyIncident({required this.incident});

  @override
  List<Object> get props => [incident];
}

class LoadPPEAssignments extends HSEEvent {
  final PPEStatus? status;

  const LoadPPEAssignments({this.status});

  @override
  List<Object?> get props => [status];
}

class CreatePPEAssignment extends HSEEvent {
  final PPEAssignment assignment;

  const CreatePPEAssignment({required this.assignment});

  @override
  List<Object> get props => [assignment];
}

class UpdatePPEAssignment extends HSEEvent {
  final PPEAssignment assignment;

  const UpdatePPEAssignment({required this.assignment});

  @override
  List<Object> get props => [assignment];
}

class LoadSafetyTrainings extends HSEEvent {
  final TrainingStatus? status;

  const LoadSafetyTrainings({this.status});

  @override
  List<Object?> get props => [status];
}

// States
abstract class HSEState extends Equatable {
  const HSEState();

  @override
  List<Object?> get props => [];
}

class HSEInitial extends HSEState {}

class HSELoading extends HSEState {}

class HSEError extends HSEState {
  final String message;

  const HSEError({required this.message});

  @override
  List<Object> get props => [message];
}

// Safety Incidents States
class SafetyIncidentsLoaded extends HSEState {
  final List<SafetyIncident> incidents;

  const SafetyIncidentsLoaded({required this.incidents});

  @override
  List<Object> get props => [incidents];
}

class SafetyIncidentCreated extends HSEState {
  final SafetyIncident incident;

  const SafetyIncidentCreated({required this.incident});

  @override
  List<Object> get props => [incident];
}

class SafetyIncidentUpdated extends HSEState {
  final SafetyIncident incident;

  const SafetyIncidentUpdated({required this.incident});

  @override
  List<Object> get props => [incident];
}

// PPE States
class PPEAssignmentsLoaded extends HSEState {
  final List<PPEAssignment> assignments;

  const PPEAssignmentsLoaded({required this.assignments});

  @override
  List<Object> get props => [assignments];
}

class PPEAssignmentCreated extends HSEState {
  final PPEAssignment assignment;

  const PPEAssignmentCreated({required this.assignment});

  @override
  List<Object> get props => [assignment];
}

class PPEAssignmentUpdated extends HSEState {
  final PPEAssignment assignment;

  const PPEAssignmentUpdated({required this.assignment});

  @override
  List<Object> get props => [assignment];
}

// Training States
class SafetyTrainingsLoaded extends HSEState {
  final List<SafetyTraining> trainings;

  const SafetyTrainingsLoaded({required this.trainings});

  @override
  List<Object> get props => [trainings];
}

// BLoC
class HSEBloc extends Bloc<HSEEvent, HSEState> {
  HSEBloc() : super(HSEInitial()) {
    on<LoadSafetyIncidents>(_onLoadSafetyIncidents);
    on<CreateSafetyIncident>(_onCreateSafetyIncident);
    on<UpdateSafetyIncident>(_onUpdateSafetyIncident);
    on<LoadPPEAssignments>(_onLoadPPEAssignments);
    on<CreatePPEAssignment>(_onCreatePPEAssignment);
    on<UpdatePPEAssignment>(_onUpdatePPEAssignment);
    on<LoadSafetyTrainings>(_onLoadSafetyTrainings);
  }

  Future<void> _onLoadSafetyIncidents(
    LoadSafetyIncidents event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      // Mock data para demostración
      await Future.delayed(const Duration(milliseconds: 500));
      
      final incidents = _getMockSafetyIncidents()
          .where((incident) {
            if (event.status != null && incident.status != event.status) {
              return false;
            }
            if (event.severity != null && incident.severity != event.severity) {
              return false;
            }
            return true;
          })
          .toList();
      
      emit(SafetyIncidentsLoaded(incidents: incidents));
    } catch (e) {
      emit(HSEError(message: 'Error al cargar incidentes de seguridad: $e'));
    }
  }

  Future<void> _onCreateSafetyIncident(
    CreateSafetyIncident event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      // Simular creación en backend
      await Future.delayed(const Duration(seconds: 1));
      
      final newIncident = event.incident.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      emit(SafetyIncidentCreated(incident: newIncident));
    } catch (e) {
      emit(HSEError(message: 'Error al crear incidente de seguridad: $e'));
    }
  }

  Future<void> _onUpdateSafetyIncident(
    UpdateSafetyIncident event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      // Simular actualización en backend
      await Future.delayed(const Duration(milliseconds: 800));
      
      final updatedIncident = event.incident.copyWith(
        updatedAt: DateTime.now(),
      );
      
      emit(SafetyIncidentUpdated(incident: updatedIncident));
    } catch (e) {
      emit(HSEError(message: 'Error al actualizar incidente de seguridad: $e'));
    }
  }

  Future<void> _onLoadPPEAssignments(
    LoadPPEAssignments event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final assignments = _getMockPPEAssignments()
          .where((assignment) {
            if (event.status != null && assignment.status != event.status) {
              return false;
            }
            return true;
          })
          .toList();
      
      emit(PPEAssignmentsLoaded(assignments: assignments));
    } catch (e) {
      emit(HSEError(message: 'Error al cargar asignaciones de EPP: $e'));
    }
  }

  Future<void> _onCreatePPEAssignment(
    CreatePPEAssignment event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      final newAssignment = event.assignment.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      emit(PPEAssignmentCreated(assignment: newAssignment));
    } catch (e) {
      emit(HSEError(message: 'Error al crear asignación de EPP: $e'));
    }
  }

  Future<void> _onUpdatePPEAssignment(
    UpdatePPEAssignment event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final updatedAssignment = event.assignment.copyWith(
        updatedAt: DateTime.now(),
      );
      
      emit(PPEAssignmentUpdated(assignment: updatedAssignment));
    } catch (e) {
      emit(HSEError(message: 'Error al actualizar asignación de EPP: $e'));
    }
  }

  Future<void> _onLoadSafetyTrainings(
    LoadSafetyTrainings event,
    Emitter<HSEState> emit,
  ) async {
    emit(HSELoading());
    
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final trainings = _getMockSafetyTrainings()
          .where((training) {
            if (event.status != null && training.status != event.status) {
              return false;
            }
            return true;
          })
          .toList();
      
      emit(SafetyTrainingsLoaded(trainings: trainings));
    } catch (e) {
      emit(HSEError(message: 'Error al cargar capacitaciones de seguridad: $e'));
    }
  }

  // Mock data methods
  List<SafetyIncident> _getMockSafetyIncidents() {
    return [
      SafetyIncident(
        id: '1',
        title: 'Caída en escalera',
        description: 'Empleado resbaló en escalera debido a superficie húmeda',
        severity: IncidentSeverity.medium,
        status: IncidentStatus.investigating,
        location: 'Planta Principal - Área A',
        occurredAt: DateTime.now().subtract(const Duration(days: 2)),
        reportedBy: 'Juan Pérez',
        injuredPersons: 1,
        witnesses: ['María García'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        correctiveActions: ['Colocar señalización', 'Limpiar área'],
      ),
      SafetyIncident(
        id: '2',
        title: 'Derrame químico menor',
        description: 'Pequeño derrame de lubricante en área de mantenimiento',
        severity: IncidentSeverity.low,
        status: IncidentStatus.closed,
        location: 'Taller de Mantenimiento',
        occurredAt: DateTime.now().subtract(const Duration(days: 5)),
        reportedBy: 'Carlos López',
        injuredPersons: 0,
        witnesses: [],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        correctiveActions: ['Limpieza del área', 'Revisión de contenedores'],
        rootCause: 'Contenedor defectuoso',
      ),
      SafetyIncident(
        id: '3',
        title: 'Corte en mano con herramienta',
        description: 'Operario se cortó con sierra debido a falta de protección',
        severity: IncidentSeverity.high,
        status: IncidentStatus.open,
        location: 'Taller de Carpintería',
        occurredAt: DateTime.now().subtract(const Duration(hours: 8)),
        reportedBy: 'Ana Rodríguez',
        injuredPersons: 1,
        witnesses: ['Pedro Morales', 'Luis Hernández'],
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        correctiveActions: [],
      ),
    ];
  }

  List<PPEAssignment> _getMockPPEAssignments() {
    return [
      PPEAssignment(
        id: '1',
        employeeId: 'EMP001',
        employeeName: 'Juan Pérez',
        equipmentType: 'Casco',
        equipmentBrand: '3M',
        serialNumber: 'CS-001-2024',
        issuedDate: DateTime.now().subtract(const Duration(days: 30)),
        expiryDate: DateTime.now().add(const Duration(days: 365)),
        status: PPEStatus.active,
        notes: 'Casco en buenas condiciones',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      PPEAssignment(
        id: '2',
        employeeId: 'EMP002',
        employeeName: 'María García',
        equipmentType: 'Guantes',
        equipmentBrand: 'Ansell',
        serialNumber: 'GD-002-2023',
        issuedDate: DateTime.now().subtract(const Duration(days: 200)),
        expiryDate: DateTime.now().subtract(const Duration(days: 10)),
        status: PPEStatus.expired,
        notes: 'Guantes vencidos, requiere reemplazo',
        createdAt: DateTime.now().subtract(const Duration(days: 200)),
        updatedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      PPEAssignment(
        id: '3',
        employeeId: 'EMP003',
        employeeName: 'Carlos López',
        equipmentType: 'Botas',
        equipmentBrand: 'Caterpillar',
        serialNumber: 'BS-003-2024',
        issuedDate: DateTime.now().subtract(const Duration(days: 60)),
        expiryDate: DateTime.now().add(const Duration(days: 15)),
        status: PPEStatus.active,
        notes: 'Próximo a vencimiento',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
    ];
  }

  List<SafetyTraining> _getMockSafetyTrainings() {
    return [
      SafetyTraining(
        id: '1',
        title: 'Capacitación en Primeros Auxilios',
        description: 'Curso básico de primeros auxilios para emergencias',
        type: TrainingType.firstAid,
        duration: const Duration(hours: 8),
        scheduledDate: DateTime.now().add(const Duration(days: 7)),
        instructor: 'Dr. Roberto Silva',
        attendeeIds: ['EMP001', 'EMP002'],
        status: TrainingStatus.scheduled,
        maxAttendees: 20,
        location: 'Sala de Capacitación A',
        requiredCertifications: [],
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
        updatedAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
      SafetyTraining(
        id: '2',
        title: 'Trabajo en Altura',
        description: 'Protocolo de seguridad para trabajo en altura',
        type: TrainingType.workingAtHeight,
        duration: const Duration(hours: 16),
        scheduledDate: DateTime.now().add(const Duration(days: 14)),
        instructor: 'Ing. Patricia Morales',
        attendeeIds: ['EMP003', 'EMP004', 'EMP005'],
        status: TrainingStatus.scheduled,
        maxAttendees: 15,
        location: 'Campo de Entrenamiento',
        requiredCertifications: ['Certificación Básica de Seguridad'],
        createdAt: DateTime.now().subtract(const Duration(days: 21)),
        updatedAt: DateTime.now().subtract(const Duration(days: 21)),
      ),
    ];
  }
}
