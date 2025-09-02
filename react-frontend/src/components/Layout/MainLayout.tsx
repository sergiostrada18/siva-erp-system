// ============================================================================
// SIVA ERP - COMPONENTE DE LAYOUT PRINCIPAL
// ============================================================================

import React, { useState, useEffect } from 'react';
import {
  AppBar,
  Box,
  CssBaseline,
  Drawer,
  IconButton,
  List,
  ListItem,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Toolbar,
  Typography,
  Avatar,
  Menu,
  MenuItem,
  Divider,
  Badge,
  Tooltip,
  Breadcrumbs,
  Link as MuiLink,
  Chip,
  Alert,
  Snackbar,
} from '@mui/material';
import {
  Menu as MenuIcon,
  AccountCircle,
  Logout,
  Settings,
  Dashboard,
  People,
  Inventory,
  Business,
  Assignment,
  Engineering,
  DirectionsCar,
  Construction,
  Security,
  Computer,
  Assessment,
  AdminPanelSettings,
  Notifications,
  Search,
  Home,
  ChevronRight,
} from '@mui/icons-material';
import { useNavigate, useLocation, Outlet } from 'react-router-dom';
import { useAuth, usePermissions } from '../../stores/authStore';

const drawerWidth = 280;

// ============================================================================
// CONFIGURACIÓN DE NAVEGACIÓN
// ============================================================================

interface NavItem {
  text: string;
  icon: React.ReactElement;
  path: string;
  permission?: string;
  children?: NavItem[];
}

const navigationItems: NavItem[] = [
  {
    text: 'Dashboard',
    icon: <Dashboard />,
    path: '/dashboard',
  },
  {
    text: 'Empleados',
    icon: <People />,
    path: '/employees',
    permission: 'employees',
    children: [
      { text: 'Lista de Empleados', icon: <People />, path: '/employees' },
      { text: 'Nuevo Empleado', icon: <People />, path: '/employees/new' },
      { text: 'Asistencia', icon: <Assignment />, path: '/attendance' },
    ],
  },
  {
    text: 'Activos',
    icon: <Inventory />,
    path: '/assets',
    permission: 'assets',
    children: [
      { text: 'Inventario', icon: <Inventory />, path: '/assets' },
      { text: 'Resguardos', icon: <Security />, path: '/custody' },
      { text: 'Nuevo Activo', icon: <Inventory />, path: '/assets/new' },
    ],
  },
  {
    text: 'Compras',
    icon: <Business />,
    path: '/procurement',
    permission: 'procurement',
    children: [
      { text: 'Proveedores', icon: <Business />, path: '/suppliers' },
      { text: 'Requisiciones', icon: <Assignment />, path: '/requisitions' },
      { text: 'Nueva Requisición', icon: <Assignment />, path: '/requisitions/new' },
    ],
  },
  {
    text: 'Logística',
    icon: <DirectionsCar />,
    path: '/logistics',
    permission: 'logistics',
    children: [
      { text: 'Vehículos', icon: <DirectionsCar />, path: '/logistics/vehicles' },
      { text: 'Mantenimiento', icon: <Engineering />, path: '/logistics/maintenance' },
      { text: 'Combustible', icon: <DirectionsCar />, path: '/logistics/fuel' },
      { text: 'Seguros', icon: <Security />, path: '/logistics/insurance' },
    ],
  },
  {
    text: 'Proyectos',
    icon: <Construction />,
    path: '/projects',
    permission: 'projects',
    children: [
      { text: 'Lista de Proyectos', icon: <Construction />, path: '/projects' },
      { text: 'Actividades', icon: <Assignment />, path: '/projects/activities' },
      { text: 'Nuevo Proyecto', icon: <Construction />, path: '/projects/new' },
    ],
  },
  {
    text: 'Tareas',
    icon: <Assignment />,
    path: '/tasks',
    permission: 'tasks',
    children: [
      { text: 'Mis Tareas', icon: <Assignment />, path: '/tasks/my' },
      { text: 'Todas las Tareas', icon: <Assignment />, path: '/tasks/all' },
      { text: 'Nueva Tarea', icon: <Assignment />, path: '/tasks/new' },
    ],
  },
  {
    text: 'HSE',
    icon: <Security />,
    path: '/hse',
    permission: 'hse',
    children: [
      { text: 'Incidentes', icon: <Security />, path: '/hse/incidents' },
      { text: 'Capacitación', icon: <Security />, path: '/hse/training' },
      { text: 'Equipos de Seguridad', icon: <Security />, path: '/hse/equipment' },
    ],
  },
  {
    text: 'Tecnología',
    icon: <Computer />,
    path: '/it',
    permission: 'it',
    children: [
      { text: 'Activos IT', icon: <Computer />, path: '/it/assets' },
      { text: 'Tickets', icon: <Computer />, path: '/it/tickets' },
      { text: 'Nuevo Ticket', icon: <Computer />, path: '/it/tickets/new' },
    ],
  },
  {
    text: 'Reportes',
    icon: <Assessment />,
    path: '/reports',
    permission: 'reports',
  },
  {
    text: 'Administración',
    icon: <AdminPanelSettings />,
    path: '/admin',
    permission: 'admin',
    children: [
      { text: 'Usuarios', icon: <People />, path: '/admin/users' },
      { text: 'Roles y Permisos', icon: <AdminPanelSettings />, path: '/admin/roles' },
      { text: 'Auditoría', icon: <Assessment />, path: '/admin/audit' },
      { text: 'Configuración', icon: <Settings />, path: '/admin/settings' },
    ],
  },
];

