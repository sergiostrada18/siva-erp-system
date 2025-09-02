// ============================================================================
// SIVA ERP - DASHBOARD PRINCIPAL
// ============================================================================

import React, { useEffect, useState } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  LinearProgress,
  Avatar,
  List,
  ListItem,
  ListItemText,
  ListItemAvatar,
  Button,
  Paper,
  Alert,
  Fab,
  Stack,
} from '@mui/material';
import {
  TrendingUp,
  People,
  Inventory,
  Assignment,
  Computer,
  // DirectionsCar, // Comentado - no usado
  Security,
  Business,
  Add,
  // CheckCircle, // Comentado - no usado
} from '@mui/icons-material';
import { useNavigate } from 'react-router-dom';
import { useAuth, usePermissions } from '../stores/authStore';

// ============================================================================
// COMPONENTE DE TARJETA DE ESTADÍSTICA
// ============================================================================

interface StatCardProps {
  title: string;
  value: number;
  icon: React.ReactElement;
  color: string;
  trend?: number;
  onClick?: () => void;
}

const StatCard: React.FC<StatCardProps> = ({
  title,
  value,
  icon,
  color,
  trend,
  onClick,
}) => (
  <Card
    sx={{
      cursor: onClick ? 'pointer' : 'default',
      transition: 'transform 0.2s, box-shadow 0.2s',
      '&:hover': onClick
        ? {
            transform: 'translateY(-4px)',
            boxShadow: 4,
          }
        : {},
      minHeight: 140,
    }}
    onClick={onClick}
  >
    <CardContent>
      <Box sx={{ display: 'flex', alignItems: 'center', mb: 2 }}>
        <Avatar sx={{ bgcolor: color, mr: 2 }}>{icon}</Avatar>
        <Box sx={{ flexGrow: 1 }}>
          <Typography color="text.secondary" gutterBottom>
            {title}
          </Typography>
          <Typography variant="h4" component="div" sx={{ fontWeight: 'bold' }}>
            {value.toLocaleString()}
          </Typography>
        </Box>
      </Box>
      {trend !== undefined && (
        <Box sx={{ display: 'flex', alignItems: 'center' }}>
          <TrendingUp
            sx={{
              color: trend >= 0 ? 'success.main' : 'error.main',
              mr: 0.5,
            }}
          />
          <Typography
            variant="body2"
            sx={{
              color: trend >= 0 ? 'success.main' : 'error.main',
            }}
          >
            {trend >= 0 ? '+' : ''}
            {trend}% vs mes anterior
          </Typography>
        </Box>
      )}
    </CardContent>
  </Card>
);

// ============================================================================
// COMPONENTE DE ACTIVIDADES RECIENTES
// ============================================================================

interface RecentActivity {
  id: string;
  description: string;
  user: string;
  timestamp: string;
  icon: React.ReactElement;
  color: string;
}

const RecentActivities: React.FC = () => {
  const [activities] = useState<RecentActivity[]>([
    {
      id: '1',
      description: 'Nuevo activo registrado: Laptop Dell',
      user: 'Juan Pérez',
      timestamp: '2 min',
      icon: <Computer />,
      color: 'primary.main',
    },
    {
      id: '2',
      description: 'Empleado actualizado: María García',
      user: 'Admin',
      timestamp: '15 min',
      icon: <People />,
      color: 'success.main',
    },
    {
      id: '3',
      description: 'Resguardo asignado a Carlos López',
      user: 'Ana Martín',
      timestamp: '1 hora',
      icon: <Security />,
      color: 'warning.main',
    },
  ]);

  return (
    <Card>
      <CardContent>
        <Typography variant="h6" gutterBottom>
          Actividades Recientes
        </Typography>
        <List>
          {activities.map((activity) => (
            <ListItem key={activity.id} divider>
              <ListItemAvatar>
                <Avatar sx={{ bgcolor: activity.color }}>
                  {activity.icon}
                </Avatar>
              </ListItemAvatar>
              <ListItemText
                primary={activity.description}
                secondary={`${activity.user} • hace ${activity.timestamp}`}
              />
            </ListItem>
          ))}
        </List>
        <Button fullWidth variant="outlined" sx={{ mt: 2 }}>
          Ver todas las actividades
        </Button>
      </CardContent>
    </Card>
  );
};

