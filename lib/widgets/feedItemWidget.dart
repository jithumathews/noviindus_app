import 'package:flutter/material.dart';
import 'package:noviindus/models/homeModel.dart';
import 'package:noviindus/providers/homeProvider.dart';
import 'package:noviindus/widgets/videoPlayerWidget.dart';
import 'package:provider/provider.dart';

class FeedItemWidget extends StatefulWidget {
  final Results feed;
  final int index;

  const FeedItemWidget({
    Key? key,
    required this.feed,
    required this.index,
  }) : super(key: key);

  @override
  State<FeedItemWidget> createState() => _FeedItemWidgetState();
}

class _FeedItemWidgetState extends State<FeedItemWidget> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    if (widget.feed.video != null && widget.feed.video!.isNotEmpty) {
      final provider = Provider.of<HomeProvider>(context, listen: false);
      await provider.initializeVideoController(widget.index, widget.feed.video!);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: widget.feed.user?.image != null
                      ? NetworkImage(widget.feed.user!.image!)
                      : null,
                  backgroundColor: Colors.grey[800],
                  child: widget.feed.user?.image == null
                      ? const Icon(Icons.person, size: 20, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.feed.user?.name ?? 'Unknown User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _getTimeAgo(widget.feed.createdAt),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Video/Thumbnail
          Consumer<HomeProvider>(
            builder: (context, provider, child) {
              final isPlaying = provider.currentPlayingIndex == widget.index;

              if (isPlaying && _isInitialized) {
                return VideoPlayerWidget(
                  controller: provider.getVideoController(widget.index)!,
                  onClose: () {
                    provider.pauseVideo();
                  },
                );
              }

              // Show thumbnail
              return GestureDetector(
                onTap: () async {
                  if (_isInitialized) {
                    await provider.playVideo(widget.index);
                  }
                },
                child: Container(
                  height: 400,
                  width: double.infinity,
                  color: Colors.black,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.feed.image != null)
                        Image.network(
                          widget.feed.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[900],
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 50,
                              ),
                            );
                          },
                        ),
                      // Play button overlay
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
                            size: 40,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Description
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.feed.description ?? '',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 14,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    // Show full description
                  },
                  child: const Text(
                    'See More',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  String _getTimeAgo(String? dateTime) {
    if (dateTime == null) return 'Just now';

    try {
      final date = DateTime.parse(dateTime);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 7) {
        return '${(difference.inDays / 7).floor()} weeks ago';
      } else if (difference.inDays > 0) {
        return '${difference.inDays} days ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minutes ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Just now';
    }
  }
}