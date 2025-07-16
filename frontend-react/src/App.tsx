import { useEffect } from 'react';
import AppRouter from './presentation/components/AppRouter';
import { initializeAuth } from './presentation/store/authStore';
import './index.css';

function App() {
  useEffect(() => {
    // Initialize authentication state on app start
    initializeAuth();
  }, []);

  return (
    <div className="App">
      <AppRouter />
    </div>
  );
}

export default App;