// ============================================================================
// COMPONENTE PRINCIPAL DEL DASHBOARD
// ============================================================================

const DashboardPage: React.FC = () => {
  const navigate = useNavigate();
  const { user } = useAuth();
  // const { hasPermission } = usePermissions(); // Para uso futuro
  
  const [loading, setLoading] = useState(true);

  // Simular carga de datos
  useEffect(() => {
    const timer = setTimeout(() => {
      setLoading(false);
    }, 1000);
    return () => clearTimeout(timer);
  }, []);

  if (loading) {
    return (
      <Box sx={{ width: '100%', mt: 2 }}>
        <LinearProgress />
      </Box>
    );
  }

  return (
    <Box>
      {/* Bienvenida */}
      <Paper sx={{ p: 3, mb: 3, background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)' }}>
        <Typography variant="h4" sx={{ color: 'white', fontWeight: 'bold' }}>
          ¡Bienvenido, {user?.name}!
        </Typography>
        <Typography variant="h6" sx={{ color: 'white', opacity: 0.9 }}>
          {new Date().toLocaleDateString('es-ES', {
            weekday: 'long',
            year: 'numeric',
            month: 'long',
            day: 'numeric',
          })}
        </Typography>
        <Typography sx={{ color: 'white', opacity: 0.8, mt: 1 }}>
          Rol: {user?.role?.name} • Sistema ERP SIVA
        </Typography>
      </Paper>

      {/* Estadísticas principales en stack */}
      <Stack spacing={3} sx={{ mb: 3 }}>
        <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
          <StatCard
            title="Total Empleados"
            value={150}
            icon={<People />}
            color="primary.main"
            trend={5.2}
            onClick={() => navigate('/employees')}
          />
          <StatCard
            title="Activos Totales"
            value={320}
            icon={<Inventory />}
            color="success.main"
            trend={2.1}
            onClick={() => navigate('/assets')}
          />
          <StatCard
            title="Resguardos Activos"
            value={120}
            icon={<Security />}
            color="warning.main"
            trend={-1.5}
            onClick={() => navigate('/custody')}
          />
        </Stack>
        
        <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
          <StatCard
            title="Proyectos Activos"
            value={12}
            icon={<Assignment />}
            color="info.main"
            trend={8.3}
            onClick={() => navigate('/projects')}
          />
          <StatCard
            title="Tickets IT Abiertos"
            value={25}
            icon={<Computer />}
            color="error.main"
            trend={-12.4}
            onClick={() => navigate('/it/tickets')}
          />
          <StatCard
            title="Requisiciones Pendientes"
            value={8}
            icon={<Business />}
            color="secondary.main"
            trend={3.7}
            onClick={() => navigate('/requisitions')}
          />
        </Stack>
      </Stack>

      {/* Segunda fila */}
      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={3}>
        <Box sx={{ flex: 2 }}>
          <RecentActivities />
        </Box>
        
        <Box sx={{ flex: 1 }}>
          <Card>
            <CardContent>
              <Typography variant="h6" gutterBottom>
                Alertas Importantes
              </Typography>
              <Alert severity="warning" sx={{ mb: 2 }}>
                <Typography variant="subtitle2">Mantenimiento Pendiente</Typography>
                <Typography variant="body2">3 vehículos requieren mantenimiento</Typography>
              </Alert>
              <Alert severity="error" sx={{ mb: 2 }}>
                <Typography variant="subtitle2">Resguardos Vencidos</Typography>
                <Typography variant="body2">2 empleados con resguardos vencidos</Typography>
              </Alert>
              <Alert severity="info">
                <Typography variant="subtitle2">Nuevas Requisiciones</Typography>
                <Typography variant="body2">5 requisiciones pendientes</Typography>
              </Alert>
            </CardContent>
          </Card>
        </Box>
      </Stack>

      {/* FAB para acciones rápidas */}
      <Fab
        color="primary"
        aria-label="add"
        sx={{
          position: 'fixed',
          bottom: 24,
          right: 24,
        }}
        onClick={() => navigate('/employees/new')}
      >
        <Add />
      </Fab>
    </Box>
  );
};

export default DashboardPage;
