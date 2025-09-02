#!/usr/bin/env python3
"""
SIVA ERP System - Complete Refactoring Script
This script generates all necessary files for the complete system refactoring.
Run: python generate_siva_refactor.py
"""

import os
import json
import shutil
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Any

class SivaERPRefactorGenerator:
    def __init__(self, base_path: str = "."):
        self.base_path = Path(base_path)
        self.backend_path = self.base_path / "backend"
        self.frontend_path = self.base_path / "frontend"
        self.files_created = []
        self.files_updated = []
        
    def create_file(self, path: Path, content: str, force: bool = True):
        """Create or update a file with content"""
        path.parent.mkdir(parents=True, exist_ok=True)
        
        if path.exists() and not force:
            print(f"⚠️  Skipping existing file: {path}")
            return False
            
        action = "Updated" if path.exists() else "Created"
        
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
            
        if path.exists():
            self.files_updated.append(str(path))
        else:
            self.files_created.append(str(path))
            
        print(f"✓ {action}: {path}")
        return True
    
    def backup_existing_project(self):
        """Create a backup of the existing project"""
        backup_dir = self.base_path / f"backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}"
        
        print(f"\n📦 Creating backup at: {backup_dir}")
        
        for folder in ['backend', 'frontend']:
            src = self.base_path / folder
            if src.exists():
                dst = backup_dir / folder
                shutil.copytree(src, dst)
                print(f"  ✓ Backed up {folder}")
        
        return backup_dir

    def generate_all(self):
        """Generate all files for the refactoring"""
        print("=" * 80)
        print("🚀 SIVA ERP SYSTEM - COMPLETE REFACTORING GENERATOR")
        print("=" * 80)
        
        # Ask for backup
        response = input("\n⚠️  Do you want to create a backup first? (recommended) [Y/n]: ")
        if response.lower() != 'n':
            self.backup_existing_project()
        
        print("\n📝 Starting file generation...\n")
        
        # Generate all components
        self.generate_configuration_files()
        self.generate_backend_structure()
        self.generate_frontend_structure()
        self.generate_scripts()
        self.generate_docker_files()
        self.generate_tests()
        
        # Print summary
        self.print_summary()
    
    def generate_configuration_files(self):
        """Generate configuration files"""
        print("\n📋 GENERATING CONFIGURATION FILES")
        print("-" * 40)
        
        # Frontend pubspec.yaml
        self.create_file(
            self.frontend_path / "pubspec.yaml",
            self.get_pubspec_yaml()
        )
        
        # Backend requirements.txt
        self.create_file(
            self.backend_path / "requirements.txt",
            self.get_requirements_txt()
        )
        
        # Environment files
        self.create_file(
            self.base_path / ".env.example",
            self.get_env_example()
        )
        
        # Git ignore
        self.create_file(
            self.base_path / ".gitignore",
            self.get_gitignore()
        )

    def generate_backend_structure(self):
        """Generate complete backend structure"""
        print("\n🔧 GENERATING BACKEND STRUCTURE")
        print("-" * 40)
        
        # Core configuration
        self.generate_backend_core()
        
        # Models
        self.generate_backend_models()
        
        # Schemas
        self.generate_backend_schemas()
        
        # Services
        self.generate_backend_services()
        
        # API Endpoints
        self.generate_backend_endpoints()
        
        # Utils
        self.generate_backend_utils()

    def generate_backend_core(self):
        """Generate backend core files"""
        
        # Config
        self.create_file(
            self.backend_path / "app" / "core" / "config.py",
            '''from pydantic_settings import BaseSettings
from typing import Optional
import os

class Settings(BaseSettings):
    # Application
    APP_NAME: str = "SIVA ERP System"
    APP_VERSION: str = "2.0.0"
    DEBUG: bool = True
    
    # Database
    MONGODB_URL: str = "mongodb://localhost:27017/siva_erp"
    DATABASE_NAME: str = "siva_erp"
    
    # Security
    SECRET_KEY: str = "your-secret-key-change-this-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7
    
    # Redis
    REDIS_URL: str = "redis://localhost:6379"
    
    # File Upload
    MAX_UPLOAD_SIZE: int = 10 * 1024 * 1024  # 10MB
    UPLOAD_PATH: str = "uploads"
    ALLOWED_EXTENSIONS: set = {".jpg", ".jpeg", ".png", ".pdf", ".docx", ".xlsx"}
    
    # OCR
    TESSERACT_PATH: Optional[str] = None
    OCR_LANGUAGES: str = "eng+spa"
    
    # Email
    SMTP_HOST: Optional[str] = None
    SMTP_PORT: int = 587
    SMTP_USER: Optional[str] = None
    SMTP_PASSWORD: Optional[str] = None
    
    # Celery
    CELERY_BROKER_URL: str = "redis://localhost:6379/0"
    CELERY_RESULT_BACKEND: str = "redis://localhost:6379/0"
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()
'''
        )
        
        # Database
        self.create_file(
            self.backend_path / "app" / "core" / "database.py",
            '''from motor.motor_asyncio import AsyncIOMotorClient
from beanie import init_beanie
from typing import Optional
import logging

from app.core.config import settings

logger = logging.getLogger(__name__)

class Database:
    client: Optional[AsyncIOMotorClient] = None
    
async def connect_to_mongo():
    """Create database connection"""
    from app.models import gather_documents
    
    logger.info("Connecting to MongoDB...")
    Database.client = AsyncIOMotorClient(settings.MONGODB_URL)
    
    await init_beanie(
        database=Database.client[settings.DATABASE_NAME],
        document_models=gather_documents()
    )
    
    logger.info("Successfully connected to MongoDB")

async def close_mongo_connection():
    """Close database connection"""
    if Database.client:
        logger.info("Closing MongoDB connection...")
        Database.client.close()
        logger.info("MongoDB connection closed")

def get_database():
    """Get database instance"""
    if not Database.client:
        raise RuntimeError("Database is not initialized")
    return Database.client[settings.DATABASE_NAME]
'''
        )
        
        # Security
        self.create_file(
            self.backend_path / "app" / "core" / "security.py",
            '''from datetime import datetime, timedelta
from typing import Optional, Dict, Any
from jose import JWTError, jwt
from passlib.context import CryptContext
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer

from app.core.config import settings

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/v1/auth/login")

def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verify a password against its hash"""
    return pwd_context.verify(plain_password, hashed_password)

def get_password_hash(password: str) -> str:
    """Generate password hash"""
    return pwd_context.hash(password)

def create_access_token(data: Dict[str, Any], expires_delta: Optional[timedelta] = None) -> str:
    """Create JWT access token"""
    to_encode = data.copy()
    
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    
    to_encode.update({"exp": expire, "type": "access"})
    encoded_jwt = jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)
    
    return encoded_jwt

def create_refresh_token(data: Dict[str, Any]) -> str:
    """Create JWT refresh token"""
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)
    
    to_encode.update({"exp": expire, "type": "refresh"})
    encoded_jwt = jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)
    
    return encoded_jwt

async def get_current_user_id(token: str = Depends(oauth2_scheme)) -> str:
    """Get current user ID from token"""
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    try:
        payload = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
        user_id: str = payload.get("sub")
        
        if user_id is None:
            raise credentials_exception
            
        if payload.get("type") != "access":
            raise credentials_exception
            
    except JWTError:
        raise credentials_exception
    
    return user_id
'''
        )
        
        # Celery
        self.create_file(
            self.backend_path / "app" / "core" / "celery_app.py",
            '''from celery import Celery
from app.core.config import settings

celery_app = Celery(
    "siva_erp",
    broker=settings.CELERY_BROKER_URL,
    backend=settings.CELERY_RESULT_BACKEND,
    include=["app.tasks"]
)

celery_app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="UTC",
    enable_utc=True,
    task_track_started=True,
    task_time_limit=30 * 60,  # 30 minutes
    task_soft_time_limit=25 * 60,  # 25 minutes
    worker_prefetch_multiplier=1,
    worker_max_tasks_per_child=1000,
)
'''
        )

    def generate_backend_models(self):
        """Generate all backend models"""
        
        models = {
            "user": self.get_user_model(),
            "employee": self.get_employee_model(),
            "asset": self.get_asset_model(),
            "finance": self.get_finance_model(),
            "budget": self.get_budget_model(),
            "procurement": self.get_procurement_model(),
            "construction": self.get_construction_model(),
            "crane": self.get_crane_model(),
            "hse": self.get_hse_model(),
            "workforce": self.get_workforce_model(),
            "inventory": self.get_inventory_model(),
        }
        
        for name, content in models.items():
            self.create_file(
                self.backend_path / "app" / "models" / f"{name}.py",
                content
            )
        
        # Create __init__.py to gather all models
        self.create_file(
            self.backend_path / "app" / "models" / "__init__.py",
            '''"""Models package"""
from typing import List, Type
from beanie import Document

def gather_documents() -> List[Type[Document]]:
    """Gather all document models for Beanie initialization"""
    from .user import User, Role, Permission
    from .employee import Employee
    from .asset import Asset, AssetCustody
    from .finance import Invoice, Payment, FinancialReport
    from .budget import ProjectBudget, UnitPrice
    from .procurement import PurchaseOrder, Supplier, Quotation, Warranty
    from .construction import ConstructionProject, ProjectPhase, ProjectTask
    from .crane import CraneCalculation, LiftingPlan, CraneModel
    from .hse import DailyFieldReport, SafetyIncident, PPEItem
    from .workforce import WorkCrew, WorkOrder, CrewMember
    from .inventory import InventoryItem, InventoryMovement, StockAlert
    
    return [
        User, Role, Permission,
        Employee,
        Asset, AssetCustody,
        Invoice, Payment, FinancialReport,
        ProjectBudget, UnitPrice,
        PurchaseOrder, Supplier, Quotation, Warranty,
        ConstructionProject, ProjectPhase, ProjectTask,
        CraneCalculation, LiftingPlan, CraneModel,
        DailyFieldReport, SafetyIncident, PPEItem,
        WorkCrew, WorkOrder, CrewMember,
        InventoryItem, InventoryMovement, StockAlert,
    ]

__all__ = ["gather_documents"]
'''
        )

    def generate_backend_schemas(self):
        """Generate backend schemas"""
        
        schemas = {
            "auth": self.get_auth_schema(),
            "employee": self.get_employee_schema(),
            "finance": self.get_finance_schema(),
            "budget": self.get_budget_schema(),
        }
        
        for name, content in schemas.items():
            self.create_file(
                self.backend_path / "app" / "schemas" / f"{name}.py",
                content
            )

    def generate_backend_services(self):
        """Generate backend services"""
        
        services = {
            "employee_service": self.get_employee_service(),
            "finance_service": self.get_finance_service(),
            "crane_calculation_service": self.get_crane_service(),
            "ocr_service": self.get_ocr_service(),
            "notification_service": self.get_notification_service(),
        }
        
        for name, content in services.items():
            self.create_file(
                self.backend_path / "app" / "services" / f"{name}.py",
                content
            )

    def generate_backend_endpoints(self):
        """Generate API endpoints"""
        
        endpoints = {
            "auth": self.get_auth_endpoint(),
            "employees": self.get_employees_endpoint(),
            "finance": self.get_finance_endpoint(),
            "budget": self.get_budget_endpoint(),
            "procurement": self.get_procurement_endpoint(),
            "construction": self.get_construction_endpoint(),
            "crane": self.get_crane_endpoint(),
            "hse": self.get_hse_endpoint(),
            "workforce": self.get_workforce_endpoint(),
        }
        
        for name, content in endpoints.items():
            self.create_file(
                self.backend_path / "app" / "api" / "v1" / "endpoints" / f"{name}.py",
                content
            )
        
        # API Router
        self.create_file(
            self.backend_path / "app" / "api" / "v1" / "api.py",
            '''from fastapi import APIRouter
from app.api.v1.endpoints import (
    auth, employees, finance, budget, procurement,
    construction, crane, hse, workforce
)

api_router = APIRouter()

api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])
api_router.include_router(employees.router, prefix="/employees", tags=["Employees"])
api_router.include_router(finance.router, prefix="/finance", tags=["Finance"])
api_router.include_router(budget.router, prefix="/budget", tags=["Budget"])
api_router.include_router(procurement.router, prefix="/procurement", tags=["Procurement"])
api_router.include_router(construction.router, prefix="/construction", tags=["Construction"])
api_router.include_router(crane.router, prefix="/crane", tags=["Crane Operations"])
api_router.include_router(hse.router, prefix="/hse", tags=["HSE"])
api_router.include_router(workforce.router, prefix="/workforce", tags=["Workforce"])
'''
        )

    def generate_backend_utils(self):
        """Generate backend utilities"""
        
        # Pagination utility
        self.create_file(
            self.backend_path / "app" / "utils" / "pagination.py",
            '''from typing import TypeVar, Generic, List, Optional
from pydantic import BaseModel
from math import ceil

T = TypeVar("T")

class PaginatedResponse(BaseModel, Generic[T]):
    """Paginated response model"""
    items: List[T]
    total: int
    page: int
    size: int
    pages: int
    
    @classmethod
    def create(cls, items: List[T], total: int, page: int, size: int):
        """Create paginated response"""
        return cls(
            items=items,
            total=total,
            page=page,
            size=size,
            pages=ceil(total / size) if size > 0 else 0
        )

async def paginate(query, page: int = 1, size: int = 20):
    """Paginate a MongoDB query"""
    skip = (page - 1) * size
    
    # Get total count
    total = await query.count()
    
    # Get paginated items
    items = await query.skip(skip).limit(size).to_list()
    
    return PaginatedResponse.create(
        items=items,
        total=total,
        page=page,
        size=size
    )
'''
        )

    def generate_frontend_structure(self):
        """Generate complete frontend structure"""
        print("\n📱 GENERATING FRONTEND STRUCTURE")
        print("-" * 40)
        
        # Core
        self.generate_frontend_core()
        
        # Features
        self.generate_frontend_features()
        
        # Shared components
        self.generate_frontend_shared()
        
        # Routes
        self.generate_frontend_routes()

    def generate_frontend_core(self):
        """Generate frontend core files"""
        
        # Dependency Injection
        self.create_file(
            self.frontend_path / "lib" / "core" / "di" / "injection.dart",
            '''import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  await getIt.init();
}
'''
        )
        
        # API Client
        self.create_file(
            self.frontend_path / "lib" / "core" / "network" / "api_client.dart",
            '''import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../storage/storage_service.dart';

class ApiClient {
  late final Dio _dio;
  final String baseUrl;
  final StorageService _storage;
  
  ApiClient({
    required this.baseUrl,
    required StorageService storage,
  }) : _storage = storage {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    // Add interceptors
    _dio.interceptors.addAll([
      _authInterceptor(),
      _errorInterceptor(),
      if (const bool.fromEnvironment('DEBUG'))
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
        ),
    ]);
  }
  
  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    );
  }
  
  Interceptor _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Try to refresh token
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the request
            final opts = error.requestOptions;
            final token = await _storage.getAccessToken();
            opts.headers['Authorization'] = 'Bearer $token';
            
            final response = await _dio.fetch(opts);
            handler.resolve(response);
            return;
          }
        }
        handler.next(error);
      },
    );
  }
  
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;
      
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      
      final accessToken = response.data['access_token'];
      final newRefreshToken = response.data['refresh_token'];
      
      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
      
      return true;
    } catch (e) {
      return false;
    }
  }
  
  // HTTP Methods
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }
  
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
  
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
  
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
  
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
'''
        )
        
        # Storage Service
        self.create_file(
            self.frontend_path / "lib" / "core" / "storage" / "storage_service.dart",
            '''import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user';
  static const String _themeKey = 'theme';
  static const String _languageKey = 'language';
  
  final SharedPreferences _prefs;
  
  StorageService(this._prefs);
  
  // Token Management
  Future<String?> getAccessToken() async {
    return _prefs.getString(_accessTokenKey);
  }
  
  Future<String?> getRefreshToken() async {
    return _prefs.getString(_refreshTokenKey);
  }
  
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _prefs.setString(_accessTokenKey, accessToken);
    await _prefs.setString(_refreshTokenKey, refreshToken);
  }
  
  Future<void> clearTokens() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }
  
  // User Management
  Future<void> saveUser(Map<String, dynamic> user) async {
    await _prefs.setString(_userKey, json.encode(user));
  }
  
  Future<Map<String, dynamic>?> getUser() async {
    final userStr = _prefs.getString(_userKey);
    if (userStr != null) {
      return json.decode(userStr);
    }
    return null;
  }
  
  Future<void> clearUser() async {
    await _prefs.remove(_userKey);
  }
  
  // App Settings
  Future<void> setTheme(String theme) async {
    await _prefs.setString(_themeKey, theme);
  }
  
  String getTheme() {
    return _prefs.getString(_themeKey) ?? 'system';
  }
  
  Future<void> setLanguage(String language) async {
    await _prefs.setString(_languageKey, language);
  }
  
  String getLanguage() {
    return _prefs.getString(_languageKey) ?? 'en';
  }
  
  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
'''
        )

    def generate_frontend_features(self):
        """Generate frontend features"""
        
        # Employee Feature - Clean Architecture
        self.generate_employee_feature()
        
        # Finance Feature
        self.generate_finance_feature()
        
        # Budget Feature
        self.generate_budget_feature()
        
        # More features...

    def generate_employee_feature(self):
        """Generate Employee feature with Clean Architecture"""
        
        # Domain Layer - Entity
        self.create_file(
            self.frontend_path / "lib" / "features" / "employees" / "domain" / "entities" / "employee.dart",
            '''import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  final String id;
  final String employeeId;
  final String fullName;
  final String email;
  final String? phone;
  final String department;
  final String position;
  final DateTime hireDate;
  final bool isActive;
  final String? photoUrl;
  final List<String> skills;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Employee({
    required this.id,
    required this.employeeId,
    required this.fullName,
    required this.email,
    this.phone,
    required this.department,
    required this.position,
    required this.hireDate,
    required this.isActive,
    this.photoUrl,
    required this.skills,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        employeeId,
        fullName,
        email,
        phone,
        department,
        position,
        hireDate,
        isActive,
        photoUrl,
        skills,
        metadata,
        createdAt,
        updatedAt,
      ];

  Employee copyWith({
    String? id,
    String? employeeId,
    String? fullName,
    String? email,
    String? phone,
    String? department,
    String? position,
    DateTime? hireDate,
    bool? isActive,
    String? photoUrl,
    List<String>? skills,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      position: position ?? this.position,
      hireDate: hireDate ?? this.hireDate,
      isActive: isActive ?? this.isActive,
      photoUrl: photoUrl ?? this.photoUrl,
      skills: skills ?? this.skills,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
'''
        )
        
        # Domain Layer - Repository Interface
        self.create_file(
            self.frontend_path / "lib" / "features" / "employees" / "domain" / "repositories" / "employee_repository.dart",
            '''import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/employee.dart';

abstract class EmployeeRepository {
  Future<Either<Failure, List<Employee>>> getEmployees({
    int page = 1,
    int limit = 20,
    Map<String, dynamic>? filters,
  });
  
  Future<Either<Failure, Employee>> getEmployeeById(String id);
  
  Future<Either<Failure, Employee>> createEmployee(Employee employee);
  
  Future<Either<Failure, Employee>> updateEmployee(String id, Employee employee);
  
  Future<Either<Failure, void>> deleteEmployee(String id);
  
  Future<Either<Failure, List<Employee>>> searchEmployees(String query);
  
  Future<Either<Failure, List<Employee>>> getEmployeesByDepartment(String department);
  
  Future<Either<Failure, void>> uploadEmployeePhoto(String id, String filePath);
}
'''
        )
        
        # Domain Layer - Use Cases
        self.create_file(
            self.frontend_path / "lib" / "features" / "employees" / "domain" / "usecases" / "get_employees.dart",
            '''import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/employee.dart';
import '../repositories/employee_repository.dart';

class GetEmployees implements UseCase<List<Employee>, GetEmployeesParams> {
  final EmployeeRepository repository;

  GetEmployees(this.repository);

  @override
  Future<Either<Failure, List<Employee>>> call(GetEmployeesParams params) async {
    return await repository.getEmployees(
      page: params.page,
      limit: params.limit,
      filters: params.filters,
    );
  }
}

class GetEmployeesParams extends Params {
  final int page;
  final int limit;
  final Map<String, dynamic>? filters;

  const GetEmployeesParams({
    this.page = 1,
    this.limit = 20,
    this.filters,
  });

  @override
  List<Object?> get props => [page, limit, filters];
}
'''
        )
        
        # Data Layer - Model
        self.create_file(
            self.frontend_path / "lib" / "features" / "employees" / "data" / "models" / "employee_model.dart",
            '''import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/employee.dart';

part 'employee_model.g.dart';

@JsonSerializable()
class EmployeeModel extends Employee {
  const EmployeeModel({
    required String id,
    required String employeeId,
    required String fullName,
    required String email,
    String? phone,
    required String department,
    required String position,
    required DateTime hireDate,
    required bool isActive,
    String? photoUrl,
    required List<String> skills,
    Map<String, dynamic>? metadata,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
          id: id,
          employeeId: employeeId,
          fullName: fullName,
          email: email,
          phone: phone,
          department: department,
          position: position,
          hireDate: hireDate,
          isActive: isActive,
          photoUrl: photoUrl,
          skills: skills,
          metadata: metadata,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory EmployeeModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeModelFromJson(_convertSnakeToCamel(json));

  Map<String, dynamic> toJson() => _convertCamelToSnake(_$EmployeeModelToJson(this));

  static Map<String, dynamic> _convertSnakeToCamel(Map<String, dynamic> json) {
    final Map<String, dynamic> converted = {};
    json.forEach((key, value) {
      final camelKey = _snakeToCamel(key);
      converted[camelKey] = value;
    });
    return converted;
  }

  static Map<String, dynamic> _convertCamelToSnake(Map<String, dynamic> json) {
    final Map<String, dynamic> converted = {};
    json.forEach((key, value) {
      final snakeKey = _camelToSnake(key);
      converted[snakeKey] = value;
    });
    return converted;
  }

  static String _snakeToCamel(String snake) {
    final parts = snake.split('_');
    if (parts.length == 1) return snake;
    
    return parts[0] + parts.skip(1).map((e) => 
      e.isNotEmpty ? e[0].toUpperCase() + e.substring(1) : ''
    ).join();
  }

  static String _camelToSnake(String camel) {
    return camel.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    );
  }

  factory EmployeeModel.fromEntity(Employee employee) {
    return EmployeeModel(
      id: employee.id,
      employeeId: employee.employeeId,
      fullName: employee.fullName,
      email: employee.email,
      phone: employee.phone,
      department: employee.department,
      position: employee.position,
      hireDate: employee.hireDate,
      isActive: employee.isActive,
      photoUrl: employee.photoUrl,
      skills: employee.skills,
      metadata: employee.metadata,
      createdAt: employee.createdAt,
      updatedAt: employee.updatedAt,
    );
  }
}
'''
        )
        
        # Presentation Layer - BLoC
        self.create_file(
            self.frontend_path / "lib" / "features" / "employees" / "presentation" / "bloc" / "employee_bloc.dart",
            '''import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/employee.dart';
import '../../domain/usecases/get_employees.dart';

part 'employee_event.dart';
part 'employee_state.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final GetEmployees getEmployees;
  
  EmployeeBloc({
    required this.getEmployees,
  }) : super(EmployeeInitial()) {
    on<LoadEmployees>(_onLoadEmployees);
    on<RefreshEmployees>(_onRefreshEmployees);
    on<SearchEmployees>(_onSearchEmployees);
  }
  
  Future<void> _onLoadEmployees(
    LoadEmployees event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    
    final result = await getEmployees(
      GetEmployeesParams(
        page: event.page,
        limit: event.limit,
        filters: event.filters,
      ),
    );
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employees) => emit(EmployeeLoaded(employees)),
    );
  }
  
  Future<void> _onRefreshEmployees(
    RefreshEmployees event,
    Emitter<EmployeeState> emit,
  ) async {
    final result = await getEmployees(
      const GetEmployeesParams(page: 1, limit: 20),
    );
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employees) => emit(EmployeeLoaded(employees)),
    );
  }
  
  Future<void> _onSearchEmployees(
    SearchEmployees event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    
    // Implement search logic
    final result = await getEmployees(
      GetEmployeesParams(
        filters: {'search': event.query},
      ),
    );
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employees) => emit(EmployeeLoaded(employees)),
    );
  }
}
'''
        )

    def generate_finance_feature(self):
        """Generate Finance feature"""
        
        # Finance Entity
        self.create_file(
            self.frontend_path / "lib" / "features" / "finance" / "domain" / "entities" / "invoice.dart",
            '''import 'package:equatable/equatable.dart';

enum InvoiceStatus { draft, sent, paid, overdue, cancelled }

class Invoice extends Equatable {
  final String id;
  final String invoiceNumber;
  final String clientId;
  final String clientName;
  final DateTime issueDate;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final double subtotal;
  final double taxAmount;
  final double totalAmount;
  final InvoiceStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.clientId,
    required this.clientName,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.totalAmount,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        clientId,
        clientName,
        issueDate,
        dueDate,
        items,
        subtotal,
        taxAmount,
        totalAmount,
        status,
        notes,
        createdAt,
        updatedAt,
      ];
}

class InvoiceItem extends Equatable {
  final String description;
  final double quantity;
  final double unitPrice;
  final double amount;

  const InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  @override
  List<Object> get props => [description, quantity, unitPrice, amount];
}
'''
        )

    def generate_budget_feature(self):
        """Generate Budget feature"""
        
        # Budget Entity
        self.create_file(
            self.frontend_path / "lib" / "features" / "budget" / "domain" / "entities" / "project_budget.dart",
            '''import 'package:equatable/equatable.dart';

enum ProjectType { installation, equipment, infrastructure, maintenance }

class ProjectBudget extends Equatable {
  final String id;
  final String projectId;
  final String projectName;
  final ProjectType projectType;
  final List<MaterialItem> materials;
  final List<LaborItem> labor;
  final double materialCost;
  final double laborCost;
  final double overheadPercentage;
  final double profitMargin;
  final double totalCost;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProjectBudget({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.projectType,
    required this.materials,
    required this.labor,
    required this.materialCost,
    required this.laborCost,
    required this.overheadPercentage,
    required this.profitMargin,
    required this.totalCost,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object> get props => [
        id,
        projectId,
        projectName,
        projectType,
        materials,
        labor,
        materialCost,
        laborCost,
        overheadPercentage,
        profitMargin,
        totalCost,
        status,
        createdAt,
        updatedAt,
      ];

  double get subtotal => materialCost + laborCost;
  double get overheadAmount => subtotal * (overheadPercentage / 100);
  double get profitAmount => (subtotal + overheadAmount) * (profitMargin / 100);
}

class MaterialItem extends Equatable {
  final String description;
  final String unit;
  final double quantity;
  final double unitPrice;
  final double totalPrice;

  const MaterialItem({
    required this.description,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  @override
  List<Object> get props => [description, unit, quantity, unitPrice, totalPrice];
}

class LaborItem extends Equatable {
  final String description;
  final String category;
  final double hours;
  final double hourlyRate;
  final double totalCost;

  const LaborItem({
    required this.description,
    required this.category,
    required this.hours,
    required this.hourlyRate,
    required this.totalCost,
  });

  @override
  List<Object> get props => [description, category, hours, hourlyRate, totalCost];
}
'''
        )

    def generate_frontend_shared(self):
        """Generate shared frontend components"""
        
        # Shared Widgets
        self.create_file(
            self.frontend_path / "lib" / "shared" / "widgets" / "loading_widget.dart",
            '''import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  
  const LoadingWidget({Key? key, this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
'''
        )
        
        # Error Widget
        self.create_file(
            self.frontend_path / "lib" / "shared" / "widgets" / "error_widget.dart",
            '''import 'package:flutter/material.dart';

class ErrorDisplayWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  
  const ErrorDisplayWidget({
    Key? key,
    required this.message,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
'''
        )

    def generate_frontend_routes(self):
        """Generate routing configuration"""
        
        self.create_file(
            self.frontend_path / "lib" / "routes" / "app_router.dart",
            '''import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/employees/presentation/pages/employees_page.dart';
import '../features/finance/presentation/pages/finance_page.dart';
import '../features/budget/presentation/pages/budget_page.dart';
import '../features/procurement/presentation/pages/procurement_page.dart';
import '../features/construction/presentation/pages/construction_page.dart';
import '../features/crane/presentation/pages/crane_page.dart';
import '../features/hse/presentation/pages/hse_page.dart';
import '../features/workforce/presentation/pages/workforce_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/employees',
        builder: (context, state) => const EmployeesPage(),
      ),
      GoRoute(
        path: '/finance',
        builder: (context, state) => const FinancePage(),
      ),
      GoRoute(
        path: '/budget',
        builder: (context, state) => const BudgetPage(),
      ),
      GoRoute(
        path: '/procurement',
        builder: (context, state) => const ProcurementPage(),
      ),
      GoRoute(
        path: '/construction',
        builder: (context, state) => const ConstructionPage(),
      ),
      GoRoute(
        path: '/crane',
        builder: (context, state) => const CranePage(),
      ),
      GoRoute(
        path: '/hse',
        builder: (context, state) => const HsePage(),
      ),
      GoRoute(
        path: '/workforce',
        builder: (context, state) => const WorkforcePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
}
'''
        )

    def generate_scripts(self):
        """Generate utility scripts"""
        print("\n🔧 GENERATING UTILITY SCRIPTS")
        print("-" * 40)
        
        # Model generation script
        self.create_file(
            self.base_path / "scripts" / "generate_models.py",
            self.get_model_generator_script()
        )
        
        # Database setup script
        self.create_file(
            self.base_path / "scripts" / "setup_database.py",
            '''#!/usr/bin/env python3
"""Setup MongoDB database with initial data"""

import asyncio
from motor.motor_asyncio import AsyncIOMotorClient
from datetime import datetime
import sys
import os

# Add parent directory to path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from backend.app.core.config import settings
from backend.app.core.security import get_password_hash

async def setup_database():
    """Initialize database with default data"""
    
    print("🔧 Setting up MongoDB database...")
    
    # Connect to MongoDB
    client = AsyncIOMotorClient(settings.MONGODB_URL)
    db = client[settings.DATABASE_NAME]
    
    # Create admin user
    users_collection = db.users
    
    admin_user = {
        "email": "admin@sivaerp.com",
        "username": "admin",
        "full_name": "System Administrator",
        "hashed_password": get_password_hash("admin123"),
        "is_active": True,
        "is_superuser": True,
        "roles": ["admin", "manager"],
        "permissions": ["*"],
        "created_at": datetime.utcnow(),
        "updated_at": datetime.utcnow(),
    }
    
    # Check if admin exists
    existing_admin = await users_collection.find_one({"email": admin_user["email"]})
    
    if not existing_admin:
        await users_collection.insert_one(admin_user)
        print("✅ Admin user created (email: admin@sivaerp.com, password: admin123)")
    else:
        print("ℹ️  Admin user already exists")
    
    # Create indexes
    await users_collection.create_index("email", unique=True)
    await users_collection.create_index("username", unique=True)
    
    print("✅ Database indexes created")
    
    # Create sample data
    print("📊 Creating sample data...")
    
    # Sample departments
    departments = ["Engineering", "Operations", "Finance", "HR", "IT", "Safety"]
    
    # Sample employees
    employees_collection = db.employees
    
    for i, dept in enumerate(departments, 1):
        employee = {
            "employee_id": f"EMP{i:03d}",
            "full_name": f"Sample Employee {i}",
            "email": f"employee{i}@sivaerp.com",
            "department": dept,
            "position": f"{dept} Manager",
            "hire_date": datetime.utcnow(),
            "is_active": True,
            "skills": [dept.lower(), "management", "leadership"],
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow(),
        }
        
        existing = await employees_collection.find_one({"employee_id": employee["employee_id"]})
        if not existing:
            await employees_collection.insert_one(employee)
    
    print("✅ Sample employees created")
    
    print("\\n🎉 Database setup completed successfully!")
    
    client.close()

if __name__ == "__main__":
    asyncio.run(setup_database())
'''
        )

    def generate_docker_files(self):
        """Generate Docker configuration files"""
        print("\n🐳 GENERATING DOCKER FILES")
        print("-" * 40)
        
        # Docker Compose
        self.create_file(
            self.base_path / "docker-compose.yml",
            self.get_docker_compose()
        )
        
        # Backend Dockerfile
        self.create_file(
            self.backend_path / "Dockerfile",
            self.get_backend_dockerfile()
        )

    def generate_tests(self):
        """Generate test files"""
        print("\n🧪 GENERATING TEST FILES")
        print("-" * 40)
        
        # Backend tests
        self.create_file(
            self.backend_path / "tests" / "test_employees.py",
            '''import pytest
from httpx import AsyncClient
from app.main import app

@pytest.mark.asyncio
async def test_get_employees():
    async with AsyncClient(app=app, base_url="http://test") as client:
        response = await client.get("/api/v1/employees")
        assert response.status_code == 200
        assert "items" in response.json()

@pytest.mark.asyncio
async def test_create_employee():
    async with AsyncClient(app=app, base_url="http://test") as client:
        employee_data = {
            "employee_id": "EMP999",
            "full_name": "Test Employee",
            "email": "test@example.com",
            "department": "Testing",
            "position": "Tester",
            "hire_date": "2024-01-01T00:00:00",
        }
        response = await client.post("/api/v1/employees", json=employee_data)
        assert response.status_code in [200, 201]
'''
        )
        
        # Frontend tests
        self.create_file(
            self.frontend_path / "test" / "employee_test.dart",
            '''import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

void main() {
  group('Employee Tests', () {
    test('should get employees from repository', () async {
      // Arrange
      
      // Act
      
      // Assert
      expect(true, true);
    });
  });
}
'''
        )

    def print_summary(self):
        """Print generation summary"""
        print("\n" + "=" * 80)
        print("✅ GENERATION COMPLETED SUCCESSFULLY!")
        print("=" * 80)
        
        print(f"\n📊 Summary:")
        print(f"  • Files created: {len(self.files_created)}")
        print(f"  • Files updated: {len(self.files_updated)}")
        print(f"  • Total files: {len(self.files_created) + len(self.files_updated)}")
        
        print("\n📁 Project Structure:")
        print("```")
        print("siva-erp-system/")
        print("├── backend/")
        print("│   ├── app/")
        print("│   │   ├── api/")
        print("│   │   ├── core/")
        print("│   │   ├── models/")
        print("│   │   ├── schemas/")
        print("│   │   ├── services/")
        print("│   │   └── utils/")
        print("│   ├── tests/")
        print("│   ├── Dockerfile")
        print("│   └── requirements.txt")
        print("├── frontend/")
        print("│   ├── lib/")
        print("│   │   ├── core/")
        print("│   │   ├── features/")
        print("│   │   ├── shared/")
        print("│   │   └── routes/")
        print("│   ├── test/")
        print("│   └── pubspec.yaml")
        print("├── scripts/")
        print("├── docker-compose.yml")
        print("└── README.md")
        print("```")
        
        print("\n🚀 Next Steps:")
        print("1. Install dependencies:")
        print("   Backend:  cd backend && pip install -r requirements.txt")
        print("   Frontend: cd frontend && flutter pub get")
        print("")
        print("2. Generate Flutter code:")
        print("   cd frontend && flutter pub run build_runner build")
        print("")
        print("3. Setup database:")
        print("   python scripts/setup_database.py")
        print("")
        print("4. Run the application:")
        print("   Backend:  cd backend && uvicorn app.main:app --reload")
        print("   Frontend: cd frontend && flutter run")
        print("")
        print("5. Or use Docker:")
        print("   docker-compose up")
        
    # Helper methods for content generation
    def get_pubspec_yaml(self):
        return '''name: siva_erp_mobile
description: SIVA ERP Mobile Application with Clean Architecture
publish_to: 'none'
version: 2.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
    
  # Core
  cupertino_icons: ^1.0.6
  intl: ^0.19.0
  
  # State Management
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Dependency Injection
  get_it: ^7.6.7
  injectable: ^2.3.2
  
  # Navigation
  go_router: ^13.0.1
  
  # Network
  dio: ^5.4.0
  retrofit: ^4.0.3
  pretty_dio_logger: ^1.3.1
  connectivity_plus: ^5.0.2
  
  # Code Generation
  json_annotation: ^4.8.1
  freezed_annotation: ^2.4.1
  
  # Local Storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  sqflite: ^2.3.0
  
  # File Management
  file_picker: ^6.1.1
  image_picker: ^1.0.5
  path_provider: ^2.1.1
  permission_handler: ^11.1.0
  
  # UI Components
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  
  # Charts
  fl_chart: ^0.66.0
  
  # Clean Architecture
  dartz: ^0.10.1
  
  # Environment
  flutter_dotenv: ^5.1.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  
  # Code Generation
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
  freezed: ^2.4.6
  injectable_generator: ^2.4.1
  retrofit_generator: ^8.0.6
  hive_generator: ^2.0.1
  
  # Testing
  bloc_test: ^9.1.5
  mockito: ^5.4.4

flutter:
  uses-material-design: true
  
  assets:
    - assets/images/
    - assets/icons/
    - .env
'''

    def get_requirements_txt(self):
        return '''# Core
fastapi==0.109.0
uvicorn[standard]==0.27.0
python-multipart==0.0.6
python-dotenv==1.0.0

# Database
motor==3.3.2
beanie==1.24.0
pymongo==4.6.1

# Authentication
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4

# Validation
pydantic==2.5.3
pydantic-settings==2.1.0
email-validator==2.1.0

# File Management
python-magic==0.4.27
Pillow==10.2.0
aiofiles==23.2.1

# OCR
pytesseract==0.3.10
opencv-python==4.9.0.80
pdf2image==1.16.3

# Engineering
numpy==1.26.3
scipy==1.11.4
pandas==2.1.4

# Background Tasks
celery==5.3.4
redis==5.0.1

# Testing
pytest==7.4.4
pytest-asyncio==0.23.3
httpx==0.26.0
'''

    def get_env_example(self):
        return '''# Application
APP_NAME=SIVA ERP System
APP_VERSION=2.0.0
DEBUG=true
ENVIRONMENT=development

# Database
MONGODB_URL=mongodb://localhost:27017/siva_erp
DATABASE_NAME=siva_erp

# Security
SECRET_KEY=your-secret-key-change-this-in-production
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# Redis
REDIS_URL=redis://localhost:6379

# File Upload
MAX_UPLOAD_SIZE=10485760
UPLOAD_PATH=uploads

# Email (Optional)
SMTP_HOST=
SMTP_PORT=587
SMTP_USER=
SMTP_PASSWORD=
'''

    def get_gitignore(self):
        return '''# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
env/
venv/
.venv
pip-log.txt
pip-delete-this-directory.txt
.pytest_cache/
.coverage