import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:verb_master/core/constants/countries.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/utils/validators.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/services/auth_service.dart';
import 'package:verb_master/services/storage_service.dart';
import 'dart:io';

/// Registro con correo: nombre, email, contraseña, fecha nacimiento, país y foto.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  DateTime? _birthDate;
  String? _country;
  File? _photo;
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _photo = File(picked.path));
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Selecciona tu fecha de nacimiento',
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _pickCountry() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: Countries.all.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(Countries.all[i]),
          onTap: () => Navigator.pop(ctx, Countries.all[i]),
        ),
      ),
    );
    if (selected != null) setState(() => _country = selected);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authServiceProvider);
      final db = ref.read(databaseServiceProvider);

      // 1) Crea la cuenta con el correo y contraseña.
      final uid = await auth.signUpWithEmail(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        name: _nameCtrl.text.trim(),
      );
      // Si la confirmación de correo está activada, `signUp` crea el usuario
      // pero NO activa la sesión hasta que confirme el email por el enlace.
      if (auth.currentSession == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Revisa tu correo y pulsa el enlace de confirmación. '
                'Una vez confirmado podrás iniciar sesión. '
                'Si abres la app directamente desde el enlace, entrarás automáticamente.';
          });
        }
        return;
      }
      // 2) Guardamos los datos del perfil.
      final updates = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'birth_date': _birthDate != null
            ? _birthDate!
                .toIso8601String()
                .split('T')
                .first
            : null,
        'country': _country,
      };
      await db.updateProfile(uid, updates);
      if (_photo != null) {
        final storage = ref.read(storageServiceProvider);
        final url = await storage.uploadAvatar(uid, _photo!);
        await db.updateProfile(uid, {'avatar_url': url});
      }
      ref.invalidate(currentUserProvider);
      if (!mounted) return;
      // El RootScreen reenrutará automáticamente al detectar la sesión.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'No pudimos crear tu cuenta. Comprueba tu conexión e inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: AppColors.cardLight,
                            backgroundImage:
                                _photo != null ? FileImage(_photo!) : null,
                            child: _photo == null
                                ? const Icon(Icons.add_a_photo,
                                    size: 28, color: AppColors.textSecondary)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Text('Foto de perfil (opcional)',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(_error!,
                          style: const TextStyle(color: AppColors.error)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _nameCtrl,
                    validator: Validators.validateName,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    validator: Validators.validatePassword,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    validator: (v) => Validators.validateConfirmPassword(
                        v, _passwordCtrl.text),
                    decoration: const InputDecoration(
                      labelText: 'Confirmar contraseña',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FormField<String>(
                    validator: (v) =>
                        Validators.validateBirthDate(_birthDate, DateTime.now()),
                    builder: (state) {
                      return InkWell(
                        onTap: _pickBirthDate,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Fecha de nacimiento',
                            prefixIcon: const Icon(Icons.cake_outlined),
                            errorText: state.errorText,
                          ),
                          child: Text(
                            _birthDate == null
                                ? 'Selecciona tu fecha'
                                : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}'
                                    ' (${_computeAge(_birthDate!)} años)',
                            style: TextStyle(
                              color: _birthDate == null
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  FormField<String>(
                    validator: (v) => Validators.validateCountry(_country),
                    builder: (state) {
                      return InkWell(
                        onTap: _pickCountry,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'País',
                            prefixIcon: const Icon(Icons.public),
                            errorText: state.errorText,
                          ),
                          child: Text(
                            _country ?? 'Selecciona tu país',
                            style: TextStyle(
                              color: _country == null
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  GradientButton(
                    label: 'Crear cuenta',
                    icon: Icons.person_add,
                    onPressed: _loading ? null : _register,
                    child: _loading
                        ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _computeAge(DateTime b) {
    final now = DateTime.now();
    return now.year -
        b.year -
        (now.month < b.month ||
                (now.month == b.month && now.day < b.day)
            ? 1
            : 0);
  }
}
