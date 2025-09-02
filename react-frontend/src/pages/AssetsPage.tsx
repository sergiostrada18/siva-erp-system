// ============================================================================
// SIVA ERP - PÁGINA DE GESTIÓN DE ACTIVOS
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
  CardMedia,
  CardActions,
  Fab,
  Alert,
  Snackbar,
  InputAdornment,
  List,
  ListItem,
  ListItemText,
  Tab,
  Tabs,
  Badge,
  LinearProgress,
} from '@mui/material';
import {
  Add as AddIcon,
  Search as SearchIcon,
  FilterList as FilterIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  MoreVert as MoreVertIcon,
  Inventory as InventoryIcon,
  QrCode as QrCodeIcon,
  PhotoCamera as PhotoCameraIcon,
  Assignment as AssignmentIcon,
  Build as BuildIcon,
  History as HistoryIcon,
  Download as DownloadIcon,
  Security as SecurityIcon,
  Computer as ComputerIcon,
  Construction as ConstructionIcon,
  DirectionsCar as CarIcon,
} from '@mui/icons-material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { Grid } from '../components/common/GridWrapper';
import { useAuth, usePermissions } from '../stores/authStore';
import { Asset, MaintenanceRecord } from '../types';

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
      id={`asset-tabpanel-${index}`}
      aria-labelledby={`asset-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ p: 3 }}>{children}</Box>}
    </div>
  );
}

const AssetsPage: React.FC = () => {
  const { user } = useAuth();
  const { canCreate, canUpdate, canDelete, canRead } = usePermissions();

  // Estados principales
  const [assets, setAssets] = useState<Asset[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterCategory, setFilterCategory] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [selectedAsset, setSelectedAsset] = useState<Asset | null>(null);
  
  // Estados de diálogos
  const [openCreateDialog, setOpenCreateDialog] = useState(false);
  const [openEditDialog, setOpenEditDialog] = useState(false);
  const [openViewDialog, setOpenViewDialog] = useState(false);
  const [openDeleteDialog, setOpenDeleteDialog] = useState(false);
  const [openMaintenanceDialog, setOpenMaintenanceDialog] = useState(false);
  
  // Estados de menús
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedRowId, setSelectedRowId] = useState<string | null>(null);
  
  // Estados de notificaciones
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });
  
  // Estados del formulario
  const [formData, setFormData] = useState<Partial<Asset>>({
    name: '',
    description: '',
    category: '',
    serialNumber: '',
    model: '',
    brand: '',
    status: 'Disponible',
    condition: 'Excelente',
    value: 0,
    location: '',
    isActive: true,
  });

  // Estados para vista detallada
  const [tabValue, setTabValue] = useState(0);

  // Datos mock - en producción vendrían de la API
  const mockAssets: Asset[] = [
    {
      id: '1',
      code: 'LAP001',
      name: 'Laptop Dell XPS 13',
      description: 'Laptop para desarrollo de software',
      category: 'Tecnología',
      serialNumber: 'DLL123456789',
      model: 'XPS 13',
      brand: 'Dell',
      status: 'En Uso',
      condition: 'Excelente',
      value: 1200,
      location: 'Oficina Principal',
      purchaseDate: '2023-01-15',
      warrantyExpiration: '2026-01-15',
      isActive: true,
      photoUrl: '',
      assignedTo: '1',
      specifications: {
        ram: '16GB DDR4',
        storage: '512GB SSD',
        processor: 'Intel Core i7-1165G7',
        screen: '13.3" FHD',
        os: 'Windows 11 Pro'
      },
      maintenanceRecords: [
        {
          id: '1',
          assetId: '1',
          type: 'Preventivo',
          description: 'Limpieza general y actualización de software',
          performedBy: '1',
          performedAt: '2024-06-15',
          cost: 50,
          notes: 'Mantenimiento rutinario completado exitosamente'
        }
      ],
      assignments: []
    },
    {
      id: '2',
      code: 'TAB001',
      name: 'Tablet iPad Pro',
      description: 'Tablet para presentaciones y trabajo móvil',
      category: 'Tecnología',
      serialNumber: 'APL987654321',
      model: 'iPad Pro 12.9"',
      brand: 'Apple',
      status: 'Disponible',
      condition: 'Muy Bueno',
      value: 800,
      location: 'Almacén IT',
      purchaseDate: '2023-03-10',
      warrantyExpiration: '2025-03-10',
      isActive: true,
      photoUrl: '',
      assignedTo: undefined,
      specifications: {
        storage: '256GB',
        screen: '12.9" Liquid Retina',
        connectivity: 'Wi-Fi + Cellular'
      },
      maintenanceRecords: [],
      assignments: []
    },
    {
      id: '3',
      code: 'HER001',
      name: 'Taladro Profesional',
      description: 'Taladro eléctrico para construcción',
      category: 'Herramientas',
      serialNumber: 'BOH456789123',
      model: 'GSB 120-LI',
      brand: 'Bosch',
      status: 'En Mantenimiento',
      condition: 'Bueno',
      value: 150,
      location: 'Taller',
      purchaseDate: '2022-08-20',
      warrantyExpiration: '2024-08-20',
      isActive: true,
      photoUrl: '',
      assignedTo: undefined,
      specifications: {
        power: '12V',
        torque: '30 Nm',
        battery: 'Litio-ion'
      },
      maintenanceRecords: [
        {
          id: '2',
          assetId: '3',
          type: 'Correctivo',
          description: 'Reparación de motor',
          performedBy: '2',
          performedAt: '2024-08-01',
          cost: 75,
          notes: 'Motor reparado, funcionando correctamente'
        }
      ],
      assignments: []
    }
  ];

  const categories = ['Tecnología', 'Herramientas', 'Vehículos', 'Mobiliario', 'Equipos', 'Otros'];
  const statuses = ['Disponible', 'En Uso', 'En Mantenimiento', 'Fuera de Servicio'];
  const conditions = ['Excelente', 'Muy Bueno', 'Bueno', 'Regular', 'Malo'];

  // Efecto para cargar activos
  useEffect(() => {
    const loadAssets = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setAssets(mockAssets);
      } catch (error) {
        console.error('Error loading assets:', error);
        setSnackbar({ open: true, message: 'Error al cargar activos', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('assets')) {
      loadAssets();
    }
  }, [canRead]);

  // Filtrar activos
  const filteredAssets = assets.filter(asset => {
    const matchesSearch = 
      asset.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      asset.code.toLowerCase().includes(searchTerm.toLowerCase()) ||
      asset.serialNumber.toLowerCase().includes(searchTerm.toLowerCase()) ||
      asset.brand.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesCategory = !filterCategory || asset.category === filterCategory;
    const matchesStatus = !filterStatus || asset.status === filterStatus;

    return matchesSearch && matchesCategory && matchesStatus;
  });

  // Columnas del DataGrid
  const columns: GridColDef[] = [
    {
      field: 'photoUrl',
      headerName: '',
      width: 70,
      renderCell: (params) => {
        const getIcon = (category: string) => {
          switch (category) {
            case 'Tecnología': return <ComputerIcon />;
            case 'Herramientas': return <BuildIcon />;
            case 'Vehículos': return <CarIcon />;
            case 'Construcción': return <ConstructionIcon />;
            default: return <InventoryIcon />;
          }
        };
        return (
          <Avatar sx={{ width: 40, height: 40, bgcolor: 'primary.main' }}>
            {getIcon(params.row.category)}
          </Avatar>
        );
      },
      sortable: false,
      filterable: false,
    },
    { field: 'code', headerName: 'Código', width: 100 },
    { field: 'name', headerName: 'Nombre', width: 200 },
    { field: 'category', headerName: 'Categoría', width: 120 },
    { field: 'brand', headerName: 'Marca', width: 100 },
    { field: 'model', headerName: 'Modelo', width: 120 },
    {
      field: 'status',
      headerName: 'Estado',
      width: 130,
      renderCell: (params) => {
        const getColor = (status: string) => {
          switch (status) {
            case 'Disponible': return 'success';
            case 'En Uso': return 'info';
            case 'En Mantenimiento': return 'warning';
            case 'Fuera de Servicio': return 'error';
            default: return 'default';
          }
        };
        return (
          <Chip
            label={params.value}
            color={getColor(params.value) as any}
            size="small"
          />
        );
      },
    },
    {
      field: 'condition',
      headerName: 'Condición',
      width: 100,
      renderCell: (params) => {
        const getColor = (condition: string) => {
          switch (condition) {
            case 'Excelente': return 'success';
            case 'Muy Bueno': return 'info';
            case 'Bueno': return 'primary';
            case 'Regular': return 'warning';
            case 'Malo': return 'error';
            default: return 'default';
          }
        };
        return (
          <Chip
            label={params.value}
            color={getColor(params.value) as any}
            size="small"
            variant="outlined"
          />
        );
      },
    },
    {
      field: 'value',
      headerName: 'Valor',
      width: 100,
      renderCell: (params) => `$${params.value.toLocaleString()}`,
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
    const asset = assets.find(asset => asset.id === selectedRowId);
    if (asset) {
      setSelectedAsset(asset);
      setOpenViewDialog(true);
    }
    handleMenuClose();
  };

  const handleEdit = () => {
    const asset = assets.find(asset => asset.id === selectedRowId);
    if (asset) {
      setSelectedAsset(asset);
      setFormData(asset);
      setOpenEditDialog(true);
    }
    handleMenuClose();
  };

  const handleDelete = () => {
    const asset = assets.find(asset => asset.id === selectedRowId);
    if (asset) {
      setSelectedAsset(asset);
      setOpenDeleteDialog(true);
    }
    handleMenuClose();
  };

  const handleMaintenance = () => {
    const asset = assets.find(asset => asset.id === selectedRowId);
    if (asset) {
      setSelectedAsset(asset);
      setOpenMaintenanceDialog(true);
    }
    handleMenuClose();
  };

  const handleCreateAsset = () => {
    setFormData({
      name: '',
      description: '',
      category: '',
      serialNumber: '',
      model: '',
      brand: '',
      status: 'Disponible',
      condition: 'Excelente',
      value: 0,
      location: '',
      isActive: true,
    });
    setOpenCreateDialog(true);
  };

  const handleSaveAsset = async () => {
    try {
      setLoading(true);
      
      if (!formData.name || !formData.category || !formData.serialNumber) {
        setSnackbar({ open: true, message: 'Por favor complete los campos obligatorios', severity: 'error' });
        return;
      }

      await new Promise(resolve => setTimeout(resolve, 1000));

      if (selectedAsset) {
        const updatedAssets = assets.map(asset => 
          asset.id === selectedAsset.id 
            ? { ...asset, ...formData }
            : asset
        );
        setAssets(updatedAssets);
        setSnackbar({ open: true, message: 'Activo actualizado exitosamente', severity: 'success' });
      } else {
        const newAsset: Asset = {
          id: Date.now().toString(),
          code: `AST${String(assets.length + 1).padStart(3, '0')}`,
          ...formData as Asset,
          purchaseDate: new Date().toISOString().split('T')[0],
          warrantyExpiration: new Date(Date.now() + 365 * 24 * 60 * 60 * 1000 * 3).toISOString().split('T')[0],
          photoUrl: '',
          specifications: {},
          maintenanceRecords: [],
          assignments: []
        };
        setAssets([...assets, newAsset]);
        setSnackbar({ open: true, message: 'Activo creado exitosamente', severity: 'success' });
      }

      setOpenCreateDialog(false);
      setOpenEditDialog(false);
      setSelectedAsset(null);
    } catch (error) {
      console.error('Error saving asset:', error);
      setSnackbar({ open: true, message: 'Error al guardar activo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleDeleteConfirm = async () => {
    if (!selectedAsset) return;

    try {
      setLoading(true);
      await new Promise(resolve => setTimeout(resolve, 1000));

      const updatedAssets = assets.filter(asset => asset.id !== selectedAsset.id);
      setAssets(updatedAssets);
      
      setSnackbar({ open: true, message: 'Activo eliminado exitosamente', severity: 'success' });
      setOpenDeleteDialog(false);
      setSelectedAsset(null);
    } catch (error) {
      console.error('Error deleting asset:', error);
      setSnackbar({ open: true, message: 'Error al eliminar activo', severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const handleExport = () => {
    const csvContent = [
      ['Código', 'Nombre', 'Categoría', 'Marca', 'Modelo', 'Estado', 'Condición', 'Valor', 'Ubicación'],
      ...filteredAssets.map(asset => [
        asset.code,
        asset.name,
        asset.category,
        asset.brand,
        asset.model,
        asset.status,
        asset.condition,
        asset.value.toString(),
        asset.location
      ])
    ].map(row => row.join(',')).join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'activos.csv';
    a.click();
    window.URL.revokeObjectURL(url);

    setSnackbar({ open: true, message: 'Datos exportados exitosamente', severity: 'success' });
  };

  const generateQRCode = (assetCode: string) => {
    // Simular generación de QR
    setSnackbar({ open: true, message: `QR generado para ${assetCode}`, severity: 'success' });
  };

  if (!canRead('assets')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver la información de activos.
        </Alert>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Gestión de Activos
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={handleExport}>
            Exportar
          </Button>
          {canCreate('assets') && (
            <Button variant="contained" startIcon={<AddIcon />} onClick={handleCreateAsset}>
              Nuevo Activo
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
                Total Activos
              </Typography>
              <Typography variant="h4" component="div">
                {assets.length}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                En Uso
              </Typography>
              <Typography variant="h4" component="div" color="info.main">
                {assets.filter(a => a.status === 'En Uso').length}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Disponibles
              </Typography>
              <Typography variant="h4" component="div" color="success.main">
                {assets.filter(a => a.status === 'Disponible').length}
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
                {assets.filter(a => a.status === 'En Mantenimiento').length}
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
              label="Buscar activos"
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
              <InputLabel>Categoría</InputLabel>
              <Select
                value={filterCategory}
                onChange={(e) => setFilterCategory(e.target.value)}
                label="Categoría"
              >
                <MenuItem value="">Todas</MenuItem>
                {categories.map(category => (
                  <MenuItem key={category} value={category}>{category}</MenuItem>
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
                {statuses.map(status => (
                  <MenuItem key={status} value={status}>{status}</MenuItem>
                ))}
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={2}>
            <Chip
              icon={<FilterIcon />}
              label={`${filteredAssets.length} activos`}
              color="primary"
              variant="outlined"
            />
          </Grid>
        </Grid>
      </Paper>

      {/* Tabla de activos */}
      <Paper sx={{ height: 600, width: '100%' }}>
        <DataGrid
          rows={filteredAssets}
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
          <InventoryIcon sx={{ mr: 1 }} />
          Ver Detalles
        </MenuItem>
        <MenuItem onClick={() => {
          const asset = assets.find(a => a.id === selectedRowId);
          if (asset) generateQRCode(asset.code);
          handleMenuClose();
        }}>
          <QrCodeIcon sx={{ mr: 1 }} />
          Generar QR
        </MenuItem>
        {canUpdate('assets') && (
          <MenuItem onClick={handleEdit}>
            <EditIcon sx={{ mr: 1 }} />
            Editar
          </MenuItem>
        )}
        <MenuItem onClick={handleMaintenance}>
          <BuildIcon sx={{ mr: 1 }} />
          Mantenimiento
        </MenuItem>
        {canDelete('assets') && (
          <MenuItem onClick={handleDelete} sx={{ color: 'error.main' }}>
            <DeleteIcon sx={{ mr: 1 }} />
            Eliminar
          </MenuItem>
        )}
      </Menu>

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

export default AssetsPage;
