import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:verb_master/services/supabase_service.dart';
import 'package:uuid/uuid.dart';

class StorageException implements Exception {
  final String message;
  const StorageException(this.message);
}

/// Subida y gestión de imágenes de perfil en Supabase Storage.
class StorageService {
  final SupabaseClient _client;

  StorageService(this._client);

  static const String _bucket = 'avatars';

  /// Sube una imagen de perfil y devuelve la URL pública.
  Future<String> uploadAvatar(String userId, File file) async {
    try {
      final ext = file.path.contains('.')
          ? file.path.split('.').last
          : 'jpg';
      final path = '$userId/${const Uuid().v4()}.$ext';
      await _client.storage.from(_bucket).upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
      final publicUrl = _client.storage.from(_bucket).getPublicUrl(path);
      return publicUrl;
    } catch (_) {
      throw const StorageException(
          'No pudimos subir tu foto. Inténtalo de nuevo.');
    }
  }

  /// Elimina el avatar anterior (si es de nuestro bucket) al reemplazarlo.
  Future<void> deleteAvatar(String publicUrl) async {
    try {
      final uri = Uri.tryParse(publicUrl);
      if (uri == null) return;
      final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      // busco la ruta tras el bucket 'avatars'
      final idx = path.indexOf(_bucket);
      if (idx == -1 || idx + 1 >= path.length) return;
      final objectPath = path.sublist(idx + 1).join('/');
      await _client.storage.from(_bucket).remove([objectPath]);
    } catch (_) {}
  }
}

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(SupabaseService.client);
});
