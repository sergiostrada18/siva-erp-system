// 🏗️ Clean Architecture - User Management Module  
// 📁 Core Layer - Dependencies and Exports

// Dependencias necesarias para el módulo
export 'package:shared_preferences/shared_preferences.dart';
export 'dart:convert' show json;
export 'dart:async' show Timer;

// Exports internos del módulo
export 'failures.dart';
export 'user_form_draft_service.dart';
export 'usecase.dart';

// Entidades del dominio
export '../domain/entities/user_entity.dart';

// Estados y cubit de presentación
export '../presentation/bloc/user_management_state.dart';
export '../presentation/bloc/user_management_cubit.dart';
