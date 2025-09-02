// Archivo temporal para los permisos de izaje
// Este archivo será integrado al sistema de permisos principal

enum LiftingPermission {
  viewLifting,
  createLiftingCalculations,
  createLiftingPlans,
  approveLiftingPlans,
  manageLiftingEquipment,
  viewLiftingReports,
}

class LiftingPermissionHelper {
  static bool hasLiftingPermission(List<String> userPermissions, LiftingPermission permission) {
    // Mapeo temporal de permisos
    const permissionMap = {
      LiftingPermission.viewLifting: 'view_lifting',
      LiftingPermission.createLiftingCalculations: 'create_lifting_calculations',
      LiftingPermission.createLiftingPlans: 'create_lifting_plans',
      LiftingPermission.approveLiftingPlans: 'approve_lifting_plans',
      LiftingPermission.manageLiftingEquipment: 'manage_lifting_equipment',
      LiftingPermission.viewLiftingReports: 'view_lifting_reports',
    };
    
    return userPermissions.contains(permissionMap[permission]);
  }
  
  static bool hasAnyLiftingPermission(List<String> userPermissions) {
    return hasLiftingPermission(userPermissions, LiftingPermission.viewLifting) ||
           hasLiftingPermission(userPermissions, LiftingPermission.createLiftingCalculations) ||
           hasLiftingPermission(userPermissions, LiftingPermission.manageLiftingEquipment);
  }
}
