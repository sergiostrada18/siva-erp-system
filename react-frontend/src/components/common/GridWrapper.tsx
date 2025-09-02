// ============================================================================
// SIVA ERP - GRID WRAPPER SIMPLE Y FUNCIONAL
// ============================================================================

import React from 'react';
import { Box, BoxProps } from '@mui/material';

interface GridWrapperProps extends BoxProps {
  container?: boolean;
  item?: boolean;
  xs?: number;
  sm?: number;
  md?: number;
  lg?: number;
  xl?: number;
  spacing?: number;
}

export const Grid: React.FC<GridWrapperProps> = ({ 
  container, 
  item, 
  xs, 
  sm, 
  md, 
  lg, 
  xl, 
  spacing, 
  children, 
  sx,
  ...props 
}) => {
  if (container) {
    return (
      <Box 
        sx={{
          display: 'flex',
          flexWrap: 'wrap',
          gap: spacing || 2,
          ...sx
        }} 
        {...props}
      >
        {children}
      </Box>
    );
  }

  if (item) {
    const flexBasis = xs ? `${(xs / 12) * 100}%` : 'auto';
    return (
      <Box 
        sx={{
          flexBasis,
          minWidth: 0,
          ...sx
        }} 
        {...props}
      >
        {children}
      </Box>
    );
  }

  return (
    <Box sx={sx} {...props}>
      {children}
    </Box>
  );
};

export default Grid;
