/// BLoC principal para el manejo de resguardos
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/api_service.dart';
import '../../domain/entities/custody.dart';
import '../../domain/usecases/get_custodies.dart';
import '../../domain/usecases/create_custody.dart' as usecase;
import '../../domain/usecases/return_custody.dart' as usecase;
import '../../domain/usecases/get_active_custodies_by_employee.dart';
import '../../domain/usecases/check_asset_in_custody.dart';
import '../../domain/usecases/get_custody_stats.dart';
import '../../data/models/custody_models.dart';
import 'custody_event.dart';
import 'custody_state.dart';

class CustodyBloc extends Bloc<CustodyEvent, CustodyState> {
  // Clean Architecture Use Cases
  final GetCustodies? _getCustodies;
  final usecase.CreateCustody? _createCustody;
  final usecase.ReturnCustody? _returnCustody;
  final GetActiveCustodiesByEmployee? _getActiveCustodiesByEmployee;
  final CheckAssetInCustody? _checkAssetInCustody;
  final GetCustodyStats? _getCustodyStats;
  
  // Legacy API Service (para compatibilidad hacia atrás)
  final ApiService? _apiService;

  /// Constructor para Clean Architecture
  CustodyBloc({
    GetCustodies? getCustodies,
    usecase.CreateCustody? createCustody,
    usecase.ReturnCustody? returnCustody,
    GetActiveCustodiesByEmployee? getActiveCustodiesByEmployee,
    CheckAssetInCustody? checkAssetInCustody,
    GetCustodyStats? getCustodyStats,
  })  : _getCustodies = getCustodies,
        _createCustody = createCustody,
        _returnCustody = returnCustody,
        _getActiveCustodiesByEmployee = getActiveCustodiesByEmployee,
        _checkAssetInCustody = checkAssetInCustody,
        _getCustodyStats = getCustodyStats,
        _apiService = null,
        super(CustodyInitial()) {
    _initEventHandlers();
  }

  /// Constructor legacy para compatibilidad hacia atrás
  CustodyBloc.legacy({
    ApiService? apiService,
  })  : _apiService = apiService ?? ApiService(),
        _getCustodies = null,
        _createCustody = null,
        _returnCustody = null,
        _getActiveCustodiesByEmployee = null,
        _checkAssetInCustody = null,
        _getCustodyStats = null,
        super(CustodyInitial()) {
    _initEventHandlers();
  }

  void _initEventHandlers() {
    on<LoadCustodies>(_onLoadCustodies);
    on<SearchCustodies>(_onSearchCustodies);
    on<FilterCustodiesByStatus>(_onFilterCustodiesByStatus);
    on<FilterCustodiesByEmployee>(_onFilterCustodiesByEmployee);
    on<CreateCustody>(_onCreateCustody);
    on<ReturnCustody>(_onReturnCustody);
    on<PartialReturnCustody>(_onPartialReturnCustody);
    on<ReturnAssets>(_onReturnAssets);
    on<LoadEmployeeCustodies>(_onLoadEmployeeCustodies);
    on<ClearCustodyState>(_onClearCustodyState);
    on<UpdateCustody>(_onUpdateCustody);
  }

