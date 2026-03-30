import 'dart:convert';
import 'dart:typed_data';

import 'package:fast_gbk/fast_gbk.dart';

/// Text encoding service with auto-detection support.
class EncodingService {
  /// Supported encodings.
  static const supportedEncodings = ['utf-8', 'gbk'];

  /// Threshold of invalid characters ratio to detect non-UTF8.
  static const double _invalidCharThreshold = 0.05;

  /// Decode bytes to string with encoding preference or auto-detection.
  ///
  /// [bytes] - File content as bytes.
  /// [preferredEncoding] - User's preferred encoding ('utf-8' or 'gbk'),
  ///   null for auto-detect.
  ///
  /// Returns decoded string.
  static String decode(Uint8List bytes, {String? preferredEncoding}) {
    switch (preferredEncoding?.toLowerCase()) {
      case 'gbk':
        return _decodeGbk(bytes);
      case 'utf-8':
      case 'utf8':
        return _decodeUtf8(bytes);
      case null:
      case '':
        return _decodeWithAutoDetect(bytes);
      default:
        return _decodeWithAutoDetect(bytes);
    }
  }

  /// Auto-detect encoding: try UTF-8 first, then GBK.
  /// Returns decoded string.
  static String _decodeWithAutoDetect(Uint8List bytes) {
    final (content, _) = decodeWithAutoDetect(bytes);
    return content;
  }

  /// Auto-detect encoding and return both decoded string and detected encoding.
  /// Returns (decodedString, detectedEncoding).
  /// Strategy: Try GBK first since most Chinese novels use GBK encoding.
  static (String, String) decodeWithAutoDetect(Uint8List bytes) {
    // Try GBK first (most Chinese novels use GBK)
    try {
      final result = gbk.decode(bytes);
      if (!_hasInvalidChars(result)) {
        return (result, 'gbk');
      }
    } catch (_) {
      // GBK failed
    }

    // Try UTF-8
    try {
      final result = utf8.decode(bytes);
      if (!_hasInvalidChars(result)) {
        return (result, 'utf-8');
      }
    } catch (_) {
      // UTF-8 failed
    }

    // Both failed, use lenient decode
    return (_lenientDecode(bytes), 'utf-8');
  }

  /// Check if string has too many replacement/unprintable characters.
  static bool _hasInvalidChars(String text) {
    if (text.isEmpty) return false;
    int invalidCount = 0;
    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      // Check for replacement character (U+FFFD) or control characters
      if (code == 0xFFFD || (code < 0x20 && code != 0x0A && code != 0x09)) {
        invalidCount++;
      }
    }
    return invalidCount / text.length > _invalidCharThreshold;
  }

  /// Decode with UTF-8, allow malformed.
  static String _decodeUtf8(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return utf8.decode(bytes, allowMalformed: true);
    }
  }

  /// Decode with GBK.
  static String _decodeGbk(Uint8List bytes) {
    try {
      return gbk.decode(bytes);
    } catch (_) {
      try {
        return utf8.decode(bytes, allowMalformed: true);
      } catch (_) {
        return _lenientDecode(bytes);
      }
    }
  }

  /// Lenient decoding as last resort.
  static String _lenientDecode(Uint8List bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return latin1.decode(bytes);
    }
  }
}
