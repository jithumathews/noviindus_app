import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:noviindus/providers/feedsProvider.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class AddFeedsScreen extends StatefulWidget {
  const AddFeedsScreen({Key? key}) : super(key: key);

  @override
  State<AddFeedsScreen> createState() => _AddFeedsScreenState();
}

class _AddFeedsScreenState extends State<AddFeedsScreen> {
  File? _videoFile;
  File? _thumbnailFile;
  File? _videoThumbnail; // Auto-generated thumbnail from video
  String? _videoDuration;
  final TextEditingController _descController = TextEditingController();
  bool _isVideoLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoriesProvider>().clearSelection();
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<String?> _generateVideoThumbnail(String videoPath) async {
    try {
      final thumbnail = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.PNG,
        maxHeight: 400,
        quality: 75,
      );
      return thumbnail;
    } catch (e) {
      print('Error generating thumbnail: $e');
      return null;
    }
  }

  Future<String> _getVideoDuration(String videoPath) async {
    try {
      // You can use video_player temporarily just to get duration
      // or use a different package like flutter_ffmpeg
      // For now, we'll return a placeholder
      return "00:00";
    } catch (e) {
      return "00:00";
    }
  }

  Future<void> _pickVideo() async {
    try {
      final picker = ImagePicker();
      final video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video == null) return;

      // Check file extension
      if (!video.path.toLowerCase().endsWith('.mp4')) {
        _showError('Please select an MP4 video file');
        return;
      }

      File videoFile = File(video.path);

      // Check if file exists
      if (!await videoFile.exists()) {
        _showError('Video file not found');
        return;
      }

      setState(() {
        _isVideoLoading = true;
      });

      // Generate thumbnail
      final thumbnailPath = await _generateVideoThumbnail(videoFile.path);
      final duration = await _getVideoDuration(videoFile.path);

      if (mounted) {
        setState(() {
          _videoFile = videoFile;
          _videoThumbnail = thumbnailPath != null ? File(thumbnailPath) : null;
          _videoDuration = duration;
          _isVideoLoading = false;
        });
      }
    } catch (e) {
      print('Pick video error: $e');
      if (mounted) {
        setState(() {
          _isVideoLoading = false;
        });
        _showError('Error selecting video: ${e.toString()}');
      }
    }
  }

  Future<void> _pickThumbnail() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        setState(() {
          _thumbnailFile = File(image.path);
        });
      }
    } catch (e) {
      _showError('Error selecting image: ${e.toString()}');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  bool _validateFields() {
    if (_videoFile == null) {
      _showError('Please select a video');
      return false;
    }

    if (_thumbnailFile == null) {
      _showError('Please select a thumbnail image');
      return false;
    }

    if (_descController.text.trim().isEmpty) {
      _showError('Please enter a description');
      return false;
    }

    final selectedCategories =
        context.read<CategoriesProvider>().selectedCategoryIds;
    if (selectedCategories.isEmpty) {
      _showError('Please select at least one category');
      return false;
    }

    return true;
  }

  Future<void> _uploadFeed() async {
    if (!_validateFields()) return;

    final feedsProvider = context.read<FeedsProvider>();
    final categoriesProvider = context.read<CategoriesProvider>();

    final success = await feedsProvider.uploadFeed(
      videoFile: _videoFile!,
      thumbnailFile: _thumbnailFile!,
      description: _descController.text.trim(),
      categoryIds: categoriesProvider.selectedCategoryIds,
    );

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Feed uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } else {
      _showError(feedsProvider.error ?? 'Upload failed');
    }
  }

  Widget _buildVideoPreview() {
    if (_isVideoLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B0000)),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading video...',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    if (_videoFile == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.video_library_outlined,
                size: 40,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select a video from Gallery',
              style: TextStyle(
                color: Colors.grey.shade300,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'MP4 only • Max 5 minutes',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Show video thumbnail or placeholder
          if (_videoThumbnail != null)
            Image.file(
              _videoThumbnail!,
              fit: BoxFit.cover,
            )
          else
            Container(
              color: Colors.grey.shade900,
              child: Center(
                child: Icon(
                  Icons.videocam,
                  size: 60,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          
          // Dark overlay
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
            ),
          ),
          
          // Play icon overlay
          Center(
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.black,
                size: 40,
              ),
            ),
          ),
          
          // Video info badges
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.videocam,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'MP4',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Duration badge
          if (_videoDuration != null)
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _videoDuration!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          
          // Success checkmark
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<FeedsProvider, CategoriesProvider>(
      builder: (context, feedsProvider, categoriesProvider, child) {
        final isUploading = feedsProvider.isUploading;
        final uploadProgress = feedsProvider.uploadProgress;

        return WillPopScope(
          onWillPop: () async {
            if (isUploading) {
              _showError('Please wait for upload to complete');
              return false;
            }
            return true;
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: isUploading ? null : () => Navigator.pop(context),
              ),
              title: const Text(
                'Add Feeds',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: TextButton(
                    onPressed: isUploading ? null : _uploadFeed,
                    style: TextButton.styleFrom(
                      backgroundColor: isUploading
                          ? Colors.grey.shade800
                          : const Color(0xFF8B0000),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Share Post',
                      style: TextStyle(
                        color: isUploading ? Colors.grey.shade500 : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Video Selection
                    GestureDetector(
                      onTap: (isUploading || _isVideoLoading) ? null : _pickVideo,
                      child: Container(
                        height: 220,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade800,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _buildVideoPreview(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Thumbnail Selection
                    GestureDetector(
                      onTap: isUploading ? null : _pickThumbnail,
                      child: Container(
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade800,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _thumbnailFile == null
                            ? Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      size: 28,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Add a Thumbnail',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  _thumbnailFile!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Description
                    const Text(
                      'Add Description',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descController,
                      enabled: !isUploading,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText:
                            'Lorem ipsum dolor sit amet consectetur. Congue nec lectus eget fring...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade900.withOpacity(0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade800),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade800),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF8B0000)),
                        ),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Categories
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Categories This Project',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'View All',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.grey.shade500,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: categoriesProvider.categories.map((category) {
                        final isSelected =
                            categoriesProvider.isCategorySelected(category.id);
                        return GestureDetector(
                          onTap: isUploading
                              ? null
                              : () =>
                                  categoriesProvider.toggleCategory(category.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF8B0000)
                                  : Colors.grey.shade900,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF8B0000)
                                    : Colors.grey.shade800,
                              ),
                            ),
                            child: Text(
                              category.name,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade400,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Upload Progress
                    if (isUploading) ...[
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade900,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade800),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Uploading...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${(uploadProgress * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Color(0xFF8B0000),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: uploadProgress,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade800,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF8B0000),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}