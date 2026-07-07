import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;

class CloudinaryUpload {
  const CloudinaryUpload({
    required this.secureUrl,
    required this.publicId,
    required this.width,
    required this.height,
  });

  final String secureUrl;
  final String publicId;
  final int width;
  final int height;
}

class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

  static const cloudName = 'pihp2fpf';
  static const uploadPreset = 'image_holder';
  static const apiKey = '469369378551175';
  static const apiSecret = '';

  final http.Client _client;

  String get _uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
  String get _destroyUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/destroy';

  void _ensureUploadConfigured() {
    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw StateError('Cloudinary upload is not configured.');
    }
  }

  Future<Uint8List> compressImage(XFile file) async {
    final bytes = await file.readAsBytes();
    final compressed = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 1600,
      minHeight: 1200,
      quality: 82,
      format: CompressFormat.jpeg,
    );
    return Uint8List.fromList(compressed);
  }

  Future<CloudinaryUpload> uploadImage(
    XFile file, {
    String folder = 'laptopharbor/products',
    int maxAttempts = 3,
  }) async {
    _ensureUploadConfigured();
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final bytes = await compressImage(file);
        final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
        request.fields['upload_preset'] = uploadPreset;
        request.fields['folder'] = folder;
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: '${DateTime.now().microsecondsSinceEpoch}.jpg',
          ),
        );
        final response = await _client
            .send(request)
            .timeout(const Duration(seconds: 60));
        final body = await response.stream.bytesToString();
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('Cloudinary upload failed: $body');
        }
        final json = jsonDecode(body) as Map<String, dynamic>;
        return CloudinaryUpload(
          secureUrl: json['secure_url'] as String,
          publicId: json['public_id'] as String,
          width: json['width'] as int? ?? 0,
          height: json['height'] as int? ?? 0,
        );
      } catch (error) {
        lastError = error;
        if (attempt == maxAttempts) {
          throw StateError(
            'Cloudinary upload failed after $maxAttempts attempts: $error',
          );
        }
        await Future<void>.delayed(Duration(milliseconds: 300 * attempt));
      }
    }
    throw StateError('Cloudinary upload failed: $lastError');
  }

  Future<CloudinaryUpload> updateImage({
    required XFile newImage,
    required String oldPublicId,
    String folder = 'laptopharbor/products',
  }) async {
    final uploaded = await uploadImage(newImage, folder: folder);
    if (oldPublicId.isNotEmpty && apiSecret.isNotEmpty) {
      await deleteImage(oldPublicId);
    }
    return uploaded;
  }

  Future<List<CloudinaryUpload>> uploadMultipleImages(
    List<XFile> files, {
    String folder = 'laptopharbor/products',
  }) {
    return Future.wait(files.map((file) => uploadImage(file, folder: folder)));
  }

  Future<bool> deleteImage(String publicId) async {
    if (publicId.trim().isEmpty) return false;
    if (apiSecret.isEmpty) return true;
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final signature = _signature({
      'public_id': publicId,
      'timestamp': '$timestamp',
    });
    final response = await _client.post(
      Uri.parse(_destroyUrl),
      body: {
        'public_id': publicId,
        'api_key': apiKey,
        'timestamp': '$timestamp',
        'signature': signature,
      },
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Cloudinary delete failed: ${response.body}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['result'] == 'ok' || json['result'] == 'not found';
  }

  String _signature(Map<String, String> params) {
    final sorted = params.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final payload =
        '${sorted.map((entry) => '${entry.key}=${entry.value}').join('&')}$apiSecret';
    return sha1.convert(utf8.encode(payload)).toString();
  }
}
