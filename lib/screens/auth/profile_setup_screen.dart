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

/// Completa el perfil tras registrarse (si faltan datos, p.ej. tras Google).
class ProfileSetupScreen extends ConsumerStatefulWidget {
  final bool firstLaunch;
  const ProfileSetupScreen({super.key, this.firstLaunch = false});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  DateTime? _birthDate;
  String? _country;
  File? _photo;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _photo = File(picked.path));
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
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _pickCountry() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      builder: (ctx) => ListView.builder(
        itemCount: Countries.all.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(Countries.all[i]),
          onTap: () => Navigator.pop(ctx, Countries.all[i]),
        ),
      ),
    );
    if (selected != null) setState(() => _country = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final notifier = ref.read(currentUserProvider.notifier);
    final uid = ref.read(authServiceProvider).userId;
    try {
      if (uid != null) {
        final db = ref.read(databaseServiceProvider);
        await db.updateProfile(uid, {
          'name': _nameCtrl.text.trim(),
          'birth_date': _birthDate != null
              ? _birthDate!.toIso8601String().split('T').first
              : null,
          'country': _country,
        });
        if (_photo != null) {
          final storage = ref.read(storageServiceProvider);
          final url = await storage.uploadAvatar(uid, _photo!);
          await db.updateProfile(uid, {'avatar_url': url});
        }
      }
      await notifier.refresh();
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'No pudimos guardar tu perfil. Comprueba tu conexión.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.firstLaunch ? 'Completa tu perfil' : 'Editar perfil')),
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
                            radius: 50,
                            backgroundColor: AppColors.cardLight,
                            backgroundImage: _photo != null
                                ? FileImage(_photo!)
                                : (user?.avatarUrl != null &&
                                        user!.avatarUrl!.isNotEmpty)
                                    ? NetworkImage(user.avatarUrl!)
                                    : null,
                            child: (_photo == null &&
                                    (user?.avatarUrl == null ||
                                        user!.avatarUrl!.isEmpty))
                                ? const Icon(Icons.person, size: 40)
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
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameCtrl,
                    validator: Validators.validateName,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(16),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha de nacimiento',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      child: Text(
                        _birthDate == null
                            ? 'Selecciona tu fecha'
                            : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
                        style: TextStyle(
                          color: _birthDate == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickCountry,
                    borderRadius: BorderRadius.circular(16),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'País',
                        prefixIcon: Icon(Icons.public),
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
                  ),
                  const SizedBox(height: 26),
                  GradientButton(
                    label: widget.firstLaunch ? 'Comenzar' : 'Guardar cambios',
                    icon: Icons.check,
                    onPressed: _loading ? null : _save,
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
}
