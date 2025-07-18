import { LoginRequest, LoginResponse, RegisterRequest } from '../entities/Auth';
import { User } from '../entities/User';

export interface AuthRepository {
  login(credentials: LoginRequest): Promise<LoginResponse>;
  register(userData: RegisterRequest): Promise<User>;
  logout(): Promise<void>;
  getCurrentUser(): Promise<User | null>;
  refreshToken(): Promise<string>;
  isAuthenticated(): boolean;
  getStoredToken(): string | null;
  setToken(token: string): void;
  removeToken(): void;
}