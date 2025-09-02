// ============================================================================
// SIVA ERP - CONFIGURACIÓN DE AXIOS Y API
// ============================================================================

import axios, { AxiosInstance, AxiosResponse, AxiosError } from 'axios';

// Configuración base de la API
const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:8000/api/v1';

// Crear instancia de Axios
const apiClient: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// ============================================================================
// INTERCEPTORS
// ============================================================================

// Interceptor de requests - añadir token de autenticación
apiClient.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    
    // Log de requests en desarrollo
    if (process.env.NODE_ENV === 'development') {
      console.log('🚀 Request:', {
        method: config.method?.toUpperCase(),
        url: config.url,
        data: config.data,
      });
    }
    
    return config;
  },
  (error) => {
    console.error('❌ Request Error:', error);
    return Promise.reject(error);
  }
);

// Interceptor de responses - manejo global de errores
apiClient.interceptors.response.use(
  (response: AxiosResponse) => {
    // Log de responses exitosas en desarrollo
    if (process.env.NODE_ENV === 'development') {
      console.log('✅ Response:', {
        status: response.status,
        url: response.config.url,
        data: response.data,
      });
    }
    
    return response;
  },
  (error: AxiosError) => {
    console.error('❌ Response Error:', {
      status: error.response?.status,
      url: error.config?.url,
      message: error.message,
      data: error.response?.data,
    });

    // Manejo específico de errores de autenticación
    if (error.response?.status === 401) {
      // Token expirado o inválido
      localStorage.removeItem('auth_token');
      localStorage.removeItem('user_data');
      window.location.href = '/login';
    }

    // Manejo de errores de autorización
    if (error.response?.status === 403) {
      console.warn('🚫 Access Denied: Insufficient permissions');
    }

    // Manejo de errores del servidor
    if (error.response?.status && error.response.status >= 500) {
      console.error('🔥 Server Error: Internal server error');
    }

    return Promise.reject(error);
  }
);

// ============================================================================
// FUNCIONES DE API GENÉRICAS
// ============================================================================

export class ApiService {
  
  // GET request genérico
  static async get<T>(endpoint: string, params?: Record<string, any>): Promise<T> {
    const response = await apiClient.get<T>(endpoint, { params });
    return response.data;
  }

  // POST request genérico
  static async post<T>(endpoint: string, data?: any): Promise<T> {
    const response = await apiClient.post<T>(endpoint, data);
    return response.data;
  }

  // PUT request genérico
  static async put<T>(endpoint: string, data?: any): Promise<T> {
    const response = await apiClient.put<T>(endpoint, data);
    return response.data;
  }

  // PATCH request genérico
  static async patch<T>(endpoint: string, data?: any): Promise<T> {
    const response = await apiClient.patch<T>(endpoint, data);
    return response.data;
  }

  // DELETE request genérico
  static async delete<T>(endpoint: string): Promise<T> {
    const response = await apiClient.delete<T>(endpoint);
    return response.data;
  }

  // Upload de archivos
  static async uploadFile<T>(
    endpoint: string, 
    file: File, 
    additionalData?: Record<string, any>
  ): Promise<T> {
    const formData = new FormData();
    formData.append('file', file);
    
    if (additionalData) {
      Object.entries(additionalData).forEach(([key, value]) => {
        formData.append(key, value);
      });
    }

    const response = await apiClient.post<T>(endpoint, formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });
    
    return response.data;
  }

  // Download de archivos
  static async downloadFile(endpoint: string, filename?: string): Promise<void> {
    const response = await apiClient.get(endpoint, {
      responseType: 'blob',
    });

    const url = window.URL.createObjectURL(new Blob([response.data]));
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', filename || 'download');
    document.body.appendChild(link);
    link.click();
    link.remove();
    window.URL.revokeObjectURL(url);
  }
}

// ============================================================================
// SERVICIOS ESPECÍFICOS DE API
// ============================================================================

// Servicio de Autenticación
export class AuthApi {
  static async login(email: string, password: string) {
    return ApiService.post('/auth/login', { email, password });
  }

  static async logout() {
    return ApiService.post('/auth/logout');
  }

  static async refreshToken() {
    return ApiService.post('/auth/refresh');
  }

  static async getCurrentUser() {
    return ApiService.get('/auth/me');
  }

  static async changePassword(currentPassword: string, newPassword: string) {
    return ApiService.post('/auth/change-password', {
      currentPassword,
      newPassword,
    });
  }
}

// Servicio de Empleados
export class EmployeesApi {
  static async getEmployees(params?: Record<string, any>) {
    return ApiService.get('/hr/employees', params);
  }

