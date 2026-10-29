import 'dart:async';
import 'dart:convert';

import 'package:blood_connect/services/banner_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class BannerProvider extends ChangeNotifier {
  StreamSubscription<String?>? _sub;
  String? _bannerBase64;
  bool _isLoading = true;
  bool _isUploading = false;
  bool _hasError = false;

  String? get bannerBase64 => _bannerBase64;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  bool get hasError => _hasError;
  bool get hasBanner =>
      _bannerBase64 != null && _bannerBase64!.trim().isNotEmpty;

  BannerProvider() {
    _listenBanner();
  }

  void _listenBanner() {
    _sub?.cancel();

    // Safety timeout: 5 sec baad loading auto-hide
    Future.delayed(const Duration(seconds: 5), () {
      if (_isLoading) {
        _isLoading = false;
        notifyListeners();
      }
    });

    try {
      _sub = BannerService.bannerStream().listen(
        (imageBase64) {
          _bannerBase64 = imageBase64;
          _isLoading = false;
          _hasError = false;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('BannerProvider stream error: $error');
          _bannerBase64 = null;
          _isLoading = false;
          _hasError = true;
          notifyListeners();
        },
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('BannerProvider start error: $e');
      _bannerBase64 = null;
      _isLoading = false;
      _hasError = true;
      notifyListeners();
    }
  }

  /// Admin: Gallery se image pick → XFile.readAsBytes() [NO DART:IO] → Base64 → Firestore
  Future<void> pickAndUploadBanner(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 400,
        imageQuality: 50, // Ultra lightweight for Firestore limit
      );

      if (picked == null) return;

      _isUploading = true;
      notifyListeners();

      // ✅ FIX: Native XFile bytes reading — NO dart:io File dependency!
      final Uint8List bytes = await picked.readAsBytes();
      debugPrint('Picked image read successfully, length: ${bytes.length}');

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      // Firestore 1MB safety guard
      if (bytes.length > 650000) {
        _isUploading = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Image is too large. Please select a smaller poster.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final String base64Image = base64Encode(bytes);
      await BannerService.uploadBanner(base64Image);

      _bannerBase64 = base64Image;
      _hasError = false;
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event banner updated successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Upload banner error: $e\n$st');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Upload failed: ${e.toString().replaceAll('Exception:', '')}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Admin: Banner Delete
  Future<void> removeBanner(BuildContext context) async {
    try {
      _isUploading = true;
      notifyListeners();

      await BannerService.removeBanner();

      _bannerBase64 = null;
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Banner removed successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      debugPrint('Remove banner error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Remove error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
