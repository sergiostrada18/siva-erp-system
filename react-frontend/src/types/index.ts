// ============================================================================
// SIVA ERP - TIPOS PRINCIPALES
// ============================================================================

export interface User {
  id: string;
  email: string;
  name: string;
  role: UserRole;
  permissions: Permission[];
  isActive: boolean;
  createdAt: string;
  lastLogin?: string;
}

export interface UserRole {
  id: string;
  name: string;
  description: string;
  permissions: Permission[];
}

export interface Permission {
  id: string;
  name: string;
  resource: string;
  action: string; // 'create', 'read', 'update', 'delete', 'assign', 'export', 'audit'
}

// ============================================================================
// EMPLEADOS Y RECURSOS HUMANOS
// ============================================================================

export interface Employee {
  id: string;
  employeeCode: string;
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  position: string;
  department: string;
  hireDate: string;
  salary: number;
  isActive: boolean;
  photoUrl?: string;
  documents: EmployeeDocument[];
  custodyAssets: CustodyAssignment[];
  attendanceRecords: AttendanceRecord[];
}

export interface EmployeeDocument {
  id: string;
  employeeId: string;
  fileName: string;
  fileType: string;
  fileSize: number;
  category: DocumentCategory;
  uploadDate: string;
  url: string;
}

export type DocumentCategory = 
  | 'identification'
  | 'contract'
  | 'medical'
  | 'training'
  | 'performance'
  | 'other';

export interface AttendanceRecord {
  id: string;
  employeeId: string;
  date: string;
  checkIn: string;
  checkOut?: string;
  breakStart?: string;
  breakEnd?: string;
  totalHours: number;
  overtime: number;
  status: 'present' | 'absent' | 'late' | 'holiday' | 'sick';
}

// ============================================================================
// ACTIVOS E INVENTARIO
// ============================================================================

export interface Asset {
  id: string;
  assetCode: string;
  name: string;
  description: string;
  category: AssetCategory;
  type: AssetType;
  brand: string;
  model: string;
  serialNumber: string;
  purchaseDate: string;
  purchaseCost: number;
  currentValue: number;
  supplier: Supplier;
  location: string;
  status: AssetStatus;
  condition: AssetCondition;
  isAvailableForCustody: boolean;
  custodyHistory: CustodyAssignment[];
  maintenanceRecords: MaintenanceRecord[];
  photos: AssetPhoto[];
}

export type AssetCategory = 
  | 'tools'
  | 'equipment'
  | 'vehicles'
  | 'electronics'
  | 'furniture'
  | 'consumables'
  | 'safety'
  | 'it_equipment';

export type AssetType = 
  | 'assignable'
  | 'consumable'
  | 'shared';

export type AssetStatus = 
  | 'available'
  | 'assigned'
  | 'maintenance'
  | 'damaged'
  | 'retired'
  | 'lost';

export type AssetCondition = 
  | 'new'
  | 'excellent'
  | 'good'
  | 'fair'
  | 'poor'
  | 'damaged';

export interface AssetPhoto {
  id: string;
  assetId: string;
  fileName: string;
  url: string;
  uploadDate: string;
  description?: string;
}

// ============================================================================
// SISTEMA DE RESGUARDOS (CUSTODY)
// ============================================================================

export interface CustodyAssignment {
  id: string;
  assetId: string;
  employeeId: string;
  assignedDate: string;
  returnDate?: string;
  expectedReturnDate?: string;
  status: CustodyStatus;
  condition: AssetCondition;
  returnCondition?: AssetCondition;
  notes: string;
  assignedBy: string;
  receivedBy?: string;
  documents: CustodyDocument[];
  history: CustodyHistoryEntry[];
}

export type CustodyStatus = 
  | 'active'
  | 'returned'
  | 'overdue'
  | 'damaged'
  | 'lost';

export interface CustodyDocument {
  id: string;
  custodyId: string;
  fileName: string;
  fileType: string;
  url: string;
  uploadDate: string;
  description?: string;
}

export interface CustodyHistoryEntry {
  id: string;
  custodyId: string;
  action: CustodyAction;
  date: string;
  userId: string;
  userName: string;
  details: string;
  previousCondition?: AssetCondition;
  newCondition?: AssetCondition;
}

