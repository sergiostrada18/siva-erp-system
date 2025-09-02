// ✅ Form Validators
// Validadores para formularios

class FormValidators {
  /// Validador de campo requerido
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es requerido';
    }
    return null;
  }

  /// Validador de email
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email es requerido';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingresa un email válido';
    }
    
    return null;
  }

  /// Validador de longitud mínima
  static String? Function(String?) minLength(int min) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return 'Este campo es requerido';
      }
      
      if (value.trim().length < min) {
        return 'Debe tener al menos $min caracteres';
      }
      
      return null;
    };
  }

  /// Validador de longitud máxima
  static String? Function(String?) maxLength(int max) {
    return (String? value) {
      if (value != null && value.trim().length > max) {
        return 'No debe exceder $max caracteres';
      }
      
      return null;
    };
  }

  /// Validador de números
  static String? number(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es requerido';
    }
    
    if (double.tryParse(value.trim()) == null) {
      return 'Ingresa un número válido';
    }
    
    return null;
  }

  /// Validador de números enteros
  static String? integer(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es requerido';
    }
    
    if (int.tryParse(value.trim()) == null) {
      return 'Ingresa un número entero válido';
    }
    
    return null;
  }

  /// Validador de número de teléfono
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Teléfono es requerido';
    }
    
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]+$');
    if (!phoneRegex.hasMatch(value.trim()) || value.trim().length < 7) {
      return 'Ingresa un número de teléfono válido';
    }
    
    return null;
  }

  /// Combinar múltiples validadores
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) {
          return result;
        }
      }
      return null;
    };
  }
}
