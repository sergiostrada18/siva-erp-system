import { AuthRepository } from '../repositories/AuthRepository';
import { LoginRequest, RegisterRequest } from '../entities/Auth';
import { User } from '../entities/User';

export class AuthUseCases {
  constructor(private authRepository: AuthRepository) {}

  async login(credentials: LoginRequest) {
    const response = await this.authRepository.login(credentials);
    this.authRepository.setToken(response.access_token);
    return response;
  }

  async register(userData: RegisterRequest) {
    return await this.authRepository.register(userData);
  }

  async logout() {
    await this.authRepository.logout();
    this.authRepository.removeToken();
  }

  async getCurrentUser(): Promise<User | null> {
    return await this.authRepository.getCurrentUser();
  }

  isAuthenticated(): boolean {
    return this.authRepository.isAuthenticated();
  }

  async refreshToken(): Promise<string> {
    const newToken = await this.authRepository.refreshToken();
    this.authRepository.setToken(newToken);
    return newToken;
  }
}