export type CustodyAction = 
  | 'assigned'
  | 'returned'
  | 'condition_updated'
  | 'extended'
  | 'notes_updated';

// ============================================================================
// COMPRAS Y PROVEEDORES
// ============================================================================

export interface Supplier {
  id: string;
  name: string;
  contactPerson: string;
  email: string;
  phone: string;
  address: string;
  category: string;
  rating: number; // 1-5 stars
  isActive: boolean;
  registrationDate: string;
  taxId: string;
  paymentTerms: string;
  notes: string;
}

export interface Requisition {
  id: string;
  requisitionNumber: string;
  requesterId: string;
  requesterName: string;
  department: string;
  requestDate: string;
  requiredDate: string;
  priority: RequisitionPriority;
  status: RequisitionStatus;
  estimatedCost: number;
  actualCost?: number;
  supplierId?: string;
  approvedBy?: string;
  approvalDate?: string;
  items: RequisitionItem[];
  notes: string;
}

export type RequisitionPriority = 'low' | 'medium' | 'high' | 'urgent';

export type RequisitionStatus = 
  | 'draft'
  | 'submitted'
  | 'approved'
  | 'rejected'
  | 'ordered'
  | 'received'
  | 'completed';

export interface RequisitionItem {
  id: string;
  requisitionId: string;
  description: string;
  quantity: number;
  estimatedUnitCost: number;
  actualUnitCost?: number;
  supplierId?: string;
  specifications?: string;
}

// ============================================================================
// LOGÍSTICA Y MANTENIMIENTO
// ============================================================================

export interface LogisticsAsset {
  id: string;
  assetCode: string;
  name: string;
  type: LogisticsAssetType;
  brand: string;
  model: string;
  year: number;
  licensePlate?: string;
  vin?: string;
  engineNumber?: string;
  fuelType: FuelType;
  currentMileage: number;
  location: string;
  status: LogisticsAssetStatus;
  assignedTo?: string;
  lastMaintenanceDate?: string;
  nextMaintenanceDate?: string;
  insuranceExpiry?: string;
  documents: LogisticsDocument[];
  maintenanceHistory: MaintenanceRecord[];
  fuelRecords: FuelRecord[];
}

export type LogisticsAssetType = 
  | 'vehicle'
  | 'boat'
  | 'air_conditioner'
  | 'welding_machine'
  | 'generator'
  | 'compressor'
  | 'crane';

export type FuelType = 'gasoline' | 'diesel' | 'electric' | 'hybrid' | 'gas';

export type LogisticsAssetStatus = 
  | 'active'
  | 'maintenance'
  | 'out_of_service'
  | 'retired';

export interface MaintenanceRecord {
  id: string;
  assetId: string;
  type: MaintenanceType;
  description: string;
  scheduledDate: string;
  completedDate?: string;
  technicianId: string;
  technicianName: string;
  cost: number;
  status: MaintenanceStatus;
  notes: string;
  partsUsed: string[];
  nextMaintenanceDate?: string;
}

export type MaintenanceType = 'preventive' | 'corrective' | 'emergency';

export type MaintenanceStatus = 
  | 'scheduled'
  | 'in_progress'
  | 'completed'
  | 'cancelled';

export interface FuelRecord {
  id: string;
  assetId: string;
  date: string;
  liters: number;
  costPerLiter: number;
  totalCost: number;
  mileage: number;
  efficiency?: number; // km/L
  gasStationName: string;
  receiptNumber?: string;
  addedBy: string;
}

export interface LogisticsDocument {
  id: string;
  assetId: string;
  type: DocumentType;
  fileName: string;
  fileUrl: string;
  expiryDate?: string;
  uploadDate: string;
  isActive: boolean;
}

export type DocumentType = 
  | 'registration'
  | 'insurance'
  | 'inspection'
  | 'permit'
  | 'manual'
  | 'warranty';

// ============================================================================
// CONSTRUCCIÓN Y OBRAS
// ============================================================================

