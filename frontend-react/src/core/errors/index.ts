// Custom error classes for the application
export class AppError extends Error {
  constructor(
    message: string,
    public code?: string | number,
    public field?: string
  ) {
    super(message);
    this.name = 'AppError';
  }
}

export class NetworkError extends AppError {
  constructor(message: string = 'Error de conexión') {
    super(message, 'NETWORK_ERROR');
    this.name = 'NetworkError';
  }
}

export class AuthenticationError extends AppError {
  constructor(message: string = 'Error de autenticación') {
    super(message, 'AUTH_ERROR');
    this.name = 'AuthenticationError';
  }
}

export class AuthorizationError extends AppError {
  constructor(message: string = 'No tienes permisos para realizar esta acción') {
    super(message, 'PERMISSION_ERROR');
    this.name = 'AuthorizationError';
  }
}

export class ValidationError extends AppError {
  constructor(message: string, field?: string) {
    super(message, 'VALIDATION_ERROR', field);
    this.name = 'ValidationError';
  }
}

export class NotFoundError extends AppError {
  constructor(message: string = 'Recurso no encontrado') {
    super(message, 'NOT_FOUND');
    this.name = 'NotFoundError';
  }
}

export class ServerError extends AppError {
  constructor(message: string = 'Error interno del servidor') {
    super(message, 'SERVER_ERROR');
    this.name = 'ServerError';
  }
}

// Error utility functions
export const handleApiError = (error: any): AppError => {
  if (error.response) {
    const { status, data } = error.response;
    
    switch (status) {
      case 401:
        return new AuthenticationError(data?.message || 'Sesión expirada');
      case 403:
        return new AuthorizationError(data?.message);
      case 404:
        return new NotFoundError(data?.message);
      case 422:
        return new ValidationError(data?.message, data?.field);
      case 500:
        return new ServerError(data?.message);
      default:
        return new AppError(data?.message || 'Error desconocido', status);
    }
  }
  
  if (error.request) {
    return new NetworkError('No se pudo conectar con el servidor');
  }
  
  return new AppError(error.message || 'Error desconocido');
};

export const formatError = (error: AppError): string => {
  return error.message;
};