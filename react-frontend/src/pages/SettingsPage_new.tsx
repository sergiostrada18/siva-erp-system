// ============================================================================
// SIVA ERP - PÁGINA DE CONFIGURACIÓN DEL SISTEMA
// ============================================================================

import React, { useState } from 'react';
import {
  Box,
  Typography,
  Tabs,
  Tab,
  Card,
  CardContent,
  TextField,
  Button,
  Switch,
  FormControlLabel,
  Select,
  MenuItem,
  FormControl,
  InputLabel,
  Divider,
  Alert,
  Stack,
} from '@mui/material';
import {
  Settings as SettingsIcon,
  Business as BusinessIcon,
  Notifications as NotificationsIcon,
  Security as SecurityIcon,
  Backup as BackupIcon,
  Language as LanguageIcon,
} from '@mui/icons-material';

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
      id={`settings-tabpanel-${index}`}
      aria-labelledby={`settings-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ p: 3 }}>{children}</Box>}
    </div>
  );
}

const SettingsPage: React.FC = () => {
  const [tabValue, setTabValue] = useState(0);
  
  // Estados para configuración de empresa
  const [companySettings, setCompanySettings] = useState({
    name: 'SIVA ERP',
    rfc: 'SIV240101ABC',
    address: 'Av. Principal 123',
    phone: '+52 555 123 4567',
    email: 'contacto@sivaerp.com',
    website: 'https://sivaerp.com'
  });

  // Estados para notificaciones
  const [notificationSettings, setNotificationSettings] = useState({
    emailEnabled: true,
    pushEnabled: true,
    smsEnabled: false,
    frequency: 'daily'
  });

  // Estados para seguridad
  const [securitySettings, setSecuritySettings] = useState({
    passwordPolicy: true,
    twoFactorAuth: false,
    sessionTimeout: 30,
    loginAttempts: 3
  });

  // Estados para respaldo
  const [backupSettings, setBackupSettings] = useState({
    autoBackup: true,
    frequency: 'daily',
    retentionDays: 30
  });

  // Estados para localización
  const [localizationSettings, setLocalizationSettings] = useState({
    language: 'es',
    currency: 'MXN',
    timezone: 'America/Mexico_City',
    dateFormat: 'DD/MM/YYYY'
  });

  const handleTabChange = (_event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const handleSave = () => {
    // Aquí implementar la lógica de guardado
    console.log('Guardando configuración...');
  };

  return (
    <Box>
      <Box sx={{ display: 'flex', alignItems: 'center', mb: 3 }}>
        <SettingsIcon sx={{ mr: 2, fontSize: 32 }} />
        <Typography variant="h4" component="h1">
          Configuración del Sistema
        </Typography>
      </Box>

      <Card>
        <Box sx={{ borderBottom: 1, borderColor: 'divider' }}>
          <Tabs value={tabValue} onChange={handleTabChange}>
            <Tab
              label="Empresa"
              icon={<BusinessIcon />}
              iconPosition="start"
            />
            <Tab
              label="Notificaciones"
              icon={<NotificationsIcon />}
              iconPosition="start"
            />
            <Tab
              label="Seguridad"
              icon={<SecurityIcon />}
              iconPosition="start"
            />
            <Tab
              label="Localización"
              icon={<LanguageIcon />}
              iconPosition="start"
            />
            <Tab
              label="Respaldo"
              icon={<BackupIcon />}
              iconPosition="start"
            />
          </Tabs>
        </Box>

        <TabPanel value={tabValue} index={0}>
          <Typography variant="h6" gutterBottom>
            Información de la Empresa
          </Typography>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2}>
                  <TextField
                    fullWidth
                    required
                    label="Nombre de la Empresa"
                    value={companySettings.name}
                    onChange={(e) => setCompanySettings({ ...companySettings, name: e.target.value })}
                  />
                  <TextField
                    fullWidth
                    required
                    label="RFC"
                    value={companySettings.rfc}
                    onChange={(e) => setCompanySettings({ ...companySettings, rfc: e.target.value })}
                  />
                  <TextField
                    fullWidth
                    label="Dirección"
                    value={companySettings.address}
                    onChange={(e) => setCompanySettings({ ...companySettings, address: e.target.value })}
                  />
                  <TextField
                    fullWidth
                    label="Teléfono"
                    value={companySettings.phone}
                    onChange={(e) => setCompanySettings({ ...companySettings, phone: e.target.value })}
                  />
                  <TextField
                    fullWidth
                    label="Email"
                    type="email"
                    value={companySettings.email}
                    onChange={(e) => setCompanySettings({ ...companySettings, email: e.target.value })}
                  />
                  <TextField
                    fullWidth
                    label="Sitio Web"
                    value={companySettings.website}
                    onChange={(e) => setCompanySettings({ ...companySettings, website: e.target.value })}
                  />
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </TabPanel>

        <TabPanel value={tabValue} index={1}>
          <Typography variant="h6" gutterBottom>
            Configuración de Notificaciones
          </Typography>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2}>
                  <FormControlLabel
                    control={
                      <Switch
                        checked={notificationSettings.emailEnabled}
                        onChange={(e) => setNotificationSettings({ 
                          ...notificationSettings, 
                          emailEnabled: e.target.checked 
                        })}
                      />
                    }
                    label="Notificaciones por Email"
                  />
                  <FormControlLabel
                    control={
                      <Switch
                        checked={notificationSettings.pushEnabled}
                        onChange={(e) => setNotificationSettings({ 
                          ...notificationSettings, 
                          pushEnabled: e.target.checked 
                        })}
                      />
                    }
                    label="Notificaciones Push"
                  />
                  <FormControlLabel
                    control={
                      <Switch
                        checked={notificationSettings.smsEnabled}
                        onChange={(e) => setNotificationSettings({ 
                          ...notificationSettings, 
                          smsEnabled: e.target.checked 
                        })}
                      />
                    }
                    label="Notificaciones SMS"
                  />
                  <FormControl fullWidth>
                    <InputLabel>Frecuencia</InputLabel>
                    <Select
                      value={notificationSettings.frequency}
                      label="Frecuencia"
                      onChange={(e) => setNotificationSettings({ 
                        ...notificationSettings, 
                        frequency: e.target.value 
                      })}
                    >
                      <MenuItem value="realtime">Tiempo Real</MenuItem>
                      <MenuItem value="hourly">Cada Hora</MenuItem>
                      <MenuItem value="daily">Diario</MenuItem>
                      <MenuItem value="weekly">Semanal</MenuItem>
                    </Select>
                  </FormControl>
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </TabPanel>

        <TabPanel value={tabValue} index={2}>
          <Typography variant="h6" gutterBottom>
            Configuración de Seguridad
          </Typography>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2}>
                  <FormControlLabel
                    control={
                      <Switch
                        checked={securitySettings.passwordPolicy}
                        onChange={(e) => setSecuritySettings({ 
                          ...securitySettings, 
                          passwordPolicy: e.target.checked 
                        })}
                      />
                    }
                    label="Política de Contraseñas Estricta"
                  />
                  <FormControlLabel
                    control={
                      <Switch
                        checked={securitySettings.twoFactorAuth}
                        onChange={(e) => setSecuritySettings({ 
                          ...securitySettings, 
                          twoFactorAuth: e.target.checked 
                        })}
                      />
                    }
                    label="Autenticación de Dos Factores"
                  />
                  <TextField
                    fullWidth
                    type="number"
                    label="Tiempo de Sesión (minutos)"
                    value={securitySettings.sessionTimeout}
                    onChange={(e) => setSecuritySettings({ 
                      ...securitySettings, 
                      sessionTimeout: parseInt(e.target.value) 
                    })}
                  />
                  <TextField
                    fullWidth
                    type="number"
                    label="Intentos de Login Máximos"
                    value={securitySettings.loginAttempts}
                    onChange={(e) => setSecuritySettings({ 
                      ...securitySettings, 
                      loginAttempts: parseInt(e.target.value) 
                    })}
                  />
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </TabPanel>

        <TabPanel value={tabValue} index={3}>
          <Typography variant="h6" gutterBottom>
            Configuración de Localización
          </Typography>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2}>
                  <FormControl fullWidth>
                    <InputLabel>Idioma</InputLabel>
                    <Select
                      value={localizationSettings.language}
                      label="Idioma"
                      onChange={(e) => setLocalizationSettings({ 
                        ...localizationSettings, 
                        language: e.target.value 
                      })}
                    >
                      <MenuItem value="es">Español</MenuItem>
                      <MenuItem value="en">English</MenuItem>
                    </Select>
                  </FormControl>
                  <FormControl fullWidth>
                    <InputLabel>Moneda</InputLabel>
                    <Select
                      value={localizationSettings.currency}
                      label="Moneda"
                      onChange={(e) => setLocalizationSettings({ 
                        ...localizationSettings, 
                        currency: e.target.value 
                      })}
                    >
                      <MenuItem value="MXN">Peso Mexicano (MXN)</MenuItem>
                      <MenuItem value="USD">Dólar Americano (USD)</MenuItem>
                      <MenuItem value="EUR">Euro (EUR)</MenuItem>
                    </Select>
                  </FormControl>
                  <FormControl fullWidth>
                    <InputLabel>Zona Horaria</InputLabel>
                    <Select
                      value={localizationSettings.timezone}
                      label="Zona Horaria"
                      onChange={(e) => setLocalizationSettings({ 
                        ...localizationSettings, 
                        timezone: e.target.value 
                      })}
                    >
                      <MenuItem value="America/Mexico_City">México (GMT-6)</MenuItem>
                      <MenuItem value="America/New_York">Nueva York (GMT-5)</MenuItem>
                      <MenuItem value="Europe/Madrid">Madrid (GMT+1)</MenuItem>
                    </Select>
                  </FormControl>
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </TabPanel>

        <TabPanel value={tabValue} index={4}>
          <Typography variant="h6" gutterBottom>
            Configuración de Respaldo
          </Typography>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2}>
                  <FormControlLabel
                    control={
                      <Switch
                        checked={backupSettings.autoBackup}
                        onChange={(e) => setBackupSettings({ 
                          ...backupSettings, 
                          autoBackup: e.target.checked 
                        })}
                      />
                    }
                    label="Respaldo Automático"
                  />
                  <FormControl fullWidth>
                    <InputLabel>Frecuencia de Respaldo</InputLabel>
                    <Select
                      value={backupSettings.frequency}
                      label="Frecuencia de Respaldo"
                      onChange={(e) => setBackupSettings({ 
                        ...backupSettings, 
                        frequency: e.target.value 
                      })}
                    >
                      <MenuItem value="daily">Diario</MenuItem>
                      <MenuItem value="weekly">Semanal</MenuItem>
                      <MenuItem value="monthly">Mensual</MenuItem>
                    </Select>
                  </FormControl>
                  <TextField
                    fullWidth
                    type="number"
                    label="Días de Retención"
                    value={backupSettings.retentionDays}
                    onChange={(e) => setBackupSettings({ 
                      ...backupSettings, 
                      retentionDays: parseInt(e.target.value) 
                    })}
                  />
                  <Stack direction="row" spacing={2}>
                    <Button variant="outlined" color="secondary">
                      Crear Respaldo Manual
                    </Button>
                    <Button variant="outlined" color="primary">
                      Restaurar desde Respaldo
                    </Button>
                  </Stack>
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </TabPanel>

        <Divider sx={{ my: 3 }} />
        
        <Box sx={{ p: 3 }}>
          <Alert severity="info" sx={{ mb: 2 }}>
            Los cambios se guardarán automáticamente al aplicarlos.
          </Alert>
          <Stack direction="row" spacing={2} justifyContent="flex-end">
            <Button variant="outlined">
              Restablecer
            </Button>
            <Button variant="contained" onClick={handleSave}>
              Guardar Cambios
            </Button>
          </Stack>
        </Box>
      </Card>
    </Box>
  );
};

export default SettingsPage;