// ============================================================================
// COMPONENTE PRINCIPAL
// ============================================================================

const MainLayout: React.FC = () => {
  const navigate = useNavigate();
  const location = useLocation();
  const { user, logout } = useAuth();
  const { canRead, isAdmin } = usePermissions();

  // Estados locales
  const [mobileOpen, setMobileOpen] = useState(false);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [expandedItems, setExpandedItems] = useState<string[]>([]);
  const [notifications] = useState(3); // Mock notifications
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');

  // Efecto para cargar notificaciones
  useEffect(() => {
    // TODO: Cargar notificaciones reales de la API
  }, []);

  // Manejar apertura/cierre del drawer móvil
  const handleDrawerToggle = () => {
    setMobileOpen(!mobileOpen);
  };

  // Manejar menú de usuario
  const handleMenu = (event: React.MouseEvent<HTMLElement>) => {
    setAnchorEl(event.currentTarget);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
  };

  // Manejar logout
  const handleLogout = () => {
    logout();
    handleMenuClose();
    navigate('/login');
    setSnackbarMessage('Sesión cerrada correctamente');
    setSnackbarOpen(true);
  };

  // Manejar navegación
  const handleNavigation = (path: string) => {
    navigate(path);
    setMobileOpen(false);
  };

  // Expandir/contraer elementos del menú
  const toggleExpanded = (text: string) => {
    setExpandedItems(prev =>
      prev.includes(text)
        ? prev.filter(item => item !== text)
        : [...prev, text]
    );
  };

  // Filtrar elementos por permisos
  const filterNavItems = (items: NavItem[]): NavItem[] => {
    return items.filter(item => {
      if (!item.permission) return true;
      return isAdmin() || canRead(item.permission);
    });
  };

  // Generar breadcrumbs
  const generateBreadcrumbs = () => {
    const pathnames = location.pathname.split('/').filter(x => x);
    
    return (
      <Breadcrumbs
        aria-label="breadcrumb"
        separator={<ChevronRight fontSize="small" />}
        sx={{ mb: 2 }}
      >
        <MuiLink
          color="inherit"
          onClick={() => navigate('/dashboard')}
          sx={{ cursor: 'pointer', display: 'flex', alignItems: 'center' }}
        >
          <Home sx={{ mr: 0.5 }} fontSize="inherit" />
          Dashboard
        </MuiLink>
        {pathnames.map((value, index) => {
          const last = index === pathnames.length - 1;
          const to = `/${pathnames.slice(0, index + 1).join('/')}`;

          return last ? (
            <Typography color="text.primary" key={to}>
              {value.charAt(0).toUpperCase() + value.slice(1)}
            </Typography>
          ) : (
            <MuiLink
              color="inherit"
              onClick={() => navigate(to)}
              key={to}
              sx={{ cursor: 'pointer' }}
            >
              {value.charAt(0).toUpperCase() + value.slice(1)}
            </MuiLink>
          );
        })}
      </Breadcrumbs>
    );
  };

  // Contenido del drawer
  const drawerContent = (
    <div>
      <Toolbar>
        <Typography variant="h6" noWrap component="div" sx={{ fontWeight: 'bold' }}>
          SIVA ERP
        </Typography>
      </Toolbar>
      <Divider />
      
      <List>
        {filterNavItems(navigationItems).map((item) => (
          <div key={item.text}>
            <ListItem disablePadding>
              <ListItemButton
                onClick={() => {
                  if (item.children) {
                    toggleExpanded(item.text);
                  } else {
                    handleNavigation(item.path);
                  }
                }}
                selected={location.pathname === item.path}
              >
                <ListItemIcon>{item.icon}</ListItemIcon>
                <ListItemText primary={item.text} />
                {item.children && expandedItems.includes(item.text) ? '−' : '+'}
              </ListItemButton>
            </ListItem>
            
            {item.children && expandedItems.includes(item.text) && (
              <List component="div" disablePadding>
                {item.children.map((child) => (
                  <ListItemButton
                    key={child.text}
                    sx={{ pl: 4 }}
                    onClick={() => handleNavigation(child.path)}
                    selected={location.pathname === child.path}
                  >
                    <ListItemIcon>{child.icon}</ListItemIcon>
                    <ListItemText primary={child.text} />
                  </ListItemButton>
                ))}
              </List>
            )}
          </div>
        ))}
      </List>
    </div>
  );

  return (
    <Box sx={{ display: 'flex' }}>
      <CssBaseline />
      
      {/* AppBar */}
      <AppBar
        position="fixed"
        sx={{
          width: { sm: `calc(100% - ${drawerWidth}px)` },
          ml: { sm: `${drawerWidth}px` },
        }}
      >
        <Toolbar>
          <IconButton
            color="inherit"
            aria-label="open drawer"
            edge="start"
            onClick={handleDrawerToggle}
            sx={{ mr: 2, display: { sm: 'none' } }}
          >
            <MenuIcon />
          </IconButton>
          
          <Typography variant="h6" noWrap component="div" sx={{ flexGrow: 1 }}>
            Sistema ERP
          </Typography>

          {/* Rol del usuario */}
          <Chip
            label={user?.role?.name || 'Usuario'}
            color="secondary"
            size="small"
            sx={{ mr: 2 }}
          />

          {/* Notificaciones */}
          <Tooltip title="Notificaciones">
            <IconButton color="inherit" sx={{ mr: 1 }}>
              <Badge badgeContent={notifications} color="error">
                <Notifications />
              </Badge>
            </IconButton>
          </Tooltip>

          {/* Búsqueda */}
          <Tooltip title="Búsqueda global">
            <IconButton color="inherit" sx={{ mr: 1 }}>
              <Search />
            </IconButton>
          </Tooltip>

          {/* Menú de usuario */}
          <div>
            <IconButton
              size="large"
              aria-label="account of current user"
              aria-controls="menu-appbar"
              aria-haspopup="true"
              onClick={handleMenu}
              color="inherit"
            >
              <Avatar sx={{ width: 32, height: 32 }}>
                {user?.name?.charAt(0) || <AccountCircle />}
              </Avatar>
            </IconButton>
            <Menu
              id="menu-appbar"
              anchorEl={anchorEl}
              anchorOrigin={{
                vertical: 'top',
                horizontal: 'right',
              }}
              keepMounted
              transformOrigin={{
                vertical: 'top',
                horizontal: 'right',
              }}
              open={Boolean(anchorEl)}
              onClose={handleMenuClose}
            >
              <MenuItem disabled>
                <Typography variant="body2">
                  {user?.name}
                </Typography>
              </MenuItem>
              <MenuItem disabled>
                <Typography variant="caption" color="text.secondary">
                  {user?.email}
                </Typography>
              </MenuItem>
              <Divider />
              <MenuItem onClick={handleMenuClose}>
                <ListItemIcon>
                  <Settings fontSize="small" />
                </ListItemIcon>
                Perfil
              </MenuItem>
              <MenuItem onClick={handleLogout}>
                <ListItemIcon>
                  <Logout fontSize="small" />
                </ListItemIcon>
                Cerrar Sesión
              </MenuItem>
            </Menu>
          </div>
        </Toolbar>
      </AppBar>

      {/* Drawer */}
      <Box
        component="nav"
        sx={{ width: { sm: drawerWidth }, flexShrink: { sm: 0 } }}
        aria-label="mailbox folders"
      >
        {/* Drawer móvil */}
        <Drawer
          variant="temporary"
          open={mobileOpen}
          onClose={handleDrawerToggle}
          ModalProps={{
            keepMounted: true,
          }}
          sx={{
            display: { xs: 'block', sm: 'none' },
            '& .MuiDrawer-paper': { boxSizing: 'border-box', width: drawerWidth },
          }}
        >
          {drawerContent}
        </Drawer>
        
        {/* Drawer desktop */}
        <Drawer
          variant="permanent"
          sx={{
            display: { xs: 'none', sm: 'block' },
            '& .MuiDrawer-paper': { boxSizing: 'border-box', width: drawerWidth },
          }}
          open
        >
          {drawerContent}
        </Drawer>
      </Box>

      {/* Contenido principal */}
      <Box
        component="main"
        sx={{
          flexGrow: 1,
          p: 3,
          width: { sm: `calc(100% - ${drawerWidth}px)` },
        }}
      >
        <Toolbar />
        
        {/* Breadcrumbs */}
        {generateBreadcrumbs()}

        {/* Contenido de la página */}
        <Outlet />
      </Box>

      {/* Snackbar para notificaciones */}
      <Snackbar
        open={snackbarOpen}
        autoHideDuration={4000}
        onClose={() => setSnackbarOpen(false)}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'right' }}
      >
        <Alert severity="success" onClose={() => setSnackbarOpen(false)}>
          {snackbarMessage}
        </Alert>
      </Snackbar>
    </Box>
  );
};

export default MainLayout;
