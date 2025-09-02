// ============================================================================
// SIVA ERP - PÁGINA DE SISTEMA DE CUSTODIA/RESGUARDOS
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
  Grid as MuiGrid,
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
  List,
  ListItem,
  ListItemAvatar,
  ListItemText,
  ListItemSecondaryAction,
  Stepper,
  Step,
  StepLabel,
  StepContent,
  Divider,
  Badge,
} from '@mui/material';
import {
  Add as AddIcon,
  Search as SearchIcon,
  FilterList as FilterIcon,
  Assignment as AssignmentIcon,
  AssignmentReturn as ReturnIcon,
  Person as PersonIcon,
  Inventory as InventoryIcon,
  History as HistoryIcon,
  PhotoCamera as PhotoCameraIcon,
  Download as DownloadIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Schedule as ScheduleIcon,
  Warning as WarningIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { Grid } from '../components/common/GridWrapper';
import { useAuth, usePermissions } from '../stores/authStore';
import { CustodyAssignment, Asset, Employee } from '../types';

const CustodyPage: React.FC = () => {
  const { user } = useAuth();
  const { canCreate, canUpdate, canDelete, canRead } = usePermissions();

  // Estados principales
  const [custodyAssignments, setCustodyAssignments] = useState<CustodyAssignment[]>([]);
  const [assets, setAssets] = useState<Asset[]>([]);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [filterEmployee, setFilterEmployee] = useState('');
  const [selectedCustody, setSelectedCustody] = useState<CustodyAssignment | null>(null);
  
  // Estados de diálogos
  const [openAssignDialog, setOpenAssignDialog] = useState(false);
  const [openReturnDialog, setOpenReturnDialog] = useState(false);
  const [openViewDialog, setOpenViewDialog] = useState(false);
  
  // Estados de notificaciones
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });
  
  // Estados del formulario de asignación
  const [assignFormData, setAssignFormData] = useState({
    assetId: '',
    employeeId: '',
    notes: '',
    condition: 'Excelente',
  });

  // Estados del formulario de devolución
  const [returnFormData, setReturnFormData] = useState({
    returnCondition: 'Excelente',
    returnNotes: '',
    returnPhotos: [] as string[],
  });

  // Datos mock
  const mockAssets: Asset[] = [
    {
      id: '1',
      code: 'LAP001',
      name: 'Laptop Dell XPS 13',
      description: 'Laptop para desarrollo',
      category: 'Tecnología',
      serialNumber: 'DLL123456',
      model: 'XPS 13',
      brand: 'Dell',
      status: 'Disponible',
      condition: 'Excelente',
      value: 1200,
      location: 'Almacén IT',
      purchaseDate: '2023-01-10',
      warrantyExpiration: '2026-01-10',
      isActive: true,
      photoUrl: '',
      specifications: {},
      maintenanceRecords: [],
      assignments: []
    },
    {
      id: '2',
      code: 'TAB001',
      name: 'Tablet iPad Pro',
      description: 'Tablet para presentaciones',
      category: 'Tecnología',
      serialNumber: 'APL987654',
      model: 'iPad Pro',
      brand: 'Apple',
      status: 'En Uso',
      condition: 'Muy Bueno',
      value: 800,
      location: 'Con empleado',
      purchaseDate: '2023-03-15',
      warrantyExpiration: '2025-03-15',
      isActive: true,
      photoUrl: '',
      assignedTo: '1',
      specifications: {},
      maintenanceRecords: [],
      assignments: []
    }
  ];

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
    }
  ];

  const mockCustodyAssignments: CustodyAssignment[] = [
    {
      id: '1',
      employeeId: '1',
      assetId: '2',
      asset: mockAssets[1],
      assignedAt: '2024-01-15',
      assignedBy: user?.id || '1',
      returnedAt: undefined,
      returnedBy: undefined,
      notes: 'Asignado para trabajo remoto y presentaciones',
      condition: 'Excelente',
      photos: []
    }
  ];

  // Efecto para cargar datos
  useEffect(() => {
    const loadData = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setAssets(mockAssets);
        setEmployees(mockEmployees);
        setCustodyAssignments(mockCustodyAssignments);
      } catch (error) {
        console.error('Error loading data:', error);
        setSnackbar({ open: true, message: 'Error al cargar datos', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('assets')) {
      loadData();
    }
  }, [canRead, user]);

  // Filtrar asignaciones de custodia
  const filteredCustody = custodyAssignments.filter(custody => {
    const employee = employees.find(emp => emp.id === custody.employeeId);
    const asset = custody.asset;
    
    const matchesSearch = 
      asset.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      asset.code.toLowerCase().includes(searchTerm.toLowerCase()) ||
      employee?.firstName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      employee?.lastName.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesStatus = !filterStatus || 
      (filterStatus === 'active' && !custody.returnedAt) ||
      (filterStatus === 'returned' && custody.returnedAt);
    
    const matchesEmployee = !filterEmployee || custody.employeeId === filterEmployee;

    return matchesSearch && matchesStatus && matchesEmployee;
  });

  // Columnas del DataGrid
  const columns: GridColDef[] = [
    {
      field: 'asset',
      headerName: 'Activo',
      width: 200,
      renderCell: (params) => (
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Avatar sx={{ width: 32, height: 32, bgcolor: 'primary.main' }}>
            <InventoryIcon fontSize="small" />
          </Avatar>
          <Box>
            <Typography variant="body2" fontWeight="bold">
              {params.row.asset.name}
            </Typography>
            <Typography variant="caption" color="text.secondary">
              {params.row.asset.code}
            </Typography>
          </Box>
        </Box>
      ),
    },
    {
      field: 'employee',
      headerName: 'Empleado',
      width: 180,
      renderCell: (params) => {
        const employee = employees.find(emp => emp.id === params.row.employeeId);
        return (
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Avatar sx={{ width: 32, height: 32 }}>
              {employee?.firstName[0]}{employee?.lastName[0]}
            </Avatar>
            <Box>
              <Typography variant="body2">
                {employee?.firstName} {employee?.lastName}
              </Typography>
              <Typography variant="caption" color="text.secondary">
                {employee?.department}
              </Typography>
            </Box>
          </Box>
        );
      },
    },
    {
      field: 'assignedAt',
      headerName: 'Fecha Asignación',
      width: 130,
      renderCell: (params) => new Date(params.value).toLocaleDateString(),
    },
    {
      field: 'condition',
      headerName: 'Condición',
      width: 100,
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={params.value === 'Excelente' ? 'success' : params.value === 'Muy Bueno' ? 'info' : 'warning'}
          size="small"
          variant="outlined"
        />
      ),
    },
    {
      field: 'status',
      headerName: 'Estado',
      width: 120,
      renderCell: (params) => {
        const isReturned = params.row.returnedAt;
        return (
          <Chip
            label={isReturned ? 'Devuelto' : 'Asignado'}
            color={isReturned ? 'success' : 'warning'}
            size="small"
            icon={isReturned ? <CheckCircleIcon /> : <ScheduleIcon />}
          />
        );
      },
    },
    {
      field: 'returnedAt',
      headerName: 'Fecha Devolución',
      width: 130,
      renderCell: (params) => params.value ? new Date(params.value).toLocaleDateString() : '-',
    },
    {
      field: 'actions',
      headerName: 'Acciones',
      width: 120,
      renderCell: (params) => (
        <Box>
          {!params.row.returnedAt && canUpdate('assets') && (
            <IconButton
              size="small"
              onClick={() => handleReturnAsset(params.row)}
              color="primary"
            >
              <ReturnIcon />
            </IconButton>
          )}
          <IconButton
            size="small"
            onClick={() => handleViewCustody(params.row)}
            color="info"
          >
            <HistoryIcon />
          </IconButton>
        </Box>
      ),
      sortable: false,
      filterable: false,
    },
  ];

  // Manejadores de eventos
  const handleAssignAsset = () => {
    setAssignFormData({
      assetId: '',
      employeeId: '',
      notes: '',
      condition: 'Excelente',
    });
    setOpenAssignDialog(true);
  };

  const handleReturnAsset = (custody: CustodyAssignment) => {
    setSelectedCustody(custody);
    setReturnFormData({
      returnCondition: 'Excelente',
      returnNotes: '',
      returnPhotos: [],
    });
    setOpenReturnDialog(true);
  };

  const handleViewCustody = (custody: CustodyAssignment) => {
    setSelectedCustody(custody);
    setOpenViewDialog(true);
  };

  const handleSaveAssignment = async () => {
    try {
      setLoading(true);
      
      if (!assignFormData.assetId || !assignFormData.employeeId) {
        setSnackbar({ open: true, message: 'Por favor seleccione activo y empleado', severity: 'error' });
        return;
      }

      // Verificar si el activo ya está asignado
      const existingAssignment = custodyAssignments.find(
        ca => ca.assetId === assignFormData.assetId && !ca.returnedAt
      );

      if (existingAssignment) {
        setSnackbar({ open: true, message: 'El activo ya está asignado a otro empleado', severity: 'error' });
        return;
      }

      await new Promise(resolve => setTimeout(resolve, 1000));

      const selectedAsset = assets.find(a => a.id === assignFormData.assetId);
      
      const newAssignment: CustodyAssignment = {
        id: Date.now().toString(),
        employeeId: assignFormData.employeeId,
        assetId: assignFormData.assetId,
        asset: selectedAsset!,
        assignedAt: new Date().toISOString().split('T')[0],
        assignedBy: user?.id || '1',
        returnedAt: undefined,
        returnedBy: undefined,
        notes: assignFormData.notes,
        condition: assignFormData.condition,
        photos: []
      };

      setCustodyAssignments([...custodyAssignments, newAssignment]);
      
      // Actualizar estado del activo
      const updatedAssets = assets.map(asset => 
        asset.id === assignFormData.assetId
          ? { ...asset, status: 'En Uso', assignedTo: assignFormData.employeeId }
          : asset
      );
      setAssets(updatedAssets);

      setSnackbar({ open: true, message: 'Activo asignado exitosamente', severity: 'success' });
      setOpenAssignDialog(false);
    } catch (error) {
      console.error('Error saving assignment:', error);
      setSnackbar({ open: true, message: 'Error al asignar activo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleSaveReturn = async () => {
    if (!selectedCustody) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));

      // Actualizar la asignación con datos de devolución
      const updatedCustodyAssignments = custodyAssignments.map(ca => 
        ca.id === selectedCustody.id
          ? {
              ...ca,
              returnedAt: new Date().toISOString().split('T')[0],
              returnedBy: user?.id || '1',
              returnNotes: returnFormData.returnNotes,
              returnCondition: returnFormData.returnCondition,
            }
          : ca
      );
      setCustodyAssignments(updatedCustodyAssignments);

      // Actualizar estado del activo
      const updatedAssets = assets.map(asset => 
        asset.id === selectedCustody.assetId
          ? { 
              ...asset, 
              status: 'Disponible', 
              assignedTo: undefined,
              condition: returnFormData.returnCondition 
            }
          : asset
      );
      setAssets(updatedAssets);

      setSnackbar({ open: true, message: 'Activo devuelto exitosamente', severity: 'success' });
      setOpenReturnDialog(false);
      setSelectedCustody(null);
    } catch (error) {
      console.error('Error returning asset:', error);
      setSnackbar({ open: true, message: 'Error al devolver activo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleExport = () => {
    const csvContent = [
      ['Activo', 'Código', 'Empleado', 'Fecha Asignación', 'Fecha Devolución', 'Estado', 'Condición'],
      ...filteredCustody.map(custody => {
        const employee = employees.find(emp => emp.id === custody.employeeId);
        return [
          custody.asset.name,
          custody.asset.code,
          `${employee?.firstName} ${employee?.lastName}`,
          custody.assignedAt,
          custody.returnedAt || 'Pendiente',
          custody.returnedAt ? 'Devuelto' : 'Asignado',
          custody.condition
        ];
      })
    ].map(row => row.join(',')).join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'resguardos.csv';
    a.click();
    window.URL.revokeObjectURL(url);

    setSnackbar({ open: true, message: 'Datos exportados exitosamente', severity: 'success' });
  };

  const availableAssets = assets.filter(asset => 
    asset.status === 'Disponible' && asset.isActive
  );

  const activeEmployees = employees.filter(emp => emp.isActive);

  if (!canRead('assets')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver la información de resguardos.
        </Alert>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Sistema de Custodia
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={handleExport}>
            Exportar
          </Button>
          {canCreate('assets') && (
            <Button variant="contained" startIcon={<AssignmentIcon />} onClick={handleAssignAsset}>
              Asignar Activo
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
                Total Asignaciones
              </Typography>
              <Typography variant="h4" component="div">
                {custodyAssignments.length}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Activos Asignados
              </Typography>
              <Typography variant="h4" component="div" color="warning.main">
                {custodyAssignments.filter(ca => !ca.returnedAt).length}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Activos Devueltos
              </Typography>
              <Typography variant="h4" component="div" color="success.main">
                {custodyAssignments.filter(ca => ca.returnedAt).length}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Activos Disponibles
              </Typography>
              <Typography variant="h4" component="div" color="info.main">
                {availableAssets.length}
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
              label="Buscar resguardos"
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
                <MenuItem value="active">Asignados</MenuItem>
                <MenuItem value="returned">Devueltos</MenuItem>
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={3}>
            <FormControl fullWidth>
              <InputLabel>Empleado</InputLabel>
              <Select
                value={filterEmployee}
                onChange={(e) => setFilterEmployee(e.target.value)}
                label="Empleado"
              >
                <MenuItem value="">Todos</MenuItem>
                {activeEmployees.map(employee => (
                  <MenuItem key={employee.id} value={employee.id}>
                    {employee.firstName} {employee.lastName}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={2}>
            <Chip
              icon={<FilterIcon />}
              label={`${filteredCustody.length} registros`}
              color="primary"
              variant="outlined"
            />
          </Grid>
        </Grid>
      </Paper>

      {/* Tabla de custodia */}
      <Paper sx={{ height: 600, width: '100%' }}>
        <DataGrid
          rows={filteredCustody}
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

      {/* Diálogo de asignación */}
      <Dialog open={openAssignDialog} onClose={() => setOpenAssignDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Asignar Activo a Empleado</DialogTitle>
        <DialogContent>
          <Grid container spacing={2} sx={{ mt: 1 }}>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth required>
                <InputLabel>Activo</InputLabel>
                <Select
                  value={assignFormData.assetId}
                  onChange={(e) => setAssignFormData({ ...assignFormData, assetId: e.target.value })}
                  label="Activo"
                >
                  {availableAssets.map(asset => (
                    <MenuItem key={asset.id} value={asset.id}>
                      {asset.name} ({asset.code})
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth required>
                <InputLabel>Empleado</InputLabel>
                <Select
                  value={assignFormData.employeeId}
                  onChange={(e) => setAssignFormData({ ...assignFormData, employeeId: e.target.value })}
                  label="Empleado"
                >
                  {activeEmployees.map(employee => (
                    <MenuItem key={employee.id} value={employee.id}>
                      {employee.firstName} {employee.lastName} - {employee.department}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12} sm={6}>
              <FormControl fullWidth>
                <InputLabel>Condición</InputLabel>
                <Select
                  value={assignFormData.condition}
                  onChange={(e) => setAssignFormData({ ...assignFormData, condition: e.target.value })}
                  label="Condición"
                >
                  <MenuItem value="Excelente">Excelente</MenuItem>
                  <MenuItem value="Muy Bueno">Muy Bueno</MenuItem>
                  <MenuItem value="Bueno">Bueno</MenuItem>
                  <MenuItem value="Regular">Regular</MenuItem>
                </Select>
              </FormControl>
            </Grid>
            <Grid item xs={12}>
              <TextField
                fullWidth
                multiline
                rows={3}
                label="Notas"
                value={assignFormData.notes}
                onChange={(e) => setAssignFormData({ ...assignFormData, notes: e.target.value })}
                placeholder="Notas adicionales sobre la asignación..."
              />
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenAssignDialog(false)}>Cancelar</Button>
          <Button onClick={handleSaveAssignment} variant="contained" disabled={loading}>
            {loading ? 'Asignando...' : 'Asignar'}
          </Button>
        </DialogActions>
      </Dialog>

      {/* Diálogo de devolución */}
      <Dialog open={openReturnDialog} onClose={() => setOpenReturnDialog(false)} maxWidth="md" fullWidth>
        <DialogTitle>Devolver Activo</DialogTitle>
        <DialogContent>
          {selectedCustody && (
            <Box>
              <Alert severity="info" sx={{ mb: 2 }}>
                Devolviendo: {selectedCustody.asset.name} ({selectedCustody.asset.code})
              </Alert>
              <Grid container spacing={2} sx={{ mt: 1 }}>
                <Grid item xs={12} sm={6}>
                  <FormControl fullWidth>
                    <InputLabel>Condición de Devolución</InputLabel>
                    <Select
                      value={returnFormData.returnCondition}
                      onChange={(e) => setReturnFormData({ ...returnFormData, returnCondition: e.target.value })}
                      label="Condición de Devolución"
                    >
                      <MenuItem value="Excelente">Excelente</MenuItem>
                      <MenuItem value="Muy Bueno">Muy Bueno</MenuItem>
                      <MenuItem value="Bueno">Bueno</MenuItem>
                      <MenuItem value="Regular">Regular</MenuItem>
                      <MenuItem value="Malo">Malo</MenuItem>
                    </Select>
                  </FormControl>
                </Grid>
                <Grid item xs={12}>
                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    label="Notas de Devolución"
                    value={returnFormData.returnNotes}
                    onChange={(e) => setReturnFormData({ ...returnFormData, returnNotes: e.target.value })}
                    placeholder="Observaciones sobre el estado del activo al momento de la devolución..."
                  />
                </Grid>
              </Grid>
            </Box>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenReturnDialog(false)}>Cancelar</Button>
          <Button onClick={handleSaveReturn} variant="contained" disabled={loading}>
            {loading ? 'Procesando...' : 'Confirmar Devolución'}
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

export default CustodyPage;