export interface Project {
  id: string;
  code: string; // Added for compatibility
  projectCode: string;
  name: string;
  description: string;
  clientName: string;
  managerId: string; // Added for compatibility
  startDate: string;
  endDate: string; // Added for compatibility
  expectedEndDate: string;
  actualEndDate?: string;
  status: ProjectStatus;
  priority: string; // Added for compatibility
  category: string; // Added for compatibility
  budget: number;
  actualCost: number;
  progress: number; // 0-100%
  location: string;
  projectManager: string;
  notes?: string; // Added for compatibility
  teamMembers: string[]; // Added for compatibility
  isActive: boolean; // Added for compatibility
  createdAt: string; // Added for compatibility
  updatedAt: string; // Added for compatibility
  activities: ProjectActivity[];
  materials: ProjectMaterial[];
  processes: ProjectProcess[];
  hseRecords: HSERecord[];
}

export type ProjectStatus = 
  | 'planning'
  | 'active'
  | 'on_hold'
  | 'completed'
  | 'cancelled'
  | 'Planificación' // Spanish compatibility
  | 'En Progreso'   // Spanish compatibility
  | 'Completado';   // Spanish compatibility

// ProjectTask interface for compatibility
export interface ProjectTask {
  id: string;
  projectId: string;
  name: string;
  description: string;
  assignedTo: string;
  dueDate: string;
  priority: string;
  estimatedHours: number;
  actualHours?: number;
  progress: number;
  status: string;
  notes?: string;
  createdAt: string;
  updatedAt: string;
}

export interface ProjectActivity {
  id: string;
  projectId: string;
  name: string;
  description: string;
  startDate: string;
  endDate: string;
  progress: number;
  status: ActivityStatus;
  responsibleId: string;
  dependencies: string[];
  estimatedHours: number;
  actualHours: number;
}

export type ActivityStatus = 
  | 'not_started'
  | 'in_progress'
  | 'completed'
  | 'delayed'
  | 'blocked';

export interface ProjectMaterial {
  id: string;
  projectId: string;
  materialName: string;
  quantity: number;
  unit: string;
  unitPrice: number;
  totalCost: number;
  supplierId: string;
  deliveryDate?: string;
  status: MaterialStatus;
}

export type MaterialStatus = 
  | 'ordered'
  | 'delivered'
  | 'in_use'
  | 'completed';

export interface ProjectProcess {
  id: string;
  projectId: string;
  processName: string;
  description: string;
  supervisorId: string;
  startDate: string;
  endDate?: string;
  status: ProcessStatus;
  qualityChecks: QualityCheck[];
}

export type ProcessStatus = 
  | 'pending'
  | 'in_progress'
  | 'completed'
  | 'failed';

export interface QualityCheck {
  id: string;
  processId: string;
  checkDate: string;
  checkerId: string;
  checkerName: string;
  passed: boolean;
  notes: string;
  photos: string[];
}

// ============================================================================
// HSE (HEALTH, SAFETY & ENVIRONMENT)
// ============================================================================

export interface HSERecord {
  id: string;
  projectId?: string;
  type: HSERecordType;
  date: string;
  reporterId: string;
  reporterName: string;
  description: string;
  severity: HSESeverity;
  status: HSEStatus;
  correctedActions: string;
  responsibleId?: string;
  dueDate?: string;
  completionDate?: string;
  photos: string[];
}

export type HSERecordType = 
  | 'incident'
  | 'near_miss'
  | 'safety_observation'
  | 'environmental_issue'
  | 'training_record';

export type HSESeverity = 
  | 'low'
  | 'medium'
  | 'high'
  | 'critical';

export type HSEStatus = 
  | 'open'
  | 'investigating'
  | 'corrective_action'
  | 'closed';

// ============================================================================
// GESTIÓN DE TAREAS
// ============================================================================

export interface Task {
  id: string;
  title: string;
  description: string;
  assignedTo: string;
  assignedBy: string;
  projectId?: string;
  activityId?: string;
  priority: TaskPriority;
  status: TaskStatus;
  dueDate: string;
  createdDate: string;
  completedDate?: string;
  estimatedHours: number;
  actualHours?: number;
  tags: string[];
  attachments: TaskAttachment[];
  comments: TaskComment[];
}

export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';

export type TaskStatus = 
  | 'pending'
  | 'in_progress'
  | 'under_review'
  | 'completed'
  | 'cancelled';

export interface TaskAttachment {
  id: string;
  taskId: string;
  fileName: string;
  fileUrl: string;
  uploadDate: string;
  uploadedBy: string;
}

export interface TaskComment {
  id: string;
  taskId: string;
  content: string;
  authorId: string;
  authorName: string;
  createdDate: string;
}

