// ============================================================================
// SIVA ERP - MÓDULO DE FACTURACIÓN COMPLETO
// ============================================================================

import React, { useState } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Button,
  TextField,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Stack,
  Chip,
  Avatar,
  TablePagination,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  Divider,
  Alert,
} from '@mui/material';
import {
  Receipt as InvoiceIcon,
  Add as AddIcon,
  Edit as EditIcon,
  Delete as DeleteIcon,
  Visibility as ViewIcon,
  Download as DownloadIcon,
  Search as SearchIcon,
  AttachMoney as MoneyIcon,
} from '@mui/icons-material';

interface Invoice {
  id: number;
  number: string;
  client: string;
  date: string;
  dueDate: string;
  amount: number;
  tax: number;
  total: number;
  status: 'draft' | 'sent' | 'paid' | 'overdue' | 'cancelled';
  items: InvoiceItem[];
}

interface InvoiceItem {
  id: number;
  description: string;
  quantity: number;
  unitPrice: number;
  total: number;
}

const mockInvoices: Invoice[] = [
  {
    id: 1,
    number: 'FAC-2024-001',
    client: 'Empresa ABC S.A.',
    date: '2024-01-15',
    dueDate: '2024-02-15',
    amount: 50000,
    tax: 8000,
    total: 58000,
    status: 'paid',
    items: [
      { id: 1, description: 'Consultoría IT', quantity: 40, unitPrice: 1250, total: 50000 }
    ]
  },
  {
    id: 2,
    number: 'FAC-2024-002',
    client: 'Constructora XYZ',
    date: '2024-01-20',
    dueDate: '2024-02-20',
    amount: 75000,
    tax: 12000,
    total: 87000,
    status: 'sent',
    items: [
      { id: 1, description: 'Desarrollo Software', quantity: 60, unitPrice: 1250, total: 75000 }
    ]
  },
  {
    id: 3,
    number: 'FAC-2024-003',
    client: 'Servicios Integrales López',
    date: '2024-01-25',
    dueDate: '2024-01-20',
    amount: 25000,
    tax: 4000,
    total: 29000,
    status: 'overdue',
    items: [
      { id: 1, description: 'Mantenimiento Sistemas', quantity: 20, unitPrice: 1250, total: 25000 }
    ]
  }
];

