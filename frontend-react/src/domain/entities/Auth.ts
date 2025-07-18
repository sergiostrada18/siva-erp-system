export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  access_token: string;
  token_type: string;
  user: {
    id: string;
    email: string;
    full_name: string;
    role: string;
    is_active: boolean;
    is_superuser: boolean;
  };
}

export interface RegisterRequest {
  email: string;
  password: string;
  fullName: string;
  role?: string;
}