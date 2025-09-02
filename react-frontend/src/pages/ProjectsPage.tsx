// ============================================================================
// SIVA ERP - PÁGINA DE GESTIÓN DE PROYECTOS
// ============================================================================

import React, { useState, useEffect } from 'react';
import {
  Box,
  Paper,
  Typography,
  Button,
  TextField,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Chip,
  Avatar,
  Menu,
  MenuItem,
  FormControl,
  InputLabel,
  Select,
  Card,
  CardContent,
  Alert,
  Snackbar,
  InputAdornment,
  Tabs,
  Tab,
  LinearProgress,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  ListItemSecondaryAction,
  Divider,
  Stepper,
  Step,
  StepLabel,
  StepContent,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
} from '@mui/material';
import {
  Add as AddIcon,
  Search as SearchIcon,
  FilterList as FilterIcon,
  Work as ProjectIcon,
  Person as PersonIcon,
  Schedule as ScheduleIcon,
  AttachMoney as MoneyIcon,
  Assignment as TaskIcon,
  Timeline as TimelineIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Download as DownloadIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  PlayArrow as StartIcon,
  Pause as PauseIcon,
  Stop as StopIcon,
  Assessment as ReportIcon,
  Group as TeamIcon,
  Event as EventIcon,
  TrendingUp as ProgressIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { Grid } from '../components/common/GridWrapper';
import { useAuth, usePermissions } from '../stores/authStore';
import { Project, Employee, ProjectTask } from '../types';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

const TabPanel: React.FC<TabPanelProps> = ({ children, value, index }) => (
  <div hidden={value !== index} style={{ padding: '20px 0' }}>
    {value === index && children}
  </div>
);

const ProjectsPage: React.FC = () => {
  const { user } = useAuth();
  const { canCreate, canUpdate, canDelete, canRead } = usePermissions();

  // Estados principales
  const [projects, setProjects] = useState<Project[]>([]);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [tasks, setTasks] = useState<ProjectTask[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [filterPriority, setFilterPriority] = useState('');
  const [selectedProject, setSelectedProject] = useState<Project | null>(null);
  const [tabValue, setTabValue] = useState(0);
  
  // Estados de diálogos
  const [openCreateDialog, setOpenCreateDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [openViewDialog, setOpenViewDialog] = useState(false);
  const [openTaskDialog, setOpenTaskDialog] = useState(false);
  const [openDeleteDialog, setOpenDeleteDialog] = useState(false);
  
  // Estados de notificaciones
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });
  
  // Estados del formulario
  const [formData, setFormData] = useState({
    name: '',
    description: '',
    clientName: '',
    managerId: '',
    startDate: '',
    endDate: '',
    budget: 0,
    status: 'Planificación',
    priority: 'Media',
    category: '',
    notes: '',
    teamMembers: [] as string[],
  });

  const [taskFormData, setTaskFormData] = useState({
    name: '',
    description: '',
    assignedTo: '',
    dueDate: '',
    priority: 'Media',
    status: 'Pendiente',
    estimatedHours: 0,
    notes: '',
  });

  // Datos mock
  const mockEmployees: Employee[] = [
    {
      id: '1',
      employeeCode: 'EMP001',
      firstName: 'Ana',
      lastName: 'García',
      email: 'ana.garcia@empresa.com',
      phone: '555-1001',
      position: 'Gerente de Proyectos',
      department: 'Desarrollo',
      hireDate: '2022-01-15',
      salary: 85000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    },
    {
      id: '2',
      employeeCode: 'EMP002',
      firstName: 'Carlos',
      lastName: 'López',
      email: 'carlos.lopez@empresa.com',
      phone: '555-1002',
      position: 'Desarrollador Senior',
      department: 'Desarrollo',
      hireDate: '2022-03-01',
      salary: 75000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    },
    {
      id: '3',
      employeeCode: 'EMP003',
      firstName: 'María',
      lastName: 'Rodríguez',
      email: 'maria.rodriguez@empresa.com',
      phone: '555-1003',
      position: 'Diseñadora UX/UI',
      department: 'Desarrollo',
      hireDate: '2022-05-15',
      salary: 65000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    }
  ];

  const mockProjects: Project[] = [
    {
      id: '1',
      code: 'PRJ001',
      name: 'Sistema ERP SIVA',
      description: 'Desarrollo del sistema ERP completo para la empresa',
      clientName: 'SIVA Corporation',
      managerId: '1',
      startDate: '2024-01-01',
      endDate: '2024-06-30',
      budget: 500000,
      actualCost: 280000,
      status: 'En Progreso',
      priority: 'Alta',
      category: 'Desarrollo de Software',
      progress: 65,
      notes: 'Proyecto en tiempo y presupuesto',
      teamMembers: ['1', '2', '3'],
      isActive: true,
      createdAt: '2024-01-01',
      updatedAt: '2024-01-15'
    },
    {
      id: '2',
      code: 'PRJ002',
      name: 'Implementación CRM',
      description: 'Implementación de sistema CRM para gestión de clientes',
      clientName: 'Tech Solutions Ltd.',
      managerId: '1',
      startDate: '2024-02-01',
      endDate: '2024-04-30',
      budget: 200000,
      actualCost: 150000,
      status: 'En Progreso',
      priority: 'Media',
      category: 'Implementación',
      progress: 80,
      notes: 'Proyecto adelantado al cronograma',
      teamMembers: ['1', '2'],
      isActive: true,
      createdAt: '2024-02-01',
      updatedAt: '2024-01-15'
    },
    {
      id: '3',
      code: 'PRJ003',
      name: 'Portal de Empleados',
      description: 'Desarrollo de portal web para empleados',
      clientName: 'Internal Project',
      managerId: '2',
      startDate: '2024-03-01',
      endDate: '2024-05-15',
      budget: 100000,
      actualCost: 45000,
      status: 'Planificación',
      priority: 'Baja',
      category: 'Desarrollo Web',
      progress: 25,
      notes: 'En fase de diseño',
      teamMembers: ['2', '3'],
      isActive: true,
      createdAt: '2024-03-01',
      updatedAt: '2024-01-15'
    }
  ];

  const mockTasks: ProjectTask[] = [
    {
      id: '1',
      projectId: '1',
      name: 'Diseño de Base de Datos',
      description: 'Diseñar la estructura de la base de datos del ERP',
      assignedTo: '2',
      dueDate: '2024-01-30',
      priority: 'Alta',
      status: 'Completada',
      estimatedHours: 40,
      actualHours: 38,
      progress: 100,
      notes: 'Completada antes de tiempo',
      createdAt: '2024-01-01'
    },
    {
      id: '2',
      projectId: '1',
      name: 'Desarrollo API REST',
      description: 'Implementar las APIs del sistema ERP',
      assignedTo: '2',
      dueDate: '2024-02-28',
      priority: 'Alta',
      status: 'En Progreso',
      estimatedHours: 80,
      actualHours: 50,
      progress: 60,
      notes: 'Avance según cronograma',
      createdAt: '2024-01-15'
    },
    {
      id: '3',
      projectId: '1',
      name: 'Diseño UI/UX',
      description: 'Diseñar interfaces de usuario del sistema',
      assignedTo: '3',
      dueDate: '2024-02-15',
      priority: 'Media',
      status: 'En Progreso',
      estimatedHours: 60,
      actualHours: 35,
      progress: 75,
      notes: 'Prototipos aprobados',
      createdAt: '2024-01-10'
    }
  ];

  // Opciones para formularios
  const projectStatuses = ['Planificación', 'En Progreso', 'En Pausa', 'Completado', 'Cancelado'];
  const priorities = ['Baja', 'Media', 'Alta', 'Crítica'];
  const categories = ['Desarrollo de Software', 'Implementación', 'Desarrollo Web', 'Consultoría', 'Mantenimiento'];
  const taskStatuses = ['Pendiente', 'En Progreso', 'En Revisión', 'Completada', 'Cancelada'];

  // Efecto para cargar datos
  useEffect(() => {
    const loadData = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setProjects(mockProjects);
        setEmployees(mockEmployees);
        setTasks(mockTasks);
      } catch (error) {
        console.error('Error loading data:', error);
        setSnackbar({ open: true, message: 'Error al cargar proyectos', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('projects')) {
      loadData();
    }
  }, [canRead]);

  // Filtrar proyectos
  const filteredProjects = projects.filter(project => {
    const matchesSearch = 
      project.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      project.clientName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      project.code.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesStatus = !filterStatus || project.status === filterStatus;
    const matchesPriority = !filterPriority || project.priority === filterPriority;

    return matchesSearch && matchesStatus && matchesPriority;
  });

  // Columnas del DataGrid
  const columns: GridColDef[] = [
    {
      field: 'project',
      headerName: 'Proyecto',
      width: 250,
      renderCell: (params) => (
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Avatar sx={{ bgcolor: 'primary.main' }}>
            <ProjectIcon />
          </Avatar>
          <Box>
            <Typography variant="body2" fontWeight="bold">
              {params.row.name}
            </Typography>
            <Typography variant="caption" color="text.secondary">
              {params.row.code} - {params.row.clientName}
            </Typography>
          </Box>
        </Box>
      ),
    },
    {
      field: 'manager',
      headerName: 'Gerente',
      width: 150,
      renderCell: (params) => {
        const manager = employees.find(emp => emp.id === params.row.managerId);
        return manager ? (
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Avatar sx={{ width: 24, height: 24 }}>
              {manager.firstName[0]}{manager.lastName[0]}
            </Avatar>
            <Typography variant="body2">
              {manager.firstName} {manager.lastName}
            </Typography>
          </Box>
        ) : (
          <Typography variant="body2" color="text.secondary">Sin asignar</Typography>
        );
      },
    },
    {
      field: 'status',
      headerName: 'Estado',
      width: 130,
      renderCell: (params) => {
        const getStatusColor = (status: string) => {
          switch (status) {
            case 'Planificación': return 'info';
            case 'En Progreso': return 'warning';
            case 'En Pausa': return 'default';
            case 'Completado': return 'success';
            case 'Cancelado': return 'error';
            default: return 'default';
          }
        };

        return (
          <Chip
            label={params.value}
            color={getStatusColor(params.value) as any}
            size="small"
          />
        );
      },
    },
    {
      field: 'priority',
      headerName: 'Prioridad',
      width: 100,
      renderCell: (params) => {
        const getPriorityColor = (priority: string) => {
          switch (priority) {
            case 'Baja': return '#4caf50';
            case 'Media': return '#ff9800';
            case 'Alta': return '#f44336';
            case 'Crítica': return '#9c27b0';
            default: return '#757575';
          }
        };

        return (
          <Chip
            label={params.value}
            size="small"
            sx={{ 
              backgroundColor: getPriorityColor(params.value),
              color: 'white',
              fontWeight: 'bold'
            }}
          />
        );
      },
    },
    {
      field: 'progress',
      headerName: 'Progreso',
      width: 150,
      renderCell: (params) => (
        <Box sx={{ width: '100%' }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <LinearProgress 
              variant="determinate" 
              value={params.value} 
              sx={{ flexGrow: 1, height: 8, borderRadius: 1 }}
            />
            <Typography variant="caption" sx={{ minWidth: 35 }}>
              {params.value}%
            </Typography>
          </Box>
        </Box>
      ),
    },
    {
      field: 'budget',
      headerName: 'Presupuesto',
      width: 120,
      renderCell: (params) => (
        <Typography variant="body2" color="success.main">
          ${params.value?.toLocaleString()}
        </Typography>
      ),
    },
    {
      field: 'endDate',
      headerName: 'Fecha Fin',
      width: 120,
      renderCell: (params) => new Date(params.value).toLocaleDateString(),
    },
    {
      field: 'actions',
      headerName: 'Acciones',
      width: 150,
      renderCell: (params) => (
        <Box>
          <IconButton size="small" onClick={() => handleViewProject(params.row)} color="info">
            <ReportIcon />
          </IconButton>
          <IconButton size="small" onClick={() => handleAddTask(params.row)} color="secondary">
            <TaskIcon />
          </IconButton>
          {canUpdate('projects') && (
            <IconButton size="small" onClick={() => handleEditProject(params.row)} color="primary">
              <EditIcon />
            </IconButton>
          )}
          {canDelete('projects') && (
            <IconButton size="small" onClick={() => handleDeleteProject(params.row)} color="error">
              <DeleteIcon />
            </IconButton>
          )}
        </Box>
      ),
      sortable: false,
      filterable: false,
    },
  ];

  // Manejadores de eventos
  const handleCreateProject = () => {
    setFormData({
      name: '',
      description: '',
      clientName: '',
      managerId: '',
      startDate: '',
      endDate: '',
      budget: 0,
      status: 'Planificación',
      priority: 'Media',
      category: '',
      notes: '',
      teamMembers: [],
    });
    setOpenCreateDialog(true);
  };

  const handleEditProject = (project: Project) => {
    setSelectedProject(project);
    setFormData({
      name: project.name,
      description: project.description,
      clientName: project.clientName,
      managerId: project.managerId,
      startDate: project.startDate,
      endDate: project.endDate,
      budget: project.budget,
      status: project.status,
      priority: project.priority,
      category: project.category,
      notes: project.notes || '',
      teamMembers: project.teamMembers,
    });
    setOpenEditDialog(true);
  };

  const handleViewProject = (project: Project) => {
    setSelectedProject(project);
    setOpenViewDialog(true);
    setTabValue(0);
  };

  const handleAddTask = (project: Project) => {
    setSelectedProject(project);
    setTaskFormData({
      name: '',
      description: '',
      assignedTo: '',
      dueDate: '',
      priority: 'Media',
      status: 'Pendiente',
      estimatedHours: 0,
      notes: '',
    });
    setOpenTaskDialog(true);
  };

  const handleDeleteProject = (project: Project) => {
    setSelectedProject(project);
    setOpenDeleteDialog(true);
  };

  const handleSaveProject = async (isEdit: boolean = false) => {
    try {
      setLoading(true);
      
      if (!formData.name || !formData.clientName || !formData.managerId) {
        setSnackbar({ open: true, message: 'Por favor complete los campos requeridos', severity: 'error' });
        return;
      }

      await new Promise(resolve => setTimeout(resolve, 1000));

      if (isEdit && selectedProject) {
        const updatedProject: Project = {
          ...selectedProject,
          ...formData,
          updatedAt: new Date().toISOString().split('T')[0]
        };
        
        setProjects(projects.map(p => p.id === selectedProject.id ? updatedProject : p));
        setSnackbar({ open: true, message: 'Proyecto actualizado exitosamente', severity: 'success' });
        setOpenEditDialog(false);
      } else {
        const newProject: Project = {
          id: Date.now().toString(),
          code: `PRJ${String(projects.length + 1).padStart(3, '0')}`,
          ...formData,
          actualCost: 0,
          progress: 0,
          isActive: true,
          createdAt: new Date().toISOString().split('T')[0],
          updatedAt: new Date().toISOString().split('T')[0]
        };
        
        setProjects([...projects, newProject]);
        setSnackbar({ open: true, message: 'Proyecto creado exitosamente', severity: 'success' });
        setOpenCreateDialog(false);
      }
    } catch (error) {
      console.error('Error saving project:', error);
      setSnackbar({ open: true, message: 'Error al guardar proyecto', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleSaveTask = async () => {
    if (!selectedProject) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));

      const newTask: ProjectTask = {
        id: Date.now().toString(),
        projectId: selectedProject.id,
        ...taskFormData,
        actualHours: 0,
        progress: 0,
        createdAt: new Date().toISOString().split('T')[0]
      };

      setTasks([...tasks, newTask]);
      setSnackbar({ open: true, message: 'Tarea creada exitosamente', severity: 'success' });
      setOpenTaskDialog(false);
      setSelectedProject(null);
    } catch (error) {
      console.error('Error saving task:', error);
      setSnackbar({ open: true, message: 'Error al crear tarea', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleConfirmDelete = async () => {
    if (!selectedProject) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      setProjects(projects.filter(p => p.id !== selectedProject.id));
      setSnackbar({ open: true, message: 'Proyecto eliminado exitosamente', severity: 'success' });
      setOpenDeleteDialog(false);
      setSelectedProject(null);
    } catch (error) {
      console.error('Error deleting project:', error);
      setSnackbar({ open: true, message: 'Error al eliminar proyecto', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleExport = () => {
    const csvContent = [
      ['Código', 'Nombre', 'Cliente', 'Estado', 'Prioridad', 'Progreso', 'Presupuesto', 'Fecha Inicio', 'Fecha Fin'],
      ...filteredProjects.map(project => [
        project.code,
        project.name,
        project.clientName,
        project.status,
        project.priority,
        `${project.progress}%`,
        project.budget.toString(),
        project.startDate,
        project.endDate
      ])
    ].map(row => row.join(',')).join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'proyectos.csv';
    a.click();
    window.URL.revokeObjectURL(url);

    setSnackbar({ open: true, message: 'Datos exportados exitosamente', severity: 'success' });
  };

  // Cálculos para estadísticas
  const totalProjects = projects.length;
  const activeProjects = projects.filter(p => p.status === 'En Progreso').length;
  const completedProjects = projects.filter(p => p.status === 'Completado').length;
  const totalBudget = projects.reduce((sum, p) => sum + p.budget, 0);

  if (!canRead('projects')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver la información de proyectos.
        </Alert>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Gestión de Proyectos
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={handleExport}>
            Exportar
          </Button>
          {canCreate('projects') && (
            <Button variant="contained" startIcon={<AddIcon />} onClick={handleCreateProject}>
              Nuevo Proyecto
            </Button>
          )}
        </Box>
      </Box>

      {/* Estadísticas */}
      <Grid container spacing={3} sx={{ mb: 3 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Total Proyectos
              </Typography>
              <Typography variant="h4" component="div">
                {totalProjects}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Proyectos Activos
              </Typography>
              <Typography variant="h4" component="div" color="warning.main">
                {activeProjects}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Proyectos Completados
              </Typography>
              <Typography variant="h4" component="div" color="success.main">
                {completedProjects}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Presupuesto Total
              </Typography>
              <Typography variant="h4" component="div" color="primary.main">
                ${totalBudget.toLocaleString()}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Filtros */}
      <Paper sx={{ p: 2, mb: 3 }}>
        <Grid container spacing={2} alignItems="center">
          <Grid item xs={12} sm={4}>
            <TextField
              fullWidth
              label="Buscar proyectos"
              variant="outlined"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <SearchIcon />
                  </InputAdornment>
                ),
              }}
            />
          </Grid>
          <Grid item xs={12} sm={3}>
            <FormControl fullWidth>
              <InputLabel>Estado</InputLabel>
              <Select
                value={filterStatus}
                onChange={(e) => setFilterStatus(e.target.value)}
                label="Estado"
              >
                <MenuItem value="">Todos</MenuItem>
                {projectStatuses.map(status => (
                  <MenuItem key={status} value={status}>{status}</MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={3}>
            <FormControl fullWidth>
              <InputLabel>Prioridad</InputLabel>
              <Select
                value={filterPriority}
                onChange={(e) => setFilterPriority(e.target.value)}
                label="Prioridad"
              >
                <MenuItem value="">Todas</MenuItem>
                {priorities.map(priority => (
                  <MenuItem key={priority} value={priority}>{priority}</MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={2}>
            <Chip
              icon={<FilterIcon />}
              label={`${filteredProjects.length} proyectos`}
              color="primary"
              variant="outlined"
            />
          </Grid>
        </Grid>
      </Paper>

      {/* Tabla de proyectos */}
      <Paper sx={{ height: 600, width: '100%' }}>
        <DataGrid
          rows={filteredProjects}
          columns={columns}
          loading={loading}
          initialState={{
            pagination: { paginationModel: { pageSize: 25 } },
          }}
          pageSizeOptions={[10, 25, 50]}
          disableRowSelectionOnClick
          sx={{
            '& .MuiDataGrid-cell': {
              borderBottom: '1px solid #f0f0f0',
            },
            '& .MuiDataGrid-columnHeaders': {
              backgroundColor: '#f5f5f5',
              fontWeight: 'bold',
            },
          }}
        />
      </Paper>

      {/* Diálogo de creación */}
      <Dialog open={openCreateDialog} onClose={() => setOpenCreateDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Nuevo Proyecto</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} sx={{ mt: 1 }}>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                required
                label="Nombre del Proyecto"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                required
                label="Cliente"
                value={formData.clientName}
                onChange={(e) => setFormData({ ...formData, clientName: e.target.value })}
              />
            </Grid>
            <Grid item xs={12}>
              <TextField
                fullWidth
                multiline
                rows={3}
                label="Descripción"
                value={formData.description}
                onChange={(e) => setFormData({ ...formData, description: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth required>
                <InputLabel>Gerente del Proyecto</InputLabel>
                <Select
                  value={formData.managerId}
                  onChange={(e) => setFormData({ ...formData, managerId: e.target.value })}
                  label="Gerente del Proyecto"
                >
                  {employees.map(employee => (
                    <MenuItem key={employee.id} value={employee.id}>
                      {employee.firstName} {employee.lastName} - {employee.position}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Categoría</InputLabel>
                <Select
                  value={formData.category}
                  onChange={(e) => setFormData({ ...formData, category: e.target.value })}
                  label="Categoría"
                >
                  {categories.map(category => (
                    <MenuItem key={category} value={category}>{category}</MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                type="date"
                label="Fecha de Inicio"
                value={formData.startDate}
                onChange={(e) => setFormData({ ...formData, startDate: e.target.value })}
                InputLabelProps={{ shrink: true }}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                type="date"
                label="Fecha de Fin"
                value={formData.endDate}
                onChange={(e) => setFormData({ ...formData, endDate: e.target.value })}
                InputLabelProps={{ shrink: true }}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                type="number"
                label="Presupuesto"
                value={formData.budget}
                onChange={(e) => setFormData({ ...formData, budget: parseFloat(e.target.value) })}
                InputProps={{
                  startAdornment: <InputAdornment position="start">$</InputAdornment>,
                }}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Prioridad</InputLabel>
                <Select
                  value={formData.priority}
                  onChange={(e) => setFormData({ ...formData, priority: e.target.value })}
                  label="Prioridad"
                >
                  {priorities.map(priority => (
                    <MenuItem key={priority} value={priority}>{priority}</MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12}>
              <TextField
                fullWidth
                multiline
                rows={3}
                label="Notas"
                value={formData.notes}
                onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
              />
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenCreateDialog(false)}>Cancelar</Button>
          <Button onClick={() => handleSaveProject(false)} variant="contained" disabled={loading}>
            {loading ? 'Guardando...' : 'Crear Proyecto'}
          </Button>
        </DialogActions>
      </Dialog>

      {/* Diálogo de tareas */}
      <Dialog open={openTaskDialog} onClose={() => setOpenTaskDialog(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Nueva Tarea</DialogTitle>
        <DialogContent>
          {selectedProject && (
            <Box>
              <Alert severity="info" sx={{ mb: 2 }}>
                Creando tarea para: {selectedProject.name}
              </Alert>
              <Grid container spacing={2} sx={{ mt: 1 }}>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    required
                    label="Nombre de la Tarea"
                    value={taskFormData.name}
                    onChange={(e) => setTaskFormData({ ...taskFormData, name: e.target.value })}
                  />
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    label="Descripción"
                    value={taskFormData.description}
                    onChange={(e) => setTaskFormData({ ...taskFormData, description: e.target.value })}
                  />
                </Grid>
                <Grid item xs={12} sm={6}>
                  <FormControl fullWidth>
                    <InputLabel>Asignado a</InputLabel>
                    <Select
                      value={taskFormData.assignedTo}
                      onChange={(e) => setTaskFormData({ ...taskFormData, assignedTo: e.target.value })}
                      label="Asignado a"
                    >
                      {employees.map(employee => (
                        <MenuItem key={employee.id} value={employee.id}>
                          {employee.firstName} {employee.lastName}
                        </MenuItem>
                      ))}
                    </Select>
                  </FormControl>
                </Grid>
                <Grid item xs={12} sm={6}>
                  <TextField
                    fullWidth
                    type="date"
                    label="Fecha de Vencimiento"
                    value={taskFormData.dueDate}
                    onChange={(e) => setTaskFormData({ ...taskFormData, dueDate: e.target.value })}
                    InputLabelProps={{ shrink: true }}
                  />
                </Grid>
                <Grid item xs={12} sm={6}>
                  <FormControl fullWidth>
                    <InputLabel>Prioridad</InputLabel>
                    <Select
                      value={taskFormData.priority}
                      onChange={(e) => setTaskFormData({ ...taskFormData, priority: e.target.value })}
                      label="Prioridad"
                    >
                      {priorities.map(priority => (
                        <MenuItem key={priority} value={priority}>{priority}</MenuItem>
                      ))}
                    </Select>
                  </FormControl>
                </Grid>
                <Grid item xs={12} sm={6}>
                  <TextField
                    fullWidth
                    type="number"
                    label="Horas Estimadas"
                    value={taskFormData.estimatedHours}
                    onChange={(e) => setTaskFormData({ ...taskFormData, estimatedHours: parseInt(e.target.value) })}
                  />
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    multiline
                    rows={2}
                    label="Notas"
                    value={taskFormData.notes}
                    onChange={(e) => setTaskFormData({ ...taskFormData, notes: e.target.value })}
                  />
                </Grid>
              </Grid>
            </Box>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenTaskDialog(false)}>Cancelar</Button>
          <Button onClick={handleSaveTask} variant="contained" disabled={loading}>
            {loading ? 'Creando...' : 'Crear Tarea'}
          </Button>
        </DialogActions>
      </Dialog>

      {/* Notificaciones */}
      <Snackbar
        open={snackbar.open}
        autoHideDuration={6000}
        onClose={() => setSnackbar({ ...snackbar, open: false })}
      >
        <Alert 
          onClose={() => setSnackbar({ ...snackbar, open: false })} 
          severity={snackbar.severity}
          sx={{ width: '100%' }}
        >
          {snackbar.message}
        </Alert>
      </Snackbar>
    </Box>
  );
};

export default ProjectsPage;
