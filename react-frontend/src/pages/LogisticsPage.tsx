// ============================================================================
// SIVA ERP - PÁGINA DE GESTIÓN LOGÍSTICA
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
  Alert,
  Snackbar,
  InputAdornment,
  Tabs,
  Tab,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  LinearProgress,
  Accordion,
  AccordionSummary,
  AccordionDetails,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  Divider,
} from '@mui/material';
import {
  Add as AddIcon,
  Search as SearchIcon,
  FilterList as FilterIcon,
  LocalShipping as TruckIcon,
  DirectionsCar as CarIcon,
  Build as MaintenanceIcon,
  LocalGasStation as FuelIcon,
  Event as EventIcon,
  Person as DriverIcon,
  Route as RouteIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Download as DownloadIcon,
  CheckCircle as CheckCircleIcon,
  Error as ErrorIcon,
  Warning as WarningIcon,
  Schedule as ScheduleIcon,
  ExpandMore as ExpandMoreIcon,
  Assessment as ReportIcon,
  Speed as SpeedIcon,
  DateRange as CalendarIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { Grid } from '../components/common/GridWrapper';
import { useAuth, usePermissions } from '../stores/authStore';
import { LogisticsAsset, MaintenanceRecord, Employee } from '../types';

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

const LogisticsPage: React.FC = () => {
  const { user } = useAuth();
  const { canCreate, canUpdate, canDelete, canRead } = usePermissions();

  // Estados principales
  const [vehicles, setVehicles] = useState<LogisticsAsset[]>([]);
  const [drivers, setDrivers] = useState<Employee[]>([]);
  const [maintenanceRecords, setMaintenanceRecords] = useState<MaintenanceRecord[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterType, setFilterType] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [selectedVehicle, setSelectedVehicle] = useState<LogisticsAsset | null>(null);
  const [tabValue, setTabValue] = useState(0);
  
  // Estados de diálogos
  const [openCreateDialog, setOpenCreateDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [openViewDialog, setOpenViewDialog] = useState(false);
  const [openMaintenanceDialog, setOpenMaintenanceDialog] = useState(false);
  const [openDeleteDialog, setOpenDeleteDialog] = useState(false);
  
  // Estados de notificaciones
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });
  
  // Estados del formulario
  const [formData, setFormData] = useState({
    type: 'Vehículo',
    brand: '',
    model: '',
    year: new Date().getFullYear(),
    plateNumber: '',
    serialNumber: '',
    capacity: '',
    fuelType: 'Gasolina',
    assignedDriverId: '',
    status: 'Disponible',
    location: '',
    notes: '',
    lastMaintenanceDate: '',
    nextMaintenanceDate: '',
    mileage: 0,
    fuelConsumption: 0,
  });

  const [maintenanceFormData, setMaintenanceFormData] = useState({
    type: 'Preventivo',
    description: '',
    cost: 0,
    performedBy: '',
    scheduledDate: '',
    completedDate: '',
    notes: '',
    nextMaintenanceDate: '',
  });

  // Datos mock
  const mockDrivers: Employee[] = [
    {
      id: '1',
      employeeCode: 'DRV001',
      firstName: 'Carlos',
      lastName: 'Mendoza',
      email: 'carlos.mendoza@empresa.com',
      phone: '555-1001',
      position: 'Conductor',
      department: 'Logística',
      hireDate: '2023-01-15',
      salary: 35000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    },
    {
      id: '2',
      employeeCode: 'DRV002',
      firstName: 'Miguel',
      lastName: 'Torres',
      email: 'miguel.torres@empresa.com',
      phone: '555-1002',
      position: 'Conductor',
      department: 'Logística',
      hireDate: '2023-03-01',
      salary: 33000,
      isActive: true,
      photoUrl: '',
      documents: [],
      custodyAssets: [],
      attendanceRecords: []
    }
  ];

  const mockVehicles: LogisticsAsset[] = [
    {
      id: '1',
      code: 'VEH001',
      type: 'Vehículo',
      brand: 'Ford',
      model: 'Transit',
      year: 2022,
      plateNumber: 'ABC-123-D',
      serialNumber: 'FRD123456789',
      capacity: '3.5 toneladas',
      fuelType: 'Diésel',
      assignedDriverId: '1',
      status: 'En servicio',
      location: 'Ciudad de México',
      notes: 'Vehículo en excelente estado',
      lastMaintenanceDate: '2024-01-15',
      nextMaintenanceDate: '2024-04-15',
      mileage: 45000,
      fuelConsumption: 12.5,
      isActive: true,
      createdAt: '2023-01-10',
      updatedAt: '2024-01-15'
    },
    {
      id: '2',
      code: 'VEH002',
      type: 'Camión',
      brand: 'Freightliner',
      model: 'Cascadia',
      year: 2021,
      plateNumber: 'XYZ-456-E',
      serialNumber: 'FLR987654321',
      capacity: '15 toneladas',
      fuelType: 'Diésel',
      assignedDriverId: '2',
      status: 'Disponible',
      location: 'Guadalajara',
      notes: 'Requiere mantenimiento preventivo',
      lastMaintenanceDate: '2023-12-01',
      nextMaintenanceDate: '2024-03-01',
      mileage: 120000,
      fuelConsumption: 8.2,
      isActive: true,
      createdAt: '2023-02-15',
      updatedAt: '2023-12-01'
    },
    {
      id: '3',
      code: 'EQP001',
      type: 'Equipo',
      brand: 'Caterpillar',
      model: '320D',
      year: 2020,
      plateNumber: '',
      serialNumber: 'CAT456789123',
      capacity: '',
      fuelType: 'Diésel',
      assignedDriverId: '',
      status: 'En mantenimiento',
      location: 'Taller central',
      notes: 'Excavadora en reparación mayor',
      lastMaintenanceDate: '2024-01-20',
      nextMaintenanceDate: '2024-05-20',
      mileage: 3500, // horas de operación
      fuelConsumption: 18.5,
      isActive: true,
      createdAt: '2023-03-01',
      updatedAt: '2024-01-20'
    }
  ];

  const mockMaintenanceRecords: MaintenanceRecord[] = [
    {
      id: '1',
      assetId: '1',
      type: 'Preventivo',
      description: 'Cambio de aceite y filtros',
      cost: 2500,
      performedBy: 'Taller Méndez',
      scheduledDate: '2024-01-15',
      completedDate: '2024-01-15',
      notes: 'Mantenimiento realizado sin problemas',
      nextMaintenanceDate: '2024-04-15',
      createdAt: '2024-01-15'
    },
    {
      id: '2',
      assetId: '2',
      type: 'Correctivo',
      description: 'Reparación de frenos',
      cost: 8500,
      performedBy: 'Servicio Autorizado Freightliner',
      scheduledDate: '2023-12-01',
      completedDate: '2023-12-01',
      notes: 'Cambio de pastillas y discos de freno',
      nextMaintenanceDate: '2024-06-01',
      createdAt: '2023-12-01'
    }
  ];

  // Tipos de vehículos/equipos
  const assetTypes = ['Vehículo', 'Camión', 'Camioneta', 'Equipo', 'Maquinaria'];
  const fuelTypes = ['Gasolina', 'Diésel', 'Eléctrico', 'Híbrido', 'GLP'];
  const statusTypes = ['Disponible', 'En servicio', 'En mantenimiento', 'Fuera de servicio'];
  const maintenanceTypes = ['Preventivo', 'Correctivo', 'Emergencia', 'Inspección'];

  // Efecto para cargar datos
  useEffect(() => {
    const loadData = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setVehicles(mockVehicles);
        setDrivers(mockDrivers);
        setMaintenanceRecords(mockMaintenanceRecords);
      } catch (error) {
        console.error('Error loading data:', error);
        setSnackbar({ open: true, message: 'Error al cargar datos', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('logistics')) {
      loadData();
    }
  }, [canRead]);

  // Filtrar vehículos
  const filteredVehicles = vehicles.filter(vehicle => {
    const matchesSearch = 
      vehicle.brand.toLowerCase().includes(searchTerm.toLowerCase()) ||
      vehicle.model.toLowerCase().includes(searchTerm.toLowerCase()) ||
      vehicle.plateNumber.toLowerCase().includes(searchTerm.toLowerCase()) ||
      vehicle.code.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesType = !filterType || vehicle.type === filterType;
    const matchesStatus = !filterStatus || vehicle.status === filterStatus;

    return matchesSearch && matchesType && matchesStatus;
  });

  // Columnas del DataGrid
  const columns: GridColDef[] = [
    {
      field: 'vehicle',
      headerName: 'Vehículo/Equipo',
      width: 200,
      renderCell: (params) => (
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Avatar sx={{ bgcolor: 'primary.main' }}>
            {params.row.type === 'Vehículo' || params.row.type === 'Camión' || params.row.type === 'Camioneta' ? 
              <TruckIcon /> : <MaintenanceIcon />}
          </Avatar>
          <Box>
            <Typography variant="body2" fontWeight="bold">
              {params.row.brand} {params.row.model}
            </Typography>
            <Typography variant="caption" color="text.secondary">
              {params.row.code} - {params.row.plateNumber || 'Sin placa'}
            </Typography>
          </Box>
        </Box>
      ),
    },
    {
      field: 'type',
      headerName: 'Tipo',
      width: 100,
      renderCell: (params) => (
        <Chip label={params.value} size="small" variant="outlined" />
      ),
    },
    {
      field: 'driver',
      headerName: 'Conductor',
      width: 150,
      renderCell: (params) => {
        const driver = drivers.find(d => d.id === params.row.assignedDriverId);
        return driver ? (
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Avatar sx={{ width: 24, height: 24 }}>
              <DriverIcon fontSize="small" />
            </Avatar>
            <Typography variant="body2">
              {driver.firstName} {driver.lastName}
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
            case 'Disponible': return 'success';
            case 'En servicio': return 'info';
            case 'En mantenimiento': return 'warning';
            case 'Fuera de servicio': return 'error';
            default: return 'default';
          }
        };

        const getStatusIcon = (status: string) => {
          switch (status) {
            case 'Disponible': return <CheckCircleIcon />;
            case 'En servicio': return <SpeedIcon />;
            case 'En mantenimiento': return <MaintenanceIcon />;
            case 'Fuera de servicio': return <ErrorIcon />;
            default: return <ScheduleIcon />;
          }
        };

        return (
          <Chip
            label={params.value}
            color={getStatusColor(params.value) as any}
            size="small"
            icon={getStatusIcon(params.value)}
          />
        );
      },
    },
    {
      field: 'mileage',
      headerName: 'Kilometraje/Horas',
      width: 130,
      renderCell: (params) => (
        <Typography variant="body2">
          {params.value?.toLocaleString()} {params.row.type === 'Equipo' ? 'hrs' : 'km'}
        </Typography>
      ),
    },
    {
      field: 'nextMaintenanceDate',
      headerName: 'Próximo Mantenimiento',
      width: 150,
      renderCell: (params) => {
        const date = new Date(params.value);
        const isOverdue = date < new Date();
        return (
          <Typography 
            variant="body2" 
            color={isOverdue ? 'error.main' : 'text.primary'}
            sx={{ fontWeight: isOverdue ? 'bold' : 'normal' }}
          >
            {date.toLocaleDateString()}
          </Typography>
        );
      },
    },
    {
      field: 'location',
      headerName: 'Ubicación',
      width: 130,
    },
    {
      field: 'actions',
      headerName: 'Acciones',
      width: 150,
      renderCell: (params) => (
        <Box>
          <IconButton size="small" onClick={() => handleViewVehicle(params.row)} color="info">
            <ReportIcon />
          </IconButton>
          <IconButton size="small" onClick={() => handleScheduleMaintenance(params.row)} color="warning">
            <MaintenanceIcon />
          </IconButton>
          {canUpdate('logistics') && (
            <IconButton size="small" onClick={() => handleEditVehicle(params.row)} color="primary">
              <EditIcon />
            </IconButton>
          )}
          {canDelete('logistics') && (
            <IconButton size="small" onClick={() => handleDeleteVehicle(params.row)} color="error">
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
  const handleCreateVehicle = () => {
    setFormData({
      type: 'Vehículo',
      brand: '',
      model: '',
      year: new Date().getFullYear(),
      plateNumber: '',
      serialNumber: '',
      capacity: '',
      fuelType: 'Gasolina',
      assignedDriverId: '',
      status: 'Disponible',
      location: '',
      notes: '',
      lastMaintenanceDate: '',
      nextMaintenanceDate: '',
      mileage: 0,
      fuelConsumption: 0,
    });
    setOpenCreateDialog(true);
  };

  const handleEditVehicle = (vehicle: LogisticsAsset) => {
    setSelectedVehicle(vehicle);
    setFormData({
      type: vehicle.type,
      brand: vehicle.brand,
      model: vehicle.model,
      year: vehicle.year,
      plateNumber: vehicle.plateNumber,
      serialNumber: vehicle.serialNumber,
      capacity: vehicle.capacity,
      fuelType: vehicle.fuelType,
      assignedDriverId: vehicle.assignedDriverId || '',
      status: vehicle.status,
      location: vehicle.location,
      notes: vehicle.notes || '',
      lastMaintenanceDate: vehicle.lastMaintenanceDate || '',
      nextMaintenanceDate: vehicle.nextMaintenanceDate || '',
      mileage: vehicle.mileage,
      fuelConsumption: vehicle.fuelConsumption,
    });
    setOpenEditDialog(true);
  };

  const handleViewVehicle = (vehicle: LogisticsAsset) => {
    setSelectedVehicle(vehicle);
    setOpenViewDialog(true);
    setTabValue(0);
  };

  const handleScheduleMaintenance = (vehicle: LogisticsAsset) => {
    setSelectedVehicle(vehicle);
    setMaintenanceFormData({
      type: 'Preventivo',
      description: '',
      cost: 0,
      performedBy: '',
      scheduledDate: '',
      completedDate: '',
      notes: '',
      nextMaintenanceDate: '',
    });
    setOpenMaintenanceDialog(true);
  };

  const handleDeleteVehicle = (vehicle: LogisticsAsset) => {
    setSelectedVehicle(vehicle);
    setOpenDeleteDialog(true);
  };

  const handleSaveVehicle = async (isEdit: boolean = false) => {
    try {
      setLoading(true);
      
      if (!formData.brand || !formData.model || !formData.type) {
        setSnackbar({ open: true, message: 'Por favor complete los campos requeridos', severity: 'error' });
        return;
      }

      await new Promise(resolve => setTimeout(resolve, 1000));

      if (isEdit && selectedVehicle) {
        const updatedVehicle: LogisticsAsset = {
          ...selectedVehicle,
          ...formData,
          updatedAt: new Date().toISOString().split('T')[0]
        };
        
        setVehicles(vehicles.map(v => v.id === selectedVehicle.id ? updatedVehicle : v));
        setSnackbar({ open: true, message: 'Vehículo actualizado exitosamente', severity: 'success' });
        setOpenEditDialog(false);
      } else {
        const newVehicle: LogisticsAsset = {
          id: Date.now().toString(),
          code: `${formData.type.substring(0, 3).toUpperCase()}${String(vehicles.length + 1).padStart(3, '0')}`,
          ...formData,
          isActive: true,
          createdAt: new Date().toISOString().split('T')[0],
          updatedAt: new Date().toISOString().split('T')[0]
        };
        
        setVehicles([...vehicles, newVehicle]);
        setSnackbar({ open: true, message: 'Vehículo creado exitosamente', severity: 'success' });
        setOpenCreateDialog(false);
      }
    } catch (error) {
      console.error('Error saving vehicle:', error);
      setSnackbar({ open: true, message: 'Error al guardar vehículo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleSaveMaintenance = async () => {
    if (!selectedVehicle) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));

      const newMaintenanceRecord: MaintenanceRecord = {
        id: Date.now().toString(),
        assetId: selectedVehicle.id,
        ...maintenanceFormData,
        createdAt: new Date().toISOString().split('T')[0]
      };

      setMaintenanceRecords([...maintenanceRecords, newMaintenanceRecord]);

      // Actualizar fecha de próximo mantenimiento del vehículo
      if (maintenanceFormData.nextMaintenanceDate) {
        const updatedVehicles = vehicles.map(v => 
          v.id === selectedVehicle.id
            ? { ...v, nextMaintenanceDate: maintenanceFormData.nextMaintenanceDate }
            : v
        );
        setVehicles(updatedVehicles);
      }

      setSnackbar({ open: true, message: 'Mantenimiento programado exitosamente', severity: 'success' });
      setOpenMaintenanceDialog(false);
      setSelectedVehicle(null);
    } catch (error) {
      console.error('Error saving maintenance:', error);
      setSnackbar({ open: true, message: 'Error al programar mantenimiento', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleConfirmDelete = async () => {
    if (!selectedVehicle) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      setVehicles(vehicles.filter(v => v.id !== selectedVehicle.id));
      setSnackbar({ open: true, message: 'Vehículo eliminado exitosamente', severity: 'success' });
      setOpenDeleteDialog(false);
      setSelectedVehicle(null);
    } catch (error) {
      console.error('Error deleting vehicle:', error);
      setSnackbar({ open: true, message: 'Error al eliminar vehículo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleExport = () => {
    const csvContent = [
      ['Código', 'Tipo', 'Marca', 'Modelo', 'Año', 'Placa', 'Estado', 'Conductor', 'Ubicación', 'Kilometraje'],
      ...filteredVehicles.map(vehicle => {
        const driver = drivers.find(d => d.id === vehicle.assignedDriverId);
        return [
          vehicle.code,
          vehicle.type,
          vehicle.brand,
          vehicle.model,
          vehicle.year.toString(),
          vehicle.plateNumber,
          vehicle.status,
          driver ? `${driver.firstName} ${driver.lastName}` : 'Sin asignar',
          vehicle.location,
          vehicle.mileage.toString()
        ];
      })
    ].map(row => row.join(',')).join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'vehiculos_logistica.csv';
    a.click();
    window.URL.revokeObjectURL(url);

    setSnackbar({ open: true, message: 'Datos exportados exitosamente', severity: 'success' });
  };

  // Cálculos para estadísticas
  const totalVehicles = vehicles.length;
  const activeVehicles = vehicles.filter(v => v.status === 'En servicio').length;
  const maintenanceVehicles = vehicles.filter(v => v.status === 'En mantenimiento').length;
  const overdueMaintenances = vehicles.filter(v => 
    v.nextMaintenanceDate && new Date(v.nextMaintenanceDate) < new Date()
  ).length;

  if (!canRead('logistics')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver la información de logística.
        </Alert>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Gestión Logística
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={handleExport}>
            Exportar
          </Button>
          {canCreate('logistics') && (
            <Button variant="contained" startIcon={<AddIcon />} onClick={handleCreateVehicle}>
              Agregar Vehículo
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
                Total Vehículos
              </Typography>
              <Typography variant="h4" component="div">
                {totalVehicles}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                En Servicio
              </Typography>
              <Typography variant="h4" component="div" color="success.main">
                {activeVehicles}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                En Mantenimiento
              </Typography>
              <Typography variant="h4" component="div" color="warning.main">
                {maintenanceVehicles}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Mantenimientos Vencidos
              </Typography>
              <Typography variant="h4" component="div" color="error.main">
                {overdueMaintenances}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Alertas de mantenimiento */}
      {overdueMaintenances > 0 && (
        <Alert severity="warning" sx={{ mb: 3 }}>
          <Typography variant="body2">
            Hay {overdueMaintenances} vehículo(s) con mantenimiento vencido. Revise el calendario de mantenimientos.
          </Typography>
        </Alert>
      )}

      {/* Filtros */}
      <Paper sx={{ p: 2, mb: 3 }}>
        <Grid container spacing={2} alignItems="center">
          <Grid item xs={12} sm={4}>
            <TextField
              fullWidth
              label="Buscar vehículos"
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
              <InputLabel>Tipo</InputLabel>
              <Select
                value={filterType}
                onChange={(e) => setFilterType(e.target.value)}
                label="Tipo"
              >
                <MenuItem value="">Todos</MenuItem>
                {assetTypes.map(type => (
                  <MenuItem key={type} value={type}>{type}</MenuItem>
                ))}
              </Select>
            </FormControl>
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
                {statusTypes.map(status => (
                  <MenuItem key={status} value={status}>{status}</MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={2}>
            <Chip
              icon={<FilterIcon />}
              label={`${filteredVehicles.length} vehículos`}
              color="primary"
              variant="outlined"
            />
          </Grid>
        </Grid>
      </Paper>

      {/* Tabla de vehículos */}
      <Paper sx={{ height: 600, width: '100%' }}>
        <DataGrid
          rows={filteredVehicles}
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
        <DialogTitle>Agregar Nuevo Vehículo</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} sx={{ mt: 1 }}>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth required>
                <InputLabel>Tipo</InputLabel>
                <Select
                  value={formData.type}
                  onChange={(e) => setFormData({ ...formData, type: e.target.value })}
                  label="Tipo"
                >
                  {assetTypes.map(type => (
                    <MenuItem key={type} value={type}>{type}</MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                required
                label="Marca"
                value={formData.brand}
                onChange={(e) => setFormData({ ...formData, brand: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                required
                label="Modelo"
                value={formData.model}
                onChange={(e) => setFormData({ ...formData, model: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                type="number"
                label="Año"
                value={formData.year}
                onChange={(e) => setFormData({ ...formData, year: parseInt(e.target.value) })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Número de Placa"
                value={formData.plateNumber}
                onChange={(e) => setFormData({ ...formData, plateNumber: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Número de Serie"
                value={formData.serialNumber}
                onChange={(e) => setFormData({ ...formData, serialNumber: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Capacidad"
                value={formData.capacity}
                onChange={(e) => setFormData({ ...formData, capacity: e.target.value })}
                placeholder="ej: 3.5 toneladas"
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Tipo de Combustible</InputLabel>
                <Select
                  value={formData.fuelType}
                  onChange={(e) => setFormData({ ...formData, fuelType: e.target.value })}
                  label="Tipo de Combustible"
                >
                  {fuelTypes.map(fuel => (
                    <MenuItem key={fuel} value={fuel}>{fuel}</MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Conductor Asignado</InputLabel>
                <Select
                  value={formData.assignedDriverId}
                  onChange={(e) => setFormData({ ...formData, assignedDriverId: e.target.value })}
                  label="Conductor Asignado"
                >
                  <MenuItem value="">Sin asignar</MenuItem>
                  {drivers.map(driver => (
                    <MenuItem key={driver.id} value={driver.id}>
                      {driver.firstName} {driver.lastName}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Estado</InputLabel>
                <Select
                  value={formData.status}
                  onChange={(e) => setFormData({ ...formData, status: e.target.value })}
                  label="Estado"
                >
                  {statusTypes.map(status => (
                    <MenuItem key={status} value={status}>{status}</MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                label="Ubicación"
                value={formData.location}
                onChange={(e) => setFormData({ ...formData, location: e.target.value })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                fullWidth
                type="number"
                label="Kilometraje/Horas"
                value={formData.mileage}
                onChange={(e) => setFormData({ ...formData, mileage: parseInt(e.target.value) })}
              />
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
          <Button onClick={() => handleSaveVehicle(false)} variant="contained" disabled={loading}>
            {loading ? 'Guardando...' : 'Crear Vehículo'}
          </Button>
        </DialogActions>
      </Dialog>

      {/* Diálogo de mantenimiento */}
      <Dialog open={openMaintenanceDialog} onClose={() => setOpenMaintenanceDialog(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Programar Mantenimiento</DialogTitle>
        <DialogContent>
          {selectedVehicle && (
            <Box>
              <Alert severity="info" sx={{ mb: 2 }}>
                Programando mantenimiento para: {selectedVehicle.brand} {selectedVehicle.model} ({selectedVehicle.plateNumber})
              </Alert>
              <Grid container spacing={2} sx={{ mt: 1 }}>
                <Grid item xs={12}>
                  <FormControl fullWidth>
                    <InputLabel>Tipo de Mantenimiento</InputLabel>
                    <Select
                      value={maintenanceFormData.type}
                      onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, type: e.target.value })}
                      label="Tipo de Mantenimiento"
                    >
                      {maintenanceTypes.map(type => (
                        <MenuItem key={type} value={type}>{type}</MenuItem>
                      ))}
                    </Select>
                  </FormControl>
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    label="Descripción"
                    value={maintenanceFormData.description}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, description: e.target.value })}
                    placeholder="Descripción del mantenimiento a realizar"
                  />
                </Grid>
                <Grid item xs={12} sm={6}>
                  <TextField
                    fullWidth
                    type="date"
                    label="Fecha Programada"
                    value={maintenanceFormData.scheduledDate}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, scheduledDate: e.target.value })}
                    InputLabelProps={{ shrink: true }}
                  />
                </Grid>
                <Grid item xs={12} sm={6}>
                  <TextField
                    fullWidth
                    type="number"
                    label="Costo Estimado"
                    value={maintenanceFormData.cost}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, cost: parseFloat(e.target.value) })}
                    InputProps={{
                      startAdornment: <InputAdornment position="start">$</InputAdornment>,
                    }}
                  />
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    label="Realizado por"
                    value={maintenanceFormData.performedBy}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, performedBy: e.target.value })}
                    placeholder="Taller o técnico responsable"
                  />
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    type="date"
                    label="Próximo Mantenimiento"
                    value={maintenanceFormData.nextMaintenanceDate}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, nextMaintenanceDate: e.target.value })}
                    InputLabelProps={{ shrink: true }}
                  />
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    label="Notas adicionales"
                    value={maintenanceFormData.notes}
                    onChange={(e) => setMaintenanceFormData({ ...maintenanceFormData, notes: e.target.value })}
                  />
                </Grid>
              </Grid>
            </Box>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenMaintenanceDialog(false)}>Cancelar</Button>
          <Button onClick={handleSaveMaintenance} variant="contained" disabled={loading}>
            {loading ? 'Programando...' : 'Programar Mantenimiento'}
          </Button>
        </DialogActions>
      </Dialog>

      {/* Otros diálogos similares... */}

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

export default LogisticsPage;
