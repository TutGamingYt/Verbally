import 'dart:convert';
import 'dart:io';

/// Genera supabase/seed_verbs.sql con 200 verbos a partir de una lista en /lib/data/seed/seed_verbs_full.dart
void main() {
  final file = File('lib/data/seed/seed_verbs_full.dart');
  if (!file.existsSync()) {
    stdout.writeln('Fichero de origen no encontrado.');
    exit(1);
  }
  // Placeholder: la generación se ejecuta leyendo una lista JSON.
  // Este script es un asistente; en tiempo de build no se usa.
  stdout.writeln('Generator helper.');
}
