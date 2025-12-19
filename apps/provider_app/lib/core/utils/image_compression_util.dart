import 'package:universal_io/io.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Utility class for compressing images before upload
class ImageCompressionUtil {
  /// Compress image file to reduce size while maintaining quality
  /// 
  /// [file] - Original image file
  /// [quality] - Compression quality (0-100, default 85)
  /// [maxWidth] - Maximum width in pixels (default 1920)
  /// [maxHeight] - Maximum height in pixels (default 1920)
  /// 
  /// Returns compressed file or original if compression fails
  static Future<File> compressImage(
    File file, {
    int quality = 85,
    int maxWidth = 1920,
    int maxHeight = 1920,
  }) async {
    try {
      // Get file extension
      final String ext = path.extension(file.path).toLowerCase();
      
      // Skip compression for GIFs and unsupported formats
      if (ext == '.gif') {
        return file;
      }

      // Create temp directory for compressed file
      final Directory tempDir = await getTemporaryDirectory();
      final String targetPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}$ext',
      );

      // Compress image
      final XFile? compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
        minWidth: maxWidth,
        minHeight: maxHeight,
        format: _getCompressFormat(ext),
      );

      if (compressedFile == null) {
        return file; // Return original if compression failed
      }

      final File compressed = File(compressedFile.path);
      
      // Check if compression actually reduced file size
      final int originalSize = await file.length();
      final int compressedSize = await compressed.length();
      
      // Return compressed file only if it's smaller
      if (compressedSize < originalSize) {
        return compressed;
      } else {
        // Delete compressed file and return original
        await compressed.delete();
        return file;
      }
    } catch (e) {
      // If compression fails, return original file
      return file;
    }
  }

  /// Compress image to specific file size target
  /// 
  /// [file] - Original image file
  /// [targetSizeKB] - Target size in kilobytes (default 500KB)
  /// [maxAttempts] - Maximum compression attempts (default 3)
  /// 
  /// Returns compressed file or original if target cannot be achieved
  static Future<File> compressToTargetSize(
    File file, {
    int targetSizeKB = 500,
    int maxAttempts = 3,
  }) async {
    File currentFile = file;
    int quality = 90;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final int fileSize = await currentFile.length();
      final int fileSizeKB = fileSize ~/ 1024;

      if (fileSizeKB <= targetSizeKB) {
        return currentFile;
      }

      // Reduce quality for next attempt
      quality = (quality * 0.7).round();
      if (quality < 20) quality = 20;

      final File compressed = await compressImage(
        currentFile,
        quality: quality,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      // Clean up previous attempt if different
      if (currentFile.path != file.path && currentFile.path != compressed.path) {
        try {
          await currentFile.delete();
        } catch (_) {}
      }

      currentFile = compressed;
    }

    return currentFile;
  }

  /// Get appropriate compression format based on file extension
  static CompressFormat _getCompressFormat(String ext) {
    switch (ext.toLowerCase()) {
      case '.png':
        return CompressFormat.png;
      case '.webp':
        return CompressFormat.webp;
      case '.heic':
        return CompressFormat.heic;
      case '.jpg':
      case '.jpeg':
      default:
        return CompressFormat.jpeg;
    }
  }

  /// Check if file needs compression based on size threshold
  /// 
  /// [file] - Image file to check
  /// [thresholdKB] - Size threshold in KB (default 1024KB = 1MB)
  /// 
  /// Returns true if file exceeds threshold
  static Future<bool> needsCompression(File file, {int thresholdKB = 1024}) async {
    try {
      final int fileSize = await file.length();
      final int fileSizeKB = fileSize ~/ 1024;
      return fileSizeKB > thresholdKB;
    } catch (e) {
      return false;
    }
  }

  /// Get human-readable file size string
  static Future<String> getFileSizeString(File file) async {
    try {
      final int bytes = await file.length();
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } catch (e) {
      return 'Unknown';
    }
  }
}
