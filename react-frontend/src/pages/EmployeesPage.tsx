// ============================================================================
// SIVA ERP - PÁGINA DE GESTIÓN DE EMPLEADOS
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
  Stack,
  Chip,
  Avatar,
  Menu,
  MenuItem,
  FormControl,
  InputLabel,
  Select,
  Card,
  CardContent,
  Fab,
  Alert,
  Snackbar,
  InputAdornment,
  List,
  ListItem,
  ListItemAvatar,
  ListItemText,
  ListItemSecondaryAction,
  Tab,
  Tabs,
  Badge,
} from '@mui/material';
import {
  Add as AddIcon,
  Search as SearchIcon,
  FilterList as FilterIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  MoreVert as MoreVertIcon,
  Person as PersonIcon,
  Download as DownloadIcon,
  Upload as UploadIcon,
  Visibility as ViewIcon,
  Assignment as AssignmentIcon,
  Security as SecurityIcon,
  History as HistoryIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { useAuth, usePermissions } from '../stores/authStore';
import { Employee } from '../types';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;
  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`employee-tabpanel-${index}`}
      aria-labelledby={`employee-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ p: 3 }}>{children}</Box>}
    </div>
  );
}

const EmployeesPage: React.FC = () => {
  const { user } = useAuth();
  const { canCreate, canUpdate, canDelete, canRead } = usePermissions();

  // Estados principales
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterDepartment, setFilterDepartment] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [selectedEmployee, setSelectedEmployee] = useState<Employee | null>(null);
  
  // Estados de diálogos
  const [openCreateDialog, setOpenCreateDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [openViewDialog, setOpenViewDialog] = useState(false);
  const [openDeleteDialog, setOpenDeleteDialog] = useState(false);
  
  // Estados de menús
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedRowId, setSelectedRowId] = useState<string | null>(null);
  
  // Estados de notificaciones
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });
  
  // Estados del formulario
  const [formData, setFormData] = useState<Partial<Employee>>({
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    position: '',
    department: '',
    salary: 0,
    isActive: true,
  });

  // Estados para vista detallada
  const [tabValue, setTabValue] = useState(0);

  // Datos mock - en producción vendrían de la API
  const mockEmployees: Employee[] = [
    {
      id: '1',
      employeeCode: 'EMP001',
      firstName: 'Juan',
      lastName: 'Pérez',
      email: 'juan.perez@empresa.com',
      phone: '555-1234',
      position: 'Desarrollador Senior',
      department: 'Tecnología',
      hireDate: '2023-01-15',
      salary: 75000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    },
    {
      id: '2',
      employeeCode: 'EMP002',
      firstName: 'María',
      lastName: 'González',
      email: 'maria.gonzalez@empresa.com',
      phone: '555-5678',
      position: 'Analista de RH',
      department: 'Recursos Humanos',
      hireDate: '2023-03-01',
      salary: 55000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    },
    {
      id: '3',
      employeeCode: 'EMP003',
      firstName: 'Carlos',
      lastName: 'Rodríguez',
      email: 'carlos.rodriguez@empresa.com',
      phone: '555-9012',
      position: 'Supervisor de Operaciones',
      department: 'Operaciones',
      hireDate: '2022-11-15',
      salary: 68000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    }
  ];

  const departments = ['Tecnología', 'Recursos Humanos', 'Operaciones', 'Finanzas', 'Ventas', 'Marketing'];

  // Efecto para cargar empleados
  useEffect(() => {
    const loadEmployees = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setEmployees(mockEmployees);
      } catch (error) {
        console.error('Error loading employees:', error);
        setSnackbar({ open: true, message: 'Error al cargar empleados', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('employees')) {
      loadEmployees();
    }
  }, [canRead]);

  // Filtrar empleados
  const filteredEmployees = employees.filter(employee => {
    const matchesSearch = 
      employee.firstName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      employee.lastName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      employee.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
      employee.employeeCode.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesDepartment = !filterDepartment || employee.department === filterDepartment;
    const matchesStatus = !filterStatus || 
      (filterStatus === 'active' && employee.isActive) ||
      (filterStatus === 'inactive' && !employee.isActive);

    return matchesSearch && matchesDepartment && matchesStatus;
  });

  // Columnas del DataGrid
  const columns: GridColDef[] = [
    {
      field: 'photoUrl',
      headerName: '',
      width: 70,
      renderCell: (params) => (
        <Avatar sx={{ width: 40, height: 40 }}>
          {params.row.firstName[0]}{params.row.lastName[0]}
        </Avatar>
      ),
      sortable: false,
      filterable: false,
    },
    { field: 'employeeCode', headerName: 'Código', width: 100 },
    { field: 'firstName', headerName: 'Nombre', width: 150 },
    { field: 'lastName', headerName: 'Apellido', width: 150 },
    { field: 'email', headerName: 'Email', width: 200 },
    { field: 'position', headerName: 'Puesto', width: 180 },
    { field: 'department', headerName: 'Departamento', width: 150 },
    {
      field: 'isActive',
      headerName: 'Estado',
      width: 100,
      renderCell: (params) => (
        <Chip
          label={params.value ? 'Activo' : 'Inactivo'}
          color={params.value ? 'success' : 'error'}
          size="small"
        />
      ),
    },
    {
      field: 'actions',
      headerName: 'Acciones',
      width: 120,
      renderCell: (params) => (
        <IconButton
          onClick={(event) => handleMenuClick(event, params.row.id)}
          size="small"
        >
          <MoreVertIcon />
        </IconButton>
      ),
      sortable: false,
      filterable: false,
    },
  ];

  // Manejadores de eventos
  const handleMenuClick = (event: React.MouseEvent<HTMLElement>, rowId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedRowId(rowId);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedRowId(null);
  };

  const handleView = () => {
    const employee = employees.find(emp => emp.id === selectedRowId);
    if (employee) {
      setSelectedEmployee(employee);
      setOpenViewDialog(true);
    }
    handleMenuClose();
  };

  const handleEdit = () => {
    const employee = employees.find(emp => emp.id === selectedRowId);
    if (employee) {
      setSelectedEmployee(employee);
      setFormData(employee);
      setOpenEditDialog(true);
    }
    handleMenuClose();
  };

  const handleDelete = () => {
    const employee = employees.find(emp => emp.id === selectedRowId);
    if (employee) {
      setSelectedEmployee(employee);
      setOpenDeleteDialog(true);
    }
    handleMenuClose();
  };

  const handleCreateEmployee = () => {
    setFormData({
      firstName: '',
      lastName: '',
      email: '',
      phone: '',
      position: '',
      department: '',
      salary: 0,
      isActive: true,
    });
    setOpenCreateDialog(true);
  };

  const handleSaveEmployee = async () => {
    try {
      setLoading(true);
      
      if (!formData.firstName || !formData.lastName || !formData.email) {
        setSnackbar({ open: true, message: 'Por favor complete los campos obligatorios', severity: 'error' });
        return;
      }

      await new Promise(resolve => setTimeout(resolve, 1000));

      if (selectedEmployee) {
        const updatedEmployees = employees.map(emp => 
          emp.id === selectedEmployee.id 
            ? { ...emp, ...formData }
            : emp
        );
        setEmployees(updatedEmployees);
        setSnackbar({ open: true, message: 'Empleado actualizado exitosamente', severity: 'success' });
      } else {
        const newEmployee: Employee = {
          id: Date.now().toString(),
          employeeCode: `EMP${String(employees.length + 1).padStart(3, '0')}`,
          ...formData as Employee,
          hireDate: new Date().toISOString().split('T')[0],
          documents: [],
          custodyAssets: [],
          attendanceRecords: []
        };
        setEmployees([...employees, newEmployee]);
        setSnackbar({ open: true, message: 'Empleado creado exitosamente', severity: 'success' });
      }

      setOpenCreateDialog(false);
      setOpenEditDialog(false);
      setSelectedEmployee(null);
    } catch (error) {
      console.error('Error saving employee:', error);
      setSnackbar({ open: true, message: 'Error al guardar empleado', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleDeleteConfirm = async () => {
    if (!selectedEmployee) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));

      const updatedEmployees = employees.filter(emp => emp.id !== selectedEmployee.id);
      setEmployees(updatedEmployees);
      
      setSnackbar({ open: true, message: 'Empleado eliminado exitosamente', severity: 'success' });
      setOpenDeleteDialog(false);
      setSelectedEmployee(null);
    } catch (error) {
      console.error('Error deleting employee:', error);
      setSnackbar({ open: true, message: 'Error al eliminar empleado', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleExport = () => {
    const csvContent = [
      ['Código', 'Nombre', 'Apellido', 'Email', 'Puesto', 'Departamento', 'Estado'],
      ...filteredEmployees.map(emp => [
        emp.employeeCode,
        emp.firstName,
        emp.lastName,
        emp.email,
        emp.position,
        emp.department,
        emp.isActive ? 'Activo' : 'Inactivo'
      ])
    ].map(row => row.join(',')).join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'empleados.csv';
    a.click();
    window.URL.revokeObjectURL(url);

    setSnackbar({ open: true, message: 'Datos exportados exitosamente', severity: 'success' });
  };

  if (!canRead('employees')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver la información de empleados.
        </Alert>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Gestión de Empleados
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={handleExport}>
            Exportar
          </Button>
          {canCreate('employees') && (
            <Button variant="contained" startIcon={<AddIcon />} onClick={handleCreateEmployee}>
              Nuevo Empleado
            </Button>
          )}
        </Box>
      </Box>

      {/* Filtros */}
      <Paper sx={{ p: 2, mb: 3 }}>
        <Stack spacing={2}>
          <Stack direction={{ xs: 'column', sm: 'row' }} spacing={2} alignItems="stretch">
            <TextField
              label="Buscar empleados"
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
              sx={{ flex: 1, minWidth: 250 }}
            />
            <FormControl sx={{ minWidth: 150 }}>
              <InputLabel>Departamento</InputLabel>
              <Select
                value={filterDepartment}
                onChange={(e) => setFilterDepartment(e.target.value)}
                label="Departamento"
              >
                <MenuItem value="">Todos</MenuItem>
                {departments.map(dept => (
                  <MenuItem key={dept} value={dept}>{dept}</MenuItem>
                ))}
              </Select>
            </FormControl>
            <FormControl sx={{ minWidth: 120 }}>
              <InputLabel>Estado</InputLabel>
              <Select
                value={filterStatus}
                onChange={(e) => setFilterStatus(e.target.value)}
                label="Estado"
              >
                <MenuItem value="">Todos</MenuItem>
                <MenuItem value="active">Activos</MenuItem>
                <MenuItem value="inactive">Inactivos</MenuItem>
              </Select>
            </FormControl>
            <Chip
              icon={<FilterIcon />}
              label={`${filteredEmployees.length} empleados`}
              color="primary"
              variant="outlined"
            />
          </Stack>
        </Stack>
      </Paper>

      {/* Tabla de empleados */}
      <Paper sx={{ height: 600, width: '100%' }}>
        <DataGrid
          rows={filteredEmployees}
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

      {/* Menú de acciones */}
      <Menu anchorEl={anchorEl} open={Boolean(anchorEl)} onClose={handleMenuClose}>
        <MenuItem onClick={handleView}>
          <ViewIcon sx={{ mr: 1 }} />
          Ver Detalles
        </MenuItem>
        {canUpdate('employees') && (
          <MenuItem onClick={handleEdit}>
            <EditIcon sx={{ mr: 1 }} />
            Editar
          </MenuItem>
        )}
        {canDelete('employees') && (
          <MenuItem onClick={handleDelete} sx={{ color: 'error.main' }}>
            <DeleteIcon sx={{ mr: 1 }} />
            Eliminar
          </MenuItem>
        )}
      </Menu>

      {/* Diálogos y notificaciones simplificados por espacio */}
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

export default EmployeesPage;
