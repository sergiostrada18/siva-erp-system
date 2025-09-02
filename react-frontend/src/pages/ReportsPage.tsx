// ============================================================================
// SIVA ERP - PÁGINA DE REPORTES Y ANALYTICS
// ============================================================================

import React, { useState, useEffect } from 'react';
import {
  Box,
  Paper,
  Typography,
  Button,
  Grid as MuiGrid,
  Card,
  CardContent,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Tabs,
  Tab,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Chip,
  LinearProgress,
  Alert,
  Snackbar,
  TextField,
} from '@mui/material';
import {
  Assessment as ReportIcon,
  TrendingUp as TrendingUpIcon,
  Download as DownloadIcon,
  Print as PrintIcon,
  DateRange as DateRangeIcon,
  PieChart as PieChartIcon,
  BarChart as BarChartIcon,
  Timeline as TimelineIcon,
  AttachMoney as MoneyIcon,
  People as PeopleIcon,
  Inventory as InventoryIcon,
  Business as BusinessIcon,
} from '@mui/icons-material';
import { Grid } from '../components/common/GridWrapper';
import { useAuth, usePermissions } from '../stores/authStore';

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

interface ReportData {
  employees: {
    total: number;
    active: number;
    byDepartment: { [key: string]: number };
    newHires: number;
  };
  assets: {
    total: number;
    available: number;
    inUse: number;
    maintenance: number;
    byCategory: { [key: string]: number };
    totalValue: number;
  };
  projects: {
    total: number;
    active: number;
    completed: number;
    delayed: number;
    totalBudget: number;
    spentBudget: number;
  };
  financial: {
    revenue: number;
    expenses: number;
    profit: number;
    monthlyRevenue: { month: string; amount: number }[];
  };
}