  Future<void> _onLoadCustodies(
    LoadCustodies event,
    Emitter<CustodyState> emit,
  ) async {
    if (!event.forceRefresh && state is CustodyLoaded) {
      return; // No recargar si ya tenemos datos
    }

    emit(CustodyLoading());

    try {
      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      final response = await _apiService.getCustodyRecords(
        skip: event.skip,
        limit: event.limit,
        employeeId: event.employeeId,
        status: event.status?.value,
        includeAssetDetails: true,
      );

      final custodies = response
          .map((json) => CustodyModel.fromJson(json).toEntity())
          .toList();

      emit(CustodyLoaded(
        custodies: custodies,
        filteredCustodies: custodies,
      ));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al cargar resguardos',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onSearchCustodies(
    SearchCustodies event,
    Emitter<CustodyState> emit,
  ) async {
    if (state is CustodyLoaded) {
      final currentState = state as CustodyLoaded;
      final query = event.query.toLowerCase();

      final filteredCustodies = currentState.custodies.where((custody) {
        return custody.custodyId.toLowerCase().contains(query) ||
            custody.employeeName?.toLowerCase().contains(query) == true ||
            custody.employeeDepartment?.toLowerCase().contains(query) == true ||
            custody.assetCodes.any((code) => code.toLowerCase().contains(query));
      }).toList();

      emit(currentState.copyWith(
        filteredCustodies: filteredCustodies,
        searchQuery: event.query,
      ));
    }
  }

  Future<void> _onFilterCustodiesByStatus(
    FilterCustodiesByStatus event,
    Emitter<CustodyState> emit,
  ) async {
    if (state is CustodyLoaded) {
      final currentState = state as CustodyLoaded;

      final filteredCustodies = event.status == null
          ? currentState.custodies
          : currentState.custodies
              .where((custody) => custody.status == event.status)
              .toList();

      emit(currentState.copyWith(
        filteredCustodies: filteredCustodies,
        statusFilter: event.status,
      ));
    }
  }

  Future<void> _onFilterCustodiesByEmployee(
    FilterCustodiesByEmployee event,
    Emitter<CustodyState> emit,
  ) async {
    if (state is CustodyLoaded) {
      final currentState = state as CustodyLoaded;

      final filteredCustodies = event.employeeId == null
          ? currentState.custodies
          : currentState.custodies
              .where((custody) => custody.employeeId == event.employeeId)
              .toList();

      emit(currentState.copyWith(
        filteredCustodies: filteredCustodies,
        employeeFilter: event.employeeId,
      ));
    }
  }

  Future<void> _onCreateCustody(
    CreateCustody event,
    Emitter<CustodyState> emit,
  ) async {
    try {
      emit(CustodyLoading());

      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      await _apiService.createCustody(
        employeeId: event.request.employeeId,
        assetCodes: event.request.assetCodes,
        custodyType: event.request.custodyType,
        expectedReturnDate: event.request.expectedReturnDate,
        assignmentCondition: event.request.assignmentCondition,
        notes: event.request.notes,
      );
      
      emit(CustodyOperationSuccess(
        message: 'Resguardo creado exitosamente',
        operationType: 'create',
      ));

      // Recargar lista de resguardos
      add(const LoadCustodies(forceRefresh: true));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al crear resguardo',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onReturnCustody(
    ReturnCustody event,
    Emitter<CustodyState> emit,
  ) async {
    try {
      emit(CustodyLoading());

      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      await _apiService.returnCustody(
        custodyId: event.custodyId,
        returnCondition: event.returnCondition,
        returnNotes: event.returnNotes,
      );

      emit(CustodyOperationSuccess(
        message: 'Resguardo devuelto exitosamente',
        operationType: 'return',
      ));

      // Recargar lista de resguardos
      add(const LoadCustodies(forceRefresh: true));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al devolver resguardo',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onPartialReturnCustody(
    PartialReturnCustody event,
    Emitter<CustodyState> emit,
  ) async {
    try {
      emit(CustodyLoading());

      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      await _apiService.partialReturnCustody(
        custodyId: event.custodyId,
        returnedAssetIds: event.returnedAssetIds,
        notes: event.notes,
      );

      emit(CustodyOperationSuccess(
        message: 'Activos devueltos exitosamente',
        operationType: 'partial_return',
      ));

      // Recargar lista de resguardos
      add(const LoadCustodies(forceRefresh: true));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al devolver activos',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onReturnAssets(
    ReturnAssets event,
    Emitter<CustodyState> emit,
  ) async {
    try {
      emit(CustodyLoading());

      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      // Por ahora usamos el mismo endpoint que partial return
      // En una implementación más completa, se podría tener un endpoint específico
      await _apiService.partialReturnCustody(
        custodyId: event.custodyId,
        returnedAssetIds: event.assetCodes,
        notes: event.returnNotes,
      );

      emit(CustodyOperationSuccess(
        message: 'Activos devueltos exitosamente',
        operationType: 'asset_return',
      ));

      // Recargar lista de resguardos
      add(const LoadCustodies(forceRefresh: true));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al devolver activos',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onLoadEmployeeCustodies(
    LoadEmployeeCustodies event,
    Emitter<CustodyState> emit,
  ) async {
    emit(CustodyLoading());

    try {
      if (_apiService == null) {
        emit(const CustodyError(message: 'API Service not available'));
        return;
      }

      final response = await _apiService.getEmployeeCustody(
        employeeId: event.employeeId,
        includeHistory: event.includeHistory,
      );

      final custodies = response
          .map((json) => CustodyModel.fromJson(json).toEntity())
          .toList();

      emit(CustodyLoaded(
        custodies: custodies,
        filteredCustodies: custodies,
        employeeFilter: event.employeeId,
      ));
    } catch (e) {
      emit(CustodyError(
        message: 'Error al cargar resguardos del empleado',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onClearCustodyState(
    ClearCustodyState event,
    Emitter<CustodyState> emit,
  ) async {
    emit(CustodyInitial());
  }

  Future<void> _onUpdateCustody(
    UpdateCustody event,
    Emitter<CustodyState> emit,
  ) async {
    if (state is CustodyLoaded) {
      final currentState = state as CustodyLoaded;
      
      // Actualizar el resguardo en la lista
      final updatedCustodies = currentState.custodies.map((custody) {
        return custody.id == event.custody.id ? event.custody : custody;
      }).toList();

      // Aplicar filtros actuales
      List<Custody> filteredCustodies = updatedCustodies;

      if (currentState.statusFilter != null) {
        filteredCustodies = filteredCustodies
            .where((custody) => custody.status == currentState.statusFilter)
            .toList();
      }

      if (currentState.employeeFilter != null) {
        filteredCustodies = filteredCustodies
            .where((custody) => custody.employeeId == currentState.employeeFilter)
            .toList();
      }

      if (currentState.searchQuery != null && currentState.searchQuery!.isNotEmpty) {
        final query = currentState.searchQuery!.toLowerCase();
        filteredCustodies = filteredCustodies.where((custody) {
          return custody.custodyId.toLowerCase().contains(query) ||
              custody.employeeName?.toLowerCase().contains(query) == true ||
              custody.employeeDepartment?.toLowerCase().contains(query) == true ||
              custody.assetCodes.any((code) => code.toLowerCase().contains(query));
        }).toList();
      }

      emit(currentState.copyWith(
        custodies: updatedCustodies,
        filteredCustodies: filteredCustodies,
      ));
    }
  }
}