// ============================================================================
// IT MANAGEMENT
// ============================================================================

export interface ITAsset {
  id: string;
  assetTag: string;
  name: string;
  type: ITAssetType;
  brand: string;
  model: string;
  serialNumber: string;
  specifications: Record<string, string>;
  purchaseDate: string;
  warrantyExpiry?: string;
  assignedTo?: string;
  location: string;
  status: ITAssetStatus;
  condition: AssetCondition;
  lastMaintenanceDate?: string;
  nextMaintenanceDate?: string;
}

export type ITAssetType = 
  | 'laptop'
  | 'desktop'
  | 'server'
  | 'printer'
  | 'monitor'
  | 'phone'
  | 'tablet'
  | 'network_equipment'
  | 'software_license';

export type ITAssetStatus = 
  | 'active'
  | 'maintenance'
  | 'retired'
  | 'disposed';

export interface ITTicket {
  id: string;
  ticketNumber: string;
  title: string;
  description: string;
  requesterId: string;
  requesterName: string;
  assignedTo?: string;
  category: ITTicketCategory;
  priority: TicketPriority;
  status: TicketStatus;
  createdDate: string;
  resolvedDate?: string;
  resolution?: string;
  assetId?: string;
  comments: TicketComment[];
}

export type ITTicketCategory = 
  | 'hardware'
  | 'software'
  | 'network'
  | 'access'
  | 'training'
  | 'other';

export type TicketPriority = 'low' | 'medium' | 'high' | 'critical';

export type TicketStatus = 
  | 'open'
  | 'assigned'
  | 'in_progress'
  | 'resolved'
  | 'closed'
  | 'cancelled';

export interface TicketComment {
  id: string;
  ticketId: string;
  content: string;
  authorId: string;
  authorName: string;
  createdDate: string;
  isInternal: boolean;
}

// ============================================================================
// AUDITORÍA Y LOGS
// ============================================================================

export interface AuditLog {
  id: string;
  userId: string;
  userName: string;
  action: AuditAction;
  resource: string;
  resourceId: string;
  timestamp: string;
  ipAddress: string;
  userAgent: string;
  details: Record<string, any>;
  changes?: {
    before: Record<string, any>;
    after: Record<string, any>;
  };
}

export type AuditAction = 
  | 'CREATE'
  | 'READ'
  | 'UPDATE'
  | 'DELETE'
  | 'LOGIN'
  | 'LOGOUT'
  | 'ASSIGN'
  | 'UNASSIGN'
  | 'APPROVE'
  | 'REJECT'
  | 'EXPORT';

// ============================================================================
// API RESPONSES
// ============================================================================

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
  errors?: string[];
}

export interface PaginatedResponse<T> {
  items: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

export interface ApiError {
  message: string;
  code: string;
  details?: Record<string, any>;
}

// ============================================================================
// FILTROS Y BÚSQUEDAS
// ============================================================================

export interface SearchFilter {
  field: string;
  operator: FilterOperator;
  value: any;
}

export type FilterOperator = 
  | 'equals'
  | 'contains'
  | 'startsWith'
  | 'endsWith'
  | 'greaterThan'
  | 'lessThan'
  | 'between'
  | 'in'
  | 'isNull'
  | 'isNotNull';

export interface SortOption {
  field: string;
  direction: 'asc' | 'desc';
}

export interface QueryParams {
  page?: number;
  limit?: number;
  search?: string;
  filters?: SearchFilter[];
  sort?: SortOption[];
}

// ============================================================================
// DASHBOARD Y ESTADÍSTICAS
// ============================================================================

export interface DashboardStats {
  employees: {
    total: number;
    active: number;
    onLeave: number;
  };
  assets: {
    total: number;
    available: number;
    assigned: number;
    maintenance: number;
  };
  custody: {
    active: number;
    overdue: number;
    returned: number;
  };
  projects: {
    active: number;
    completed: number;
    delayed: number;
  };
  tickets: {
    open: number;
    inProgress: number;
    resolved: number;
  };
  requisitions: {
    pending: number;
    approved: number;
    completed: number;
  };
}

export interface ChartData {
  labels: string[];
  datasets: {
    label: string;
    data: number[];
    backgroundColor?: string[];
    borderColor?: string[];
  }[];
}