const ReportsPage: React.FC = () => {
  const { user } = useAuth();
  const { canRead } = usePermissions();

  // Estados principales
  const [loading, setLoading] = useState(true);
  const [tabValue, setTabValue] = useState(0);
  const [reportData, setReportData] = useState<ReportData | null>(null);
  const [dateRange, setDateRange] = useState('month');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [selectedReport, setSelectedReport] = useState('general');
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' as 'success' | 'error' });

  // Datos mock para reportes
  const mockReportData: ReportData = {
    employees: {
      total: 45,
      active: 42,
      byDepartment: {
        'Desarrollo': 15,
        'Recursos Humanos': 5,
        'Logística': 8,
        'Administración': 7,
        'Ventas': 6,
        'Soporte': 4
      },
      newHires: 3
    },
    assets: {
      total: 156,
      available: 89,
      inUse: 52,
      maintenance: 15,
      byCategory: {
        'Tecnología': 65,
        'Mobiliario': 45,
        'Vehículos': 25,
        'Equipos': 21
      },
      totalValue: 2500000
    },
    projects: {
      total: 12,
      active: 5,
      completed: 6,
      delayed: 1,
      totalBudget: 1200000,
      spentBudget: 750000
    },
    financial: {
      revenue: 8500000,
      expenses: 6200000,
      profit: 2300000,
      monthlyRevenue: [
        { month: 'Enero', amount: 750000 },
        { month: 'Febrero', amount: 820000 },
        { month: 'Marzo', amount: 690000 },
        { month: 'Abril', amount: 950000 },
        { month: 'Mayo', amount: 880000 },
        { month: 'Junio', amount: 720000 }
      ]
    }
  };

  // Efecto para cargar datos
  useEffect(() => {
    const loadReportData = async () => {
      setLoading(true);
      try {
        await new Promise(resolve => setTimeout(resolve, 1000));
        setReportData(mockReportData);
      } catch (error) {
        console.error('Error loading report data:', error);
        setSnackbar({ open: true, message: 'Error al cargar datos de reportes', severity: 'error' });
      } finally {
        setLoading(false);
      }
    };

    if (canRead('reports')) {
      loadReportData();
    }
  }, [canRead]);

  const handleExportReport = (format: 'pdf' | 'excel' | 'csv') => {
    // Simulación de exportación
    setSnackbar({ 
      open: true, 
      message: `Reporte exportado en formato ${format.toUpperCase()}`, 
      severity: 'success' 
    });
  };

  const handlePrintReport = () => {
    window.print();
    setSnackbar({ open: true, message: 'Enviando reporte a impresora', severity: 'success' });
  };

  if (!canRead('reports')) {
    return (
      <Box sx={{ p: 3 }}>
        <Alert severity="error">
          No tienes permisos para ver los reportes.
        </Alert>
      </Box>
    );
  }

  if (loading || !reportData) {
    return (
      <Box sx={{ p: 3 }}>
        <LinearProgress />
        <Typography sx={{ mt: 2 }}>Cargando reportes...</Typography>
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', color: '#1976d2' }}>
          Reportes y Analytics
        </Typography>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <Button variant="outlined" startIcon={<PrintIcon />} onClick={handlePrintReport}>
            Imprimir
          </Button>
          <Button variant="outlined" startIcon={<DownloadIcon />} onClick={() => handleExportReport('pdf')}>
            Exportar PDF
          </Button>
          <Button variant="contained" startIcon={<DownloadIcon />} onClick={() => handleExportReport('excel')}>
            Exportar Excel
          </Button>
        </Box>
      </Box>

      {/* Controles de filtros */}
      <Paper sx={{ p: 2, mb: 3 }}>
        <Grid container spacing={2} alignItems="center">
          <Grid item xs={12} sm={3}>
            <FormControl fullWidth>
              <InputLabel>Tipo de Reporte</InputLabel>
              <Select
                value={selectedReport}
                onChange={(e) => setSelectedReport(e.target.value)}
                label="Tipo de Reporte"
              >
                <MenuItem value="general">Reporte General</MenuItem>
                <MenuItem value="employees">Recursos Humanos</MenuItem>
                <MenuItem value="assets">Gestión de Activos</MenuItem>
                <MenuItem value="projects">Proyectos</MenuItem>
                <MenuItem value="financial">Financiero</MenuItem>
              </Select>
            </FormControl>
          </Grid>
          <Grid item xs={12} sm={3}>
            <FormControl fullWidth>
              <InputLabel>Período</InputLabel>
              <Select
                value={dateRange}
                onChange={(e) => setDateRange(e.target.value)}
                label="Período"
              >
                <MenuItem value="week">Esta semana</MenuItem>
                <MenuItem value="month">Este mes</MenuItem>
                <MenuItem value="quarter">Este trimestre</MenuItem>
                <MenuItem value="year">Este año</MenuItem>
                <MenuItem value="custom">Personalizado</MenuItem>
              </Select>
            </FormControl>
          </Grid>
          {dateRange === 'custom' && (
            <>
              <Grid item xs={12} sm={3}>
                <TextField
                  fullWidth
                  type="date"
                  label="Fecha Inicio"
                  value={startDate}
                  onChange={(e) => setStartDate(e.target.value)}
                  InputLabelProps={{ shrink: true }}
                />
              </Grid>
              <Grid item xs={12} sm={3}>
                <TextField
                  fullWidth
                  type="date"
                  label="Fecha Fin"
                  value={endDate}
                  onChange={(e) => setEndDate(e.target.value)}
                  InputLabelProps={{ shrink: true }}
                />
              </Grid>
            </>
          )}
        </Grid>
      </Paper>

      {/* Resumen Ejecutivo */}
      <Grid container spacing={3} sx={{ mb: 3 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                <PeopleIcon color="primary" />
                <Typography color="textSecondary" gutterBottom>
                  Empleados Activos
                </Typography>
              </Box>
              <Typography variant="h4" component="div">
                {reportData.employees.active}
              </Typography>
              <Typography variant="body2" color="success.main">
                +{reportData.employees.newHires} nuevos este mes
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                <InventoryIcon color="info" />
                <Typography color="textSecondary" gutterBottom>
                  Activos Totales
                </Typography>
              </Box>
              <Typography variant="h4" component="div">
                {reportData.assets.total}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Valor: ${reportData.assets.totalValue.toLocaleString()}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                <BusinessIcon color="warning" />
                <Typography color="textSecondary" gutterBottom>
                  Proyectos Activos
                </Typography>
              </Box>
              <Typography variant="h4" component="div">
                {reportData.projects.active}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                {reportData.projects.completed} completados
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                <MoneyIcon color="success" />
                <Typography color="textSecondary" gutterBottom>
                  Beneficio
                </Typography>
              </Box>
              <Typography variant="h4" component="div">
                ${(reportData.financial.profit / 1000000).toFixed(1)}M
              </Typography>
              <Typography variant="body2" color="success.main">
                Margen: {((reportData.financial.profit / reportData.financial.revenue) * 100).toFixed(1)}%
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Tabs para diferentes reportes */}
      <Paper sx={{ width: '100%' }}>
        <Tabs value={tabValue} onChange={(e, newValue) => setTabValue(newValue)} variant="fullWidth">
          <Tab label="Recursos Humanos" icon={<PeopleIcon />} />
          <Tab label="Gestión de Activos" icon={<InventoryIcon />} />
          <Tab label="Proyectos" icon={<BusinessIcon />} />
          <Tab label="Financiero" icon={<MoneyIcon />} />
        </Tabs>

        {/* Tab Panel - Recursos Humanos */}
        <TabPanel value={tabValue} index={0}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Empleados por Departamento
                  </Typography>
                  <TableContainer>
                    <Table size="small">
                      <TableHead>
                        <TableRow>
                          <TableCell>Departamento</TableCell>
                          <TableCell align="right">Empleados</TableCell>
                          <TableCell align="right">Porcentaje</TableCell>
                        </TableRow>
                      </TableHead>
                      <TableBody>
                        {Object.entries(reportData.employees.byDepartment).map(([dept, count]) => (
                          <TableRow key={dept}>
                            <TableCell>{dept}</TableCell>
                            <TableCell align="right">{count}</TableCell>
                            <TableCell align="right">
                              {((count / reportData.employees.total) * 100).toFixed(1)}%
                            </TableCell>
                          </TableRow>
                        ))}
                      </TableBody>
                    </Table>
                  </TableContainer>
                </CardContent>
              </Card>
            </Grid>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Estadísticas de Personal
                  </Typography>
                  <Box sx={{ mb: 2 }}>
                    <Typography variant="body2" color="text.secondary">
                      Empleados Activos vs Total
                    </Typography>
                    <LinearProgress 
                      variant="determinate" 
                      value={(reportData.employees.active / reportData.employees.total) * 100}
                      sx={{ height: 10, borderRadius: 1, mt: 1 }}
                    />
                    <Typography variant="caption">
                      {reportData.employees.active} de {reportData.employees.total} empleados
                    </Typography>
                  </Box>
                  <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', mt: 2 }}>
                    <Chip label={`${reportData.employees.active} Activos`} color="success" />
                    <Chip label={`${reportData.employees.total - reportData.employees.active} Inactivos`} color="default" />
                    <Chip label={`${reportData.employees.newHires} Nuevos`} color="info" />
                  </Box>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Tab Panel - Gestión de Activos */}
        <TabPanel value={tabValue} index={1}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Estado de Activos
                  </Typography>
                  <Grid container spacing={2}>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="success.main">
                          {reportData.assets.available}
                        </Typography>
                        <Typography variant="body2">Disponibles</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="info.main">
                          {reportData.assets.inUse}
                        </Typography>
                        <Typography variant="body2">En Uso</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="warning.main">
                          {reportData.assets.maintenance}
                        </Typography>
                        <Typography variant="body2">Mantenimiento</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="primary.main">
                          {reportData.assets.total}
                        </Typography>
                        <Typography variant="body2">Total</Typography>
                      </Box>
                    </Grid>
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Activos por Categoría
                  </Typography>
                  <TableContainer>
                    <Table size="small">
                      <TableHead>
                        <TableRow>
                          <TableCell>Categoría</TableCell>
                          <TableCell align="right">Cantidad</TableCell>
                          <TableCell align="right">%</TableCell>
                        </TableRow>
                      </TableHead>
                      <TableBody>
                        {Object.entries(reportData.assets.byCategory).map(([category, count]) => (
                          <TableRow key={category}>
                            <TableCell>{category}</TableCell>
                            <TableCell align="right">{count}</TableCell>
                            <TableCell align="right">
                              {((count / reportData.assets.total) * 100).toFixed(1)}%
                            </TableCell>
                          </TableRow>
                        ))}
                      </TableBody>
                    </Table>
                  </TableContainer>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Tab Panel - Proyectos */}
        <TabPanel value={tabValue} index={2}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Estado de Proyectos
                  </Typography>
                  <Grid container spacing={2}>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="warning.main">
                          {reportData.projects.active}
                        </Typography>
                        <Typography variant="body2">Activos</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="success.main">
                          {reportData.projects.completed}
                        </Typography>
                        <Typography variant="body2">Completados</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="error.main">
                          {reportData.projects.delayed}
                        </Typography>
                        <Typography variant="body2">Retrasados</Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={6}>
                      <Box sx={{ textAlign: 'center' }}>
                        <Typography variant="h4" color="primary.main">
                          {reportData.projects.total}
                        </Typography>
                        <Typography variant="body2">Total</Typography>
                      </Box>
                    </Grid>
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Presupuesto de Proyectos
                  </Typography>
                  <Box sx={{ mb: 2 }}>
                    <Typography variant="body2" color="text.secondary">
                      Presupuesto Utilizado
                    </Typography>
                    <LinearProgress 
                      variant="determinate" 
                      value={(reportData.projects.spentBudget / reportData.projects.totalBudget) * 100}
                      sx={{ height: 10, borderRadius: 1, mt: 1 }}
                    />
                    <Typography variant="caption">
                      ${reportData.projects.spentBudget.toLocaleString()} de ${reportData.projects.totalBudget.toLocaleString()}
                    </Typography>
                  </Box>
                  <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', mt: 2 }}>
                    <Chip 
                      label={`$${(reportData.projects.spentBudget / 1000000).toFixed(1)}M Gastado`} 
                      color="warning" 
                    />
                    <Chip 
                      label={`$${((reportData.projects.totalBudget - reportData.projects.spentBudget) / 1000000).toFixed(1)}M Restante`} 
                      color="success" 
                    />
                  </Box>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>

        {/* Tab Panel - Financiero */}
        <TabPanel value={tabValue} index={3}>
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Resumen Financiero
                  </Typography>
                  <Grid container spacing={2}>
                    <Grid item xs={12}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                        <Typography>Ingresos:</Typography>
                        <Typography color="success.main" fontWeight="bold">
                          ${(reportData.financial.revenue / 1000000).toFixed(1)}M
                        </Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={12}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                        <Typography>Gastos:</Typography>
                        <Typography color="error.main" fontWeight="bold">
                          ${(reportData.financial.expenses / 1000000).toFixed(1)}M
                        </Typography>
                      </Box>
                    </Grid>
                    <Grid item xs={12}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                        <Typography fontWeight="bold">Beneficio:</Typography>
                        <Typography color="primary.main" fontWeight="bold">
                          ${(reportData.financial.profit / 1000000).toFixed(1)}M
                        </Typography>
                      </Box>
                    </Grid>
                  </Grid>
                </CardContent>
              </Card>
            </Grid>
            <Grid item xs={12} md={6}>
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Ingresos Mensuales
                  </Typography>
                  <TableContainer>
                    <Table size="small">
                      <TableHead>
                        <TableRow>
                          <TableCell>Mes</TableCell>
                          <TableCell align="right">Ingresos</TableCell>
                        </TableRow>
                      </TableHead>
                      <TableBody>
                        {reportData.financial.monthlyRevenue.map((month) => (
                          <TableRow key={month.month}>
                            <TableCell>{month.month}</TableCell>
                            <TableCell align="right">
                              ${month.amount.toLocaleString()}
                            </TableCell>
                          </TableRow>
                        ))}
                      </TableBody>
                    </Table>
                  </TableContainer>
                </CardContent>
              </Card>
            </Grid>
          </Grid>
        </TabPanel>
      </Paper>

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

export default ReportsPage;
