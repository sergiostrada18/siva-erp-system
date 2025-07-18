// Core configuration for the application
export const config = {
  apiBaseUrl: import.meta.env.VITE_API_BASE_URL || 'http://localhost:8001/api/v1',
  appName: 'Sistema ERP Integral',
  version: '1.0.0',
  defaultPageSize: 20,
  maxFileSize: 10 * 1024 * 1024, // 10MB
  supportedImageTypes: ['image/jpeg', 'image/png', 'image/gif'],
  supportedDocumentTypes: ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'],
  tokenStorageKey: 'erp_auth_token',
  userStorageKey: 'erp_user_data',
  refreshTokenStorageKey: 'erp_refresh_token',
  tokenExpirationBuffer: 5 * 60 * 1000, // 5 minutes in milliseconds
  debounceDelay: 300,
  queryStaleTime: 5 * 60 * 1000, // 5 minutes
  queryCacheTime: 10 * 60 * 1000, // 10 minutes
} as const;

export default config;