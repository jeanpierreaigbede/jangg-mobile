import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class VideoDownloadService {
  static final Dio _dio = Dio();

  /// Get the directory for storing downloaded videos
  static Future<Directory> _getVideoDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final videoDir = Directory(path.join(appDir.path, 'videos'));
    
    if (!await videoDir.exists()) {
      await videoDir.create(recursive: true);
    }
    
    return videoDir;
  }

  /// Check if video is downloaded
  static Future<bool> isVideoDownloaded(String courseId, String videoId) async {
    try {
      final videoDir = await _getVideoDirectory();
      final videoFile = File(path.join(videoDir.path, '$courseId-$videoId.mp4'));
      return await videoFile.exists();
    } catch (e) {
      return false;
    }
  }

  /// Get local video path if downloaded
  static Future<String?> getLocalVideoPath(String courseId, String videoId) async {
    try {
      final videoDir = await _getVideoDirectory();
      final videoFile = File(path.join(videoDir.path, '$courseId-$videoId.mp4'));
      
      if (await videoFile.exists()) {
        return videoFile.path;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Download video
  static Future<String?> downloadVideo({
    required String courseId,
    required String videoId,
    required String videoUrl,
    required Function(int received, int total) onProgress,
  }) async {
    try {
      final videoDir = await _getVideoDirectory();
      final videoFile = File(path.join(videoDir.path, '$courseId-$videoId.mp4'));

      // Check if already downloaded
      if (await videoFile.exists()) {
        return videoFile.path;
      }

      // Download video
      await _dio.download(
        videoUrl,
        videoFile.path,
        onReceiveProgress: (received, total) {
          onProgress(received, total);
        },
        options: Options(
          receiveTimeout: const Duration(minutes: 10),
        ),
      );

      return videoFile.path;
    } catch (e) {
      throw Exception('Failed to download video: $e');
    }
  }

  /// Delete downloaded video
  static Future<bool> deleteVideo(String courseId, String videoId) async {
    try {
      final videoDir = await _getVideoDirectory();
      final videoFile = File(path.join(videoDir.path, '$courseId-$videoId.mp4'));
      
      if (await videoFile.exists()) {
        await videoFile.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get all downloaded videos
  static Future<List<String>> getDownloadedVideos() async {
    try {
      final videoDir = await _getVideoDirectory();
      final files = videoDir.listSync();
      
      return files
          .whereType<File>()
          .where((file) => file.path.endsWith('.mp4'))
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get download size
  static Future<int?> getDownloadSize(String courseId, String videoId) async {
    try {
      final videoDir = await _getVideoDirectory();
      final videoFile = File(path.join(videoDir.path, '$courseId-$videoId.mp4'));
      
      if (await videoFile.exists()) {
        return await videoFile.length();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}