  static async getEmployee(id: string) {
    return ApiService.get(`/hr/employees/${id}`);
  }

  static async createEmployee(data: any) {
    return ApiService.post('/hr/employees', data);
  }

  static async updateEmployee(id: string, data: any) {
    return ApiService.put(`/hr/employees/${id}`, data);
  }

  static async deleteEmployee(id: string) {
    return ApiService.delete(`/hr/employees/${id}`);
  }

  static async uploadEmployeeDocument(employeeId: string, file: File, category: string) {
    return ApiService.uploadFile(`/hr/employees/${employeeId}/documents`, file, { category });
  }

  static async getEmployeeDocuments(employeeId: string) {
    return ApiService.get(`/hr/employees/${employeeId}/documents`);
  }
}

// Servicio de Activos
export class AssetsApi {
  static async getAssets(params?: Record<string, any>) {
    return ApiService.get('/assets', params);
  }

  static async getAsset(id: string) {
    return ApiService.get(`/assets/${id}`);
  }

  static async createAsset(data: any) {
    return ApiService.post('/assets', data);
  }

  static async updateAsset(id: string, data: any) {
    return ApiService.put(`/assets/${id}`, data);
  }

  static async deleteAsset(id: string) {
    return ApiService.delete(`/assets/${id}`);
  }

  static async uploadAssetPhoto(assetId: string, file: File, description?: string) {
    return ApiService.uploadFile(`/assets/${assetId}/photos`, file, { description });
  }
}

// Servicio de Resguardos
export class CustodyApi {
  static async getCustodyAssignments(params?: Record<string, any>) {
    return ApiService.get('/custody', params);
  }

  static async createCustodyAssignment(data: any) {
    return ApiService.post('/custody', data);
  }

  static async returnCustodyAssets(custodyId: string, data: any) {
    return ApiService.post(`/custody/${custodyId}/return`, data);
  }

  static async getCustodyHistory(custodyId: string) {
    return ApiService.get(`/custody/${custodyId}/history`);
  }
}

// Servicio de Proveedores
export class SuppliersApi {
  static async getSuppliers(params?: Record<string, any>) {
    return ApiService.get('/procurement/suppliers', params);
  }

  static async getSupplier(id: string) {
    return ApiService.get(`/procurement/suppliers/${id}`);
  }

  static async createSupplier(data: any) {
    return ApiService.post('/procurement/suppliers', data);
  }

  static async updateSupplier(id: string, data: any) {
    return ApiService.put(`/procurement/suppliers/${id}`, data);
  }

  static async updateSupplierStatus(id: string, isActive: boolean) {
    return ApiService.patch(`/procurement/suppliers/${id}/status`, { isActive });
  }
}

// Servicio de Requisiciones
export class RequisitionsApi {
  static async getRequisitions(params?: Record<string, any>) {
    return ApiService.get('/procurement/requisitions', params);
  }

  static async getRequisition(id: string) {
    return ApiService.get(`/procurement/requisitions/${id}`);
  }

  static async createRequisition(data: any) {
    return ApiService.post('/procurement/requisitions', data);
  }

  static async updateRequisition(id: string, data: any) {
    return ApiService.put(`/procurement/requisitions/${id}`, data);
  }

  static async approveRequisition(id: string, data: any) {
    return ApiService.post(`/procurement/requisitions/${id}/approve`, data);
  }

  static async rejectRequisition(id: string, reason: string) {
    return ApiService.post(`/procurement/requisitions/${id}/reject`, { reason });
  }
}

// Servicio de Logística
export class LogisticsApi {
  static async getLogisticsAssets(params?: Record<string, any>) {
    return ApiService.get('/logistics/assets', params);
  }

  static async getLogisticsAsset(id: string) {
    return ApiService.get(`/logistics/assets/${id}`);
  }

  static async createLogisticsAsset(data: any) {
    return ApiService.post('/logistics/assets', data);
  }

  static async updateLogisticsAsset(id: string, data: any) {
    return ApiService.put(`/logistics/assets/${id}`, data);
  }

  static async getMaintenanceRecords(params?: Record<string, any>) {
    return ApiService.get('/logistics/maintenance', params);
  }

  static async createMaintenanceRecord(data: any) {
    return ApiService.post('/logistics/maintenance', data);
  }

  static async getFuelRecords(params?: Record<string, any>) {
    return ApiService.get('/logistics/fuel', params);
  }

  static async createFuelRecord(data: any) {
    return ApiService.post('/logistics/fuel', data);
  }

  static async getLogisticsStats() {
    return ApiService.get('/logistics/stats');
  }

  static async getMaintenanceAlerts() {
    return ApiService.get('/logistics/alerts/maintenance');
  }
}

// Servicio de Proyectos
export class ProjectsApi {
  static async getProjects(params?: Record<string, any>) {
    return ApiService.get('/projects', params);
  }

  static async getProject(id: string) {
    return ApiService.get(`/projects/${id}`);
  }

  static async createProject(data: any) {
    return ApiService.post('/projects', data);
  }

  static async updateProject(id: string, data: any) {
    return ApiService.put(`/projects/${id}`, data);
  }

  static async getProjectActivities(projectId: string) {
    return ApiService.get(`/projects/${projectId}/activities`);
  }

  static async createProjectActivity(projectId: string, data: any) {
    return ApiService.post(`/projects/${projectId}/activities`, data);
  }

  static async updateActivityProgress(activityId: string, progress: number) {
    return ApiService.patch(`/activities/${activityId}/progress`, { progress });
  }
}

// Servicio de Tareas
export class TasksApi {
  static async getTasks(params?: Record<string, any>) {
    return ApiService.get('/tasks', params);
  }

  static async getTask(id: string) {
    return ApiService.get(`/tasks/${id}`);
  }

  static async createTask(data: any) {
    return ApiService.post('/tasks', data);
  }

  static async updateTask(id: string, data: any) {
    return ApiService.put(`/tasks/${id}`, data);
  }

  static async updateTaskStatus(id: string, status: string) {
    return ApiService.patch(`/tasks/${id}/status`, { status });
  }

  static async assignTask(id: string, assignedTo: string) {
    return ApiService.patch(`/tasks/${id}/assign`, { assignedTo });
  }

  static async addTaskComment(taskId: string, content: string) {
    return ApiService.post(`/tasks/${taskId}/comments`, { content });
  }
}

// Servicio de IT
export class ITApi {
  static async getITAssets(params?: Record<string, any>) {
    return ApiService.get('/it/assets', params);
  }

  static async getITTickets(params?: Record<string, any>) {
    return ApiService.get('/it/tickets', params);
  }

  static async createITTicket(data: any) {
    return ApiService.post('/it/tickets', data);
  }

  static async updateITTicket(id: string, data: any) {
    return ApiService.put(`/it/tickets/${id}`, data);
  }

  static async resolveITTicket(id: string, resolution: string) {
    return ApiService.patch(`/it/tickets/${id}/resolve`, { resolution });
  }

  static async addTicketComment(ticketId: string, content: string, isInternal: boolean = false) {
    return ApiService.post(`/it/tickets/${ticketId}/comments`, { content, isInternal });
  }
}

// Servicio de HSE
export class HSEApi {
  static async getHSERecords(params?: Record<string, any>) {
    return ApiService.get('/hse/records', params);
  }

  static async createHSERecord(data: any) {
    return ApiService.post('/hse/records', data);
  }

  static async updateHSERecord(id: string, data: any) {
    return ApiService.put(`/hse/records/${id}`, data);
  }

  static async closeHSERecord(id: string, correctedActions: string) {
    return ApiService.patch(`/hse/records/${id}/close`, { correctedActions });
  }
}

// Servicio de Dashboard
export class DashboardApi {
  static async getDashboardStats() {
    return ApiService.get('/dashboard/stats');
  }

  static async getRecentActivities() {
    return ApiService.get('/dashboard/recent-activities');
  }

  static async getAlerts() {
    return ApiService.get('/dashboard/alerts');
  }

  static async getChartsData(type: string, period: string) {
    return ApiService.get(`/dashboard/charts/${type}`, { period });
  }
}

// Servicio de Auditoría
export class AuditApi {
  static async getAuditLogs(params?: Record<string, any>) {
    return ApiService.get('/audit/logs', params);
  }

  static async exportAuditLogs(filters: any) {
    return ApiService.downloadFile('/audit/export', 'audit-logs.xlsx');
  }
}

// Servicio de Usuarios
export class UsersApi {
  static async getUsers(params?: Record<string, any>) {
    return ApiService.get('/users', params);
  }

  static async getUser(id: string) {
    return ApiService.get(`/users/${id}`);
  }

  static async createUser(data: any) {
    return ApiService.post('/users', data);
  }

  static async updateUser(id: string, data: any) {
    return ApiService.put(`/users/${id}`, data);
  }

  static async updateUserStatus(id: string, isActive: boolean) {
    return ApiService.patch(`/users/${id}/status`, { isActive });
  }

  static async getRoles() {
    return ApiService.get('/users/roles');
  }

  static async getPermissions() {
    return ApiService.get('/users/permissions');
  }
}

export default apiClient;
