#!/bin/bash

# Script para corregir todos los errores de Grid y imports

echo "Corrigiendo errores de imports..."

# Corregir imports en SuppliersPage
sed -i "s|'../../stores/authStore'|'../stores/authStore'|g" ./src/pages/SuppliersPage.tsx
sed -i "s|'../../types'|'../types'|g" ./src/pages/SuppliersPage.tsx

echo "Creando componente Grid helper..."

# Crear un componente Grid que funcione correctamente
cat > ./src/components/common/GridWrapper.tsx << 'EOF'
import React from 'react';
import { Grid as MuiGrid, GridProps } from '@mui/material';

interface GridWrapperProps extends Omit<GridProps, 'item' | 'container'> {
  item?: boolean;
  container?: boolean;
  xs?: number | 'auto';
  sm?: number | 'auto';
  md?: number | 'auto';
  lg?: number | 'auto';
  xl?: number | 'auto';
}

export const Grid: React.FC<GridWrapperProps> = ({ 
  item, 
  container, 
  xs, 
  sm, 
  md, 
  lg, 
  xl, 
  children, 
  ...props 
}) => {
  if (item) {
    return (
      <MuiGrid 
        item 
        xs={xs} 
        sm={sm} 
        md={md} 
        lg={lg} 
        xl={xl} 
        {...props}
      >
        {children}
      </MuiGrid>
    );
  }
  
  if (container) {
    return (
      <MuiGrid container {...props}>
        {children}
      </MuiGrid>
    );
  }
  
  return (
    <MuiGrid {...props}>
      {children}
    </MuiGrid>
  );
};

export default Grid;
EOF

echo "Corrigiendo imports de Grid en todos los archivos..."

# Crear lista de archivos a corregir
FILES=(
  "./src/pages/EmployeesPage.tsx"
  "./src/pages/AssetsPage.tsx"
  "./src/pages/CustodyPage.tsx"
  "./src/pages/SuppliersPage.tsx"
  "./src/pages/LogisticsPage.tsx"
  "./src/pages/ProjectsPage.tsx"
  "./src/pages/ReportsPage.tsx"
  "./src/pages/SettingsPage.tsx"
)

for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    echo "Corrigiendo $file..."
    
    # Cambiar import de Grid
    sed -i "s|Grid,|Grid as MuiGrid,|g" "$file"
    
    # Agregar import del Grid wrapper
    sed -i "/import.*@mui\/material/a import { Grid } from '../components/common/GridWrapper';" "$file"
    
    echo "Completado: $file"
  fi
done

echo "Corrección completada!"
