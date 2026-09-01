import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

class ProfileImageHelper {
  ProfileImageHelper._();

  static ImageProvider? resolve({File? localFile, String? savedImage}) {
    if (localFile != null) return FileImage(localFile);

    final raw = savedImage?.trim() ?? '';
    if (raw.isEmpty) return null;

    try {
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        return NetworkImage(raw);
      }
      if (raw.startsWith('assets/')) {
        return AssetImage(raw);
      }
      return MemoryImage(base64Decode(raw));
    } catch (e) {
      debugPrint('ProfileImageHelper error: $e');
      return null;
    }
  }
}
