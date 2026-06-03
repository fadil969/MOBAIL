import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService extends GetxService {
  static const String _bucketName = 'profile-photos';
  static const String _materialsBucketName = 'materials';
  static const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  SupabaseClient? _client;

  Future<SupabaseStorageService> init() async {
    debugPrint('SUPABASE_URL_IS_EMPTY: ${_supabaseUrl.isEmpty}');
    debugPrint('SUPABASE_ANON_KEY_IS_EMPTY: ${_supabaseAnonKey.isEmpty}');

    if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
      _client = SupabaseClient(_supabaseUrl, _supabaseAnonKey);
    }
    return this;
  }

  SupabaseClient get client {
    final currentClient = _client;
    if (currentClient == null) {
      throw Exception(
        'Konfigurasi Supabase belum tersedia. Jalankan aplikasi dengan '
        '--dart-define=SUPABASE_URL=... dan '
        '--dart-define=SUPABASE_ANON_KEY=...',
      );
    }
    return currentClient;
  }

  Future<String> uploadProfilePhoto({
    required String uid,
    required XFile image,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = 'users/$uid/avatar_$timestamp.jpg';

    debugPrint('UPLOAD_PROFILE_SUPABASE_URL_IS_EMPTY: ${_supabaseUrl.isEmpty}');
    debugPrint(
      'UPLOAD_PROFILE_SUPABASE_ANON_KEY_IS_EMPTY: ${_supabaseAnonKey.isEmpty}',
    );
    debugPrint('UPLOAD_PROFILE_UID: $uid');
    debugPrint('UPLOAD_PROFILE_BUCKET: $_bucketName');
    debugPrint('UPLOAD_PROFILE_PATH: $storagePath');

    try {
      final imageBytes = await image.readAsBytes();
      final bucket = client.storage.from(_bucketName);

      await bucket.uploadBinary(
        storagePath,
        imageBytes,
        fileOptions: FileOptions(
          cacheControl: '3600',
          contentType: image.mimeType ?? 'image/jpeg',
          upsert: false,
        ),
      );

      final publicUrl = bucket.getPublicUrl(storagePath);
      return _addCacheBuster(publicUrl);
    } catch (e, stackTrace) {
      debugPrint('UPLOAD_PROFILE_ERROR: $e');
      debugPrint('UPLOAD_PROFILE_STACKTRACE: $stackTrace');
      rethrow;
    }
  }

  Future<String> uploadMaterialImage({
    required String materiId,
    required XFile image,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeId = _safePathSegment(materiId);
    final extension = _fileExtension(image);
    final storagePath = '$safeId/material_$timestamp$extension';

    debugPrint('UPLOAD_MATERIAL_BUCKET: $_materialsBucketName');
    debugPrint('UPLOAD_MATERIAL_PATH: $storagePath');

    try {
      final imageBytes = await image.readAsBytes();
      final bucket = client.storage.from(_materialsBucketName);

      await bucket.uploadBinary(
        storagePath,
        imageBytes,
        fileOptions: FileOptions(
          cacheControl: '3600',
          contentType: image.mimeType ?? _contentType(extension),
          upsert: false,
        ),
      );

      final publicUrl = bucket.getPublicUrl(storagePath);
      return _addCacheBuster(publicUrl);
    } catch (e, stackTrace) {
      debugPrint('UPLOAD_MATERIAL_ERROR: $e');
      debugPrint('UPLOAD_MATERIAL_STACKTRACE: $stackTrace');
      rethrow;
    }
  }

  String _safePathSegment(String value) {
    final safe = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return safe.isEmpty ? 'materi' : safe;
  }

  String _fileExtension(XFile image) {
    final name = image.name;
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      final extension = name.substring(dotIndex).toLowerCase();
      if (extension.length <= 6) return extension;
    }

    final mimeType = image.mimeType;
    if (mimeType == 'image/png') return '.png';
    if (mimeType == 'image/webp') return '.webp';
    return '.jpg';
  }

  String _contentType(String extension) {
    switch (extension) {
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  String _addCacheBuster(String url) {
    final uri = Uri.parse(url);
    return uri
        .replace(
          queryParameters: {
            ...uri.queryParameters,
            'v': DateTime.now().millisecondsSinceEpoch.toString(),
          },
        )
        .toString();
  }
}