const InvoicingPage: React.FC = () => {
  const [invoices, setInvoices] = useState<Invoice[]>(mockInvoices);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');
  const [page, setPage] = useState(0);
  const [rowsPerPage, setRowsPerPage] = useState(10);
  const [openDialog, setOpenDialog] = useState(false);
  const [selectedInvoice, setSelectedInvoice] = useState<Invoice | null>(null);
  const [isEditing, setIsEditing] = useState(false);

  // Estados para nueva factura
  const [newInvoice, setNewInvoice] = useState({
    client: '',
    date: new Date().toISOString().split('T')[0],
    dueDate: '',
    items: [{ description: '', quantity: 1, unitPrice: 0 }]
  });

  const filteredInvoices = invoices.filter(invoice => {
    const matchesSearch = invoice.number.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         invoice.client.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesStatus = statusFilter === 'all' || invoice.status === statusFilter;
    return matchesSearch && matchesStatus;
  });

  const handleChangePage = (_event: unknown, newPage: number) => {
    setPage(newPage);
  };

  const handleChangeRowsPerPage = (event: React.ChangeEvent<HTMLInputElement>) => {
    setRowsPerPage(parseInt(event.target.value, 10));
    setPage(0);
  };

  const getStatusColor = (status: string) => {
    const colors = {
      draft: 'default',
      sent: 'info',
      paid: 'success',
      overdue: 'error',
      cancelled: 'warning'
    };
    return colors[status as keyof typeof colors] || 'default';
  };

  const getStatusLabel = (status: string) => {
    const labels = {
      draft: 'Borrador',
      sent: 'Enviada',
      paid: 'Pagada',
      overdue: 'Vencida',
      cancelled: 'Cancelada'
    };
    return labels[status as keyof typeof labels] || status;
  };

  const calculateTotals = () => {
    const totalAmount = invoices.reduce((sum, inv) => sum + inv.amount, 0);
    const totalTax = invoices.reduce((sum, inv) => sum + inv.tax, 0);
    const totalInvoiced = invoices.reduce((sum, inv) => sum + inv.total, 0);
    const paidAmount = invoices
      .filter(inv => inv.status === 'paid')
      .reduce((sum, inv) => sum + inv.total, 0);
    const pendingAmount = totalInvoiced - paidAmount;

    return { totalAmount, totalTax, totalInvoiced, paidAmount, pendingAmount };
  };

  const { totalAmount, totalTax, totalInvoiced, paidAmount, pendingAmount } = calculateTotals();

  const handleOpenDialog = (invoice?: Invoice) => {
    if (invoice) {
      setSelectedInvoice(invoice);
      setIsEditing(true);
    } else {
      setSelectedInvoice(null);
      setIsEditing(false);
      setNewInvoice({
        client: '',
        date: new Date().toISOString().split('T')[0],
        dueDate: '',
        items: [{ description: '', quantity: 1, unitPrice: 0 }]
      });
    }
    setOpenDialog(true);
  };

  const handleCloseDialog = () => {
    setOpenDialog(false);
    setSelectedInvoice(null);
    setIsEditing(false);
  };

  const addInvoiceItem = () => {
    setNewInvoice({
      ...newInvoice,
      items: [...newInvoice.items, { description: '', quantity: 1, unitPrice: 0 }]
    });
  };

  const updateInvoiceItem = (index: number, field: string, value: any) => {
    const updatedItems = newInvoice.items.map((item, i) => 
      i === index ? { ...item, [field]: value } : item
    );
    setNewInvoice({ ...newInvoice, items: updatedItems });
  };

  const removeInvoiceItem = (index: number) => {
    if (newInvoice.items.length > 1) {
      const updatedItems = newInvoice.items.filter((_, i) => i !== index);
      setNewInvoice({ ...newInvoice, items: updatedItems });
    }
  };

  const calculateInvoiceTotal = () => {
    const subtotal = newInvoice.items.reduce((sum, item) => 
      sum + (item.quantity * item.unitPrice), 0
    );
    const tax = subtotal * 0.16; // IVA 16%
    return { subtotal, tax, total: subtotal + tax };
  };

  const { subtotal, tax, total } = calculateInvoiceTotal();

  const handleSaveInvoice = () => {
    const invoiceNumber = `FAC-2024-${String(invoices.length + 1).padStart(3, '0')}`;
    const newInvoiceData: Invoice = {
      id: Math.max(...invoices.map(i => i.id)) + 1,
      number: invoiceNumber,
      client: newInvoice.client,
      date: newInvoice.date,
      dueDate: newInvoice.dueDate,
      amount: subtotal,
      tax: tax,
      total: total,
      status: 'draft',
      items: newInvoice.items.map((item, index) => ({
        id: index + 1,
        ...item,
        total: item.quantity * item.unitPrice
      }))
    };

    setInvoices([...invoices, newInvoiceData]);
    handleCloseDialog();
  };

  return (
    <Box>
      {/* Header */}
      <Box sx={{ display: 'flex', alignItems: 'center', mb: 3 }}>
        <InvoiceIcon sx={{ mr: 2, fontSize: 32 }} />
        <Typography variant="h4" component="h1">
          Sistema de Facturación
        </Typography>
      </Box>

      {/* Resumen financiero */}
      <Stack direction={{ xs: 'column', md: 'row' }} spacing={2} sx={{ mb: 3 }}>
        <Card sx={{ flex: 1 }}>
          <CardContent sx={{ textAlign: 'center' }}>
            <MoneyIcon color="primary" sx={{ fontSize: 40, mb: 1 }} />
            <Typography variant="h6" color="primary">
              ${totalInvoiced.toLocaleString()}
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Total Facturado
            </Typography>
          </CardContent>
        </Card>
        <Card sx={{ flex: 1 }}>
          <CardContent sx={{ textAlign: 'center' }}>
            <MoneyIcon color="success" sx={{ fontSize: 40, mb: 1 }} />
            <Typography variant="h6" color="success.main">
              ${paidAmount.toLocaleString()}
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Total Cobrado
            </Typography>
          </CardContent>
        </Card>
        <Card sx={{ flex: 1 }}>
          <CardContent sx={{ textAlign: 'center' }}>
            <MoneyIcon color="error" sx={{ fontSize: 40, mb: 1 }} />
            <Typography variant="h6" color="error.main">
              ${pendingAmount.toLocaleString()}
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Pendiente de Cobro
            </Typography>
          </CardContent>
        </Card>
        <Card sx={{ flex: 1 }}>
          <CardContent sx={{ textAlign: 'center' }}>
            <MoneyIcon color="info" sx={{ fontSize: 40, mb: 1 }} />
            <Typography variant="h6" color="info.main">
              ${totalTax.toLocaleString()}
            </Typography>
            <Typography variant="body2" color="text.secondary">
              IVA Total
            </Typography>
          </CardContent>
        </Card>
      </Stack>

      {/* Filtros y búsqueda */}
      <Card sx={{ mb: 3 }}>
        <CardContent>
          <Stack direction={{ xs: 'column', md: 'row' }} spacing={2} alignItems="center">
            <TextField
              fullWidth
              placeholder="Buscar facturas..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              InputProps={{
                startAdornment: <SearchIcon sx={{ mr: 1, color: 'text.secondary' }} />
              }}
            />
            <FormControl sx={{ minWidth: 150 }}>
              <InputLabel>Estado</InputLabel>
              <Select
                value={statusFilter}
                label="Estado"
                onChange={(e) => setStatusFilter(e.target.value)}
              >
                <MenuItem value="all">Todos</MenuItem>
                <MenuItem value="draft">Borrador</MenuItem>
                <MenuItem value="sent">Enviada</MenuItem>
                <MenuItem value="paid">Pagada</MenuItem>
                <MenuItem value="overdue">Vencida</MenuItem>
                <MenuItem value="cancelled">Cancelada</MenuItem>
              </Select>
            </FormControl>
            <Button
              variant="contained"
              startIcon={<AddIcon />}
              onClick={() => handleOpenDialog()}
            >
              Nueva Factura
            </Button>
          </Stack>
        </CardContent>
      </Card>

      {/* Tabla de facturas */}
      <Card>
        <TableContainer>
          <Table>
            <TableHead>
              <TableRow>
                <TableCell>Número</TableCell>
                <TableCell>Cliente</TableCell>
                <TableCell>Fecha</TableCell>
                <TableCell>Vencimiento</TableCell>
                <TableCell>Subtotal</TableCell>
                <TableCell>IVA</TableCell>
                <TableCell>Total</TableCell>
                <TableCell>Estado</TableCell>
                <TableCell align="center">Acciones</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {filteredInvoices
                .slice(page * rowsPerPage, page * rowsPerPage + rowsPerPage)
                .map((invoice) => (
                  <TableRow key={invoice.id} hover>
                    <TableCell>
                      <Typography variant="subtitle2">{invoice.number}</Typography>
                    </TableCell>
                    <TableCell>{invoice.client}</TableCell>
                    <TableCell>{invoice.date}</TableCell>
                    <TableCell>{invoice.dueDate}</TableCell>
                    <TableCell>${invoice.amount.toLocaleString()}</TableCell>
                    <TableCell>${invoice.tax.toLocaleString()}</TableCell>
                    <TableCell>
                      <Typography variant="subtitle2" color="primary">
                        ${invoice.total.toLocaleString()}
                      </Typography>
                    </TableCell>
                    <TableCell>
                      <Chip 
                        label={getStatusLabel(invoice.status)}
                        color={getStatusColor(invoice.status) as any}
                        size="small"
                      />
                    </TableCell>
                    <TableCell align="center">
                      <IconButton size="small">
                        <ViewIcon />
                      </IconButton>
                      <IconButton
                        size="small"
                        onClick={() => handleOpenDialog(invoice)}
                      >
                        <EditIcon />
                      </IconButton>
                      <IconButton size="small" color="primary">
                        <DownloadIcon />
                      </IconButton>
                    </TableCell>
                  </TableRow>
                ))}
            </TableBody>
          </Table>
        </TableContainer>
        <TablePagination
          component="div"
          count={filteredInvoices.length}
          page={page}
          onPageChange={handleChangePage}
          rowsPerPage={rowsPerPage}
          onRowsPerPageChange={handleChangeRowsPerPage}
          rowsPerPageOptions={[5, 10, 25]}
        />
      </Card>

      {/* Dialog para nueva factura */}
      <Dialog open={openDialog} onClose={handleCloseDialog} maxWidth="lg" fullWidth>
        <DialogTitle>
          {isEditing ? 'Editar Factura' : 'Nueva Factura'}
        </DialogTitle>
        <DialogContent>
          <Stack spacing={3} sx={{ mt: 1 }}>
            {/* Datos del cliente */}
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>Datos del Cliente</Typography>
                <Stack direction={{ xs: 'column', md: 'row' }} spacing={2}>
                  <TextField
                    fullWidth
                    label="Cliente"
                    value={newInvoice.client}
                    onChange={(e) => setNewInvoice({ ...newInvoice, client: e.target.value })}
                    required
                  />
                  <TextField
                    label="Fecha"
                    type="date"
                    value={newInvoice.date}
                    onChange={(e) => setNewInvoice({ ...newInvoice, date: e.target.value })}
                    InputLabelProps={{ shrink: true }}
                    required
                  />
                  <TextField
                    label="Vencimiento"
                    type="date"
                    value={newInvoice.dueDate}
                    onChange={(e) => setNewInvoice({ ...newInvoice, dueDate: e.target.value })}
                    InputLabelProps={{ shrink: true }}
                    required
                  />
                </Stack>
              </CardContent>
            </Card>

            {/* Items de la factura */}
            <Card>
              <CardContent>
                <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
                  <Typography variant="h6">Conceptos</Typography>
                  <Button startIcon={<AddIcon />} onClick={addInvoiceItem}>
                    Agregar Concepto
                  </Button>
                </Box>
                
                {newInvoice.items.map((item, index) => (
                  <Box key={index} sx={{ mb: 2, p: 2, border: '1px solid #e0e0e0', borderRadius: 1 }}>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={2} alignItems="center">
                      <TextField
                        fullWidth
                        label="Descripción"
                        value={item.description}
                        onChange={(e) => updateInvoiceItem(index, 'description', e.target.value)}
                        required
                      />
                      <TextField
                        label="Cantidad"
                        type="number"
                        value={item.quantity}
                        onChange={(e) => updateInvoiceItem(index, 'quantity', parseInt(e.target.value))}
                        sx={{ minWidth: 120 }}
                        required
                      />
                      <TextField
                        label="Precio Unitario"
                        type="number"
                        value={item.unitPrice}
                        onChange={(e) => updateInvoiceItem(index, 'unitPrice', parseFloat(e.target.value))}
                        sx={{ minWidth: 150 }}
                        required
                      />
                      <Typography variant="subtitle1" sx={{ minWidth: 120 }}>
                        ${(item.quantity * item.unitPrice).toLocaleString()}
                      </Typography>
                      {newInvoice.items.length > 1 && (
                        <IconButton 
                          color="error" 
                          onClick={() => removeInvoiceItem(index)}
                        >
                          <DeleteIcon />
                        </IconButton>
                      )}
                    </Stack>
                  </Box>
                ))}

                <Divider sx={{ my: 2 }} />
                
                {/* Totales */}
                <Stack spacing={1} alignItems="flex-end">
                  <Typography variant="body1">
                    Subtotal: ${subtotal.toLocaleString()}
                  </Typography>
                  <Typography variant="body1">
                    IVA (16%): ${tax.toLocaleString()}
                  </Typography>
                  <Typography variant="h6" color="primary">
                    Total: ${total.toLocaleString()}
                  </Typography>
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </DialogContent>
        <DialogActions>
          <Button onClick={handleCloseDialog}>Cancelar</Button>
          <Button 
            onClick={handleSaveInvoice} 
            variant="contained"
            disabled={!newInvoice.client || !newInvoice.dueDate || newInvoice.items.some(item => !item.description)}
          >
            {isEditing ? 'Actualizar' : 'Crear Factura'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default InvoicingPage;
