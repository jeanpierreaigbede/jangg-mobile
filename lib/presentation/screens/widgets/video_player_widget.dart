import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/video_download_service.dart';
import 'quiz_manager.dart';
import 'quiz_bottom_sheet.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final String courseId;
  final String? videoId;
  final VoidCallback? onVideoCompleted;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    required this.courseId,
    this.videoId,
    this.onVideoCompleted,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _isLoading = true;
  Duration? _lastPosition;
  bool _quizShown = false;
  int _quizTriggerMinutes = AppConstants.videoQuizTriggerMinutes;
  bool _isDownloaded = false;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _localVideoPath;

  @override
  void initState() {
    super.initState();
    _checkDownloadStatus();
    _loadProgress();
  }

  Future<void> _checkDownloadStatus() async {
    if (widget.videoId != null) {
      final isDownloaded = await VideoDownloadService.isVideoDownloaded(
        widget.courseId,
        widget.videoId!,
      );
      
      if (isDownloaded) {
        final localPath = await VideoDownloadService.getLocalVideoPath(
          widget.courseId,
          widget.videoId!,
        );
        
        if (mounted) {
          setState(() {
            _isDownloaded = true;
            _localVideoPath = localPath;
          });
        }
      }
    }
    
    _initializePlayer();
  }

  Future<void> _loadProgress() async {
    // Load saved progress from storage
    final progressKey = 'video_progress_${widget.courseId}';
    final savedPosition = StorageService.read<int>(progressKey);
    
    if (savedPosition != null && savedPosition > 0) {
      setState(() {
        _lastPosition = Duration(milliseconds: savedPosition);
      });
    }
  }

  Future<void> _initializePlayer() async {
    try {
      // Reset completion flag when initializing new video
      _videoCompletedNotified = false;
      
      // Use local video if downloaded, otherwise use network URL
      final videoSource = _localVideoPath ?? widget.videoUrl;
      
      _videoPlayerController = _localVideoPath != null
          ? VideoPlayerController.file(File(_localVideoPath!))
          : VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));

      // Add timeout for initialization (30 seconds)
      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Video initialization timeout. Please check your internet connection.');
        },
      );

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: false,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        aspectRatio: 16 / 9,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.lightGrey,
          bufferedColor: AppColors.lightGrey.withValues(alpha: 0.5),
        ),
        placeholder: Container(
          color: AppColors.black,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ),
        ),
        errorBuilder: (context, errorMessage) {
          return Container(
            color: AppColors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading video',
                    style: GoogleFonts.roboto(
                      color: AppColors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    errorMessage,
                    style: GoogleFonts.roboto(
                      color: AppColors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Resume from last position if available
      if (_lastPosition != null) {
        _videoPlayerController!.seekTo(_lastPosition!);
      }

      // Listen to position changes to save progress and trigger quiz
      _videoPlayerController!.addListener(_onPositionChanged);
      _videoPlayerController!.addListener(_checkQuizTrigger);

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading video: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  bool _videoCompletedNotified = false;

  void _onPositionChanged() {
    if (_videoPlayerController != null &&
        _videoPlayerController!.value.isInitialized) {
      final position = _videoPlayerController!.value.position;
      final duration = _videoPlayerController!.value.duration;

      // Check if video is completed (at least 95% watched)
      if (duration.inMilliseconds > 0 &&
          position.inMilliseconds >= duration.inMilliseconds * 0.95 &&
          !_videoCompletedNotified) {
        _videoCompletedNotified = true;
        if (widget.onVideoCompleted != null) {
          widget.onVideoCompleted!();
        }
      }

      // Save progress every 5 seconds
      if (position.inSeconds % 5 == 0 && position.inSeconds > 0) {
        final progressKey = 'video_progress_${widget.courseId}';
        StorageService.write(progressKey, position.inMilliseconds);
      }
    }
  }

  void _checkQuizTrigger() {
    if (_videoPlayerController != null &&
        _videoPlayerController!.value.isInitialized &&
        !_quizShown) {
      final position = _videoPlayerController!.value.position;
      final minutes = position.inMinutes;

      // Trigger quiz after specified minutes
      if (minutes >= _quizTriggerMinutes) {
        _quizShown = true;
        _showQuiz();
      }
    }
  }

  void _showQuiz() {
    // Pause video when quiz appears
    _videoPlayerController?.pause();

    // Get a random question from mock questions
    final questions = QuizManager.getMockQuestions();
    if (questions.isNotEmpty) {
      final question = questions[0]; // For now, use first question

      QuizManager.showQuiz(
        context: context,
        question: question,
        onComplete: () {
          // Resume video after quiz
          _videoPlayerController?.play();
        },
        onSkip: () {
          // Resume video after skipping quiz
          _videoPlayerController?.play();
        },
      );
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.removeListener(_onPositionChanged);
    _videoPlayerController?.removeListener(_checkQuizTrigger);
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 200,
        color: AppColors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (!_isInitialized || _chewieController == null) {
      return Container(
        height: 200,
        color: AppColors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load video',
                style: GoogleFonts.roboto(
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializePlayer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.roboto(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: AppColors.black,
      child: Column(
        children: [
          // Video Player
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Chewie(controller: _chewieController!),
              ),
              // Download Button
              if (widget.videoId != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: _buildDownloadButton(),
                ),
            ],
          ),

          // Resume Prompt (if there's saved progress)
          if (_lastPosition != null && _lastPosition!.inSeconds > 10)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.primary.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_outline,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resume from where you left off?',
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          _formatDuration(_lastPosition!),
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _videoPlayerController?.seekTo(_lastPosition!);
                      setState(() {
                        _lastPosition = null;
                      });
                    },
                    child: Text(
                      'Resume',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildDownloadButton() {
    if (_isDownloading) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                value: _downloadProgress > 0 ? _downloadProgress : null,
                strokeWidth: 2,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.white),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${(_downloadProgress * 100).toInt()}%',
              style: GoogleFonts.roboto(
                fontSize: 10,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (_isDownloaded) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: () => _deleteDownload(),
          child: const Icon(
            Icons.check_circle,
            color: AppColors.white,
            size: 24,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => _downloadVideo(),
        child: const Icon(
          Icons.download,
          color: AppColors.white,
          size: 24,
        ),
      ),
    );
  }

  Future<void> _downloadVideo() async {
    if (widget.videoId == null) return;

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      final localPath = await VideoDownloadService.downloadVideo(
        courseId: widget.courseId,
        videoId: widget.videoId!,
        videoUrl: widget.videoUrl,
        onProgress: (received, total) {
          if (mounted) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _isDownloaded = true;
          _isDownloading = false;
          _localVideoPath = localPath;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Video downloaded successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteDownload() async {
    if (widget.videoId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Download',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this downloaded video?',
          style: GoogleFonts.roboto(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.roboto(),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: GoogleFonts.roboto(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final deleted = await VideoDownloadService.deleteVideo(
        widget.courseId,
        widget.videoId!,
      );

      if (mounted) {
        if (deleted) {
          setState(() {
            _isDownloaded = false;
            _localVideoPath = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Download deleted'),
              backgroundColor: AppColors.success,
            ),
          );

          // Reinitialize player with network URL
          _chewieController?.dispose();
          _videoPlayerController?.dispose();
          _initializePlayer();
        }
      }
    }
  }
}

