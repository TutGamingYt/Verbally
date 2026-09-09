/// Validaciones de formularios de registro y perfil.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
  );

  static final RegExp _strongPasswordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$',
  );

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es obligatorio';
    }
    if (value.trim().length < 2) {
      return 'El nombre es demasiado corto';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Introduce un correo válido';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (!_strongPasswordRegex.hasMatch(value)) {
      return 'Mínimo 8 caracteres, mayúscula, minúscula y número';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? original) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != original) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  static String? validateBirthDate(DateTime? value, DateTime now) {
    if (value == null) {
      return 'La fecha de nacimiento es obligatoria';
    }
    if (value.isAfter(now)) {
      return 'La fecha no puede ser futura';
    }
    final age = now.year - value.year - (now.month < value.month ? 1 : 0);
    if (age < 5) {
      return 'Debes tener al menos 5 años';
    }
    if (age > 120) {
      return 'Introduce una fecha válida';
    }
    return null;
  }

  static String? validateCountry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Selecciona tu país';
    }
    return null;
  }
}
