import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'dart:async';
import 'dart:io';
import 'package:intl/intl.dart';

import '../../../../common/model/story_model.dart';
import '../../../../common/style/app_colors.dart';
import '../profile_screen/profile_screen.dart';

class StoryScreen extends StatefulWidget {
  final List<StoryUserModel> storyUsers;
  final int initialIndex;
  final StoryUserModel? myStory;

  StoryScreen({
    super.key,
    required this.storyUsers,
    this.initialIndex = 0,
    this.myStory,
  });

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late PageController _pageController;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNextUser() {
    if (currentIndex < _getTotalStoryCount() - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.pop();
    }
  }

  void _goPrevUser() {
    if (currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.pop();
    }
  }

  int _getTotalStoryCount() {
    if (widget.myStory != null) {
      return widget.storyUsers.length + 1;
    }
    return widget.storyUsers.length;
  }

  StoryUserModel _getStoryUserAt(int index) {
    if (widget.myStory != null) {
      if (index == 0) {
        return widget.myStory!;
      } else {
        return widget.storyUsers[index - 1];
      }
    }
    return widget.storyUsers[index];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        child: PageView.builder(
          controller: _pageController,
          physics: const ClampingScrollPhysics(),
          itemCount: _getTotalStoryCount(),
          onPageChanged: (i) {
            setState(() {
              currentIndex = i;
            });
          },
          itemBuilder: (context, index) {
            final storyUser = _getStoryUserAt(index);
            final isMe = widget.myStory != null && index == 0;

            return SingleStoryView(
              storyUser: storyUser,
              onComplete: _goNextUser,
              onPrevUser: _goPrevUser,
              isMe: isMe,
            );
          },
        ),
      ),
    );
  }
}

class SingleStoryView extends StatefulWidget {
  final StoryUserModel storyUser;
  final VoidCallback onComplete;
  final VoidCallback onPrevUser;
  final bool isMe;

  const SingleStoryView({
    super.key,
    required this.storyUser,
    required this.onComplete,
    required this.onPrevUser,
    this.isMe = false,
  });

  @override
  State<SingleStoryView> createState() => _SingleStoryViewState();
}

class _SingleStoryViewState extends State<SingleStoryView>
    with TickerProviderStateMixin {
  late PageController _storyPageController;
  late AnimationController _progressAnimationController;
  late Animation<double> _progressAnimation;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  int currentStoryIndex = 0;
  Timer? _storyTimer;
  bool _isPaused = false;
  Duration _storyDuration = const Duration(seconds: 5);
  bool _isContentLoaded = false;
  bool _isLoading = false; // Alohida loading state

  @override
  void initState() {
    super.initState();
    currentStoryIndex = 0;
    _storyPageController = PageController();
    _progressAnimationController = AnimationController(
      vsync: this,
      duration: _storyDuration,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_progressAnimationController);

    if (widget.storyUser.stories.isNotEmpty) {
      _loadStoryContent();
    }
  }

  @override
  void didUpdateWidget(SingleStoryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storyUser != widget.storyUser) {
      _resetStory();
      if (widget.storyUser.stories.isNotEmpty) {
        _loadStoryContent();
      }
    }
  }

  void _resetStory() {
    _storyTimer?.cancel();
    _progressAnimationController.reset();
    _videoController?.removeListener(_videoListener);
    _videoController?.dispose();
    _videoController = null;
    _isVideoInitialized = false;
    _isPaused = false;
    _isContentLoaded = false;
    _isLoading = false;
    currentStoryIndex = 0;
  }

  void _loadStoryContent() async {
    if (widget.storyUser.stories.isEmpty) {
      widget.onComplete();
      return;
    }

    setState(() {
      _isLoading = true;
      _isContentLoaded = false;
    });

    // Progress animationni to'xtatamiz content yuklanguncha
    _storyTimer?.cancel();
    _progressAnimationController.reset();

    final story = widget.storyUser.stories[currentStoryIndex];
    final isVideo = _isVideoFile(story.content);

    if (isVideo) {
      await _loadVideo(story);
    } else {
      await _loadImage(story);
    }
  }

  Future<void> _loadVideo(StoryModel story) async {
    _videoController?.removeListener(_videoListener);
    _videoController?.dispose();
    _videoController = VideoPlayerController.network(story.content);

    try {
      await _videoController!.initialize();
      if (mounted) {
        _videoController!.addListener(_videoListener);
        setState(() {
          _isVideoInitialized = true;
          _isContentLoaded = true;
          _isLoading = false;
        });
        _startStory();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
          _isContentLoaded = true;
          _isLoading = false;
        });
        _startStory();
      }
    }
  }

  Future<void> _loadImage(StoryModel story) async {
    // Rasm uchun preload qilamiz
    final imageProvider = NetworkImage(story.content);
    final completer = Completer<void>();

    final imageStream = imageProvider.resolve(const ImageConfiguration());
    late ImageStreamListener listener;

    listener = ImageStreamListener(
          (info, synchronousCall) {
        if (!completer.isCompleted) {
          completer.complete();
        }
        imageStream.removeListener(listener);
      },
      onError: (exception, stackTrace) {
        if (!completer.isCompleted) {
          completer.complete();
        }
        imageStream.removeListener(listener);
      },
    );

    imageStream.addListener(listener);

    try {
      await completer.future;
    } catch (e) {
      // Error bo'lsa ham davom etamiz
    }

    if (mounted) {
      setState(() {
        _isContentLoaded = true;
        _isLoading = false;
      });
      _startStory();
    }
  }

  void _videoListener() {
    if (_videoController != null &&
        _videoController!.value.isInitialized &&
        _videoController!.value.position >= _videoController!.value.duration) {
      _nextStory();
    }
  }

  void _startStory() {
    if (!_isContentLoaded || widget.storyUser.stories.isEmpty || _isLoading) return;

    final story = widget.storyUser.stories[currentStoryIndex];
    final isVideo = _isVideoFile(story.content);

    if (isVideo && _videoController != null && _isVideoInitialized) {
      _storyDuration = _videoController!.value.duration;
      _videoController!.play();
    } else {
      _storyDuration = const Duration(seconds: 5);
    }

    _progressAnimationController.duration = _storyDuration;
    _progressAnimationController.reset();
    _progressAnimationController.forward();

    _storyTimer?.cancel();
    _storyTimer = Timer(_storyDuration, _nextStory);
  }

  void _nextStory() {
    _storyTimer?.cancel();
    _progressAnimationController.stop();
    _videoController?.pause();

    if (currentStoryIndex < widget.storyUser.stories.length - 1) {
      setState(() {
        currentStoryIndex++;
        _isPaused = false;
        _isVideoInitialized = false;
        _isContentLoaded = false;
        _isLoading = false;
      });
      _storyPageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
      _loadStoryContent();
    } else {
      widget.onComplete();
    }
  }

  void _previousStory() {
    _storyTimer?.cancel();
    _progressAnimationController.stop();
    _videoController?.pause();

    if (currentStoryIndex > 0) {
      setState(() {
        currentStoryIndex--;
        _isPaused = false;
        _isVideoInitialized = false;
        _isContentLoaded = false;
        _isLoading = false;
      });
      _storyPageController.previousPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
      _loadStoryContent();
    } else {
      widget.onPrevUser();
    }
  }

  void _pauseStory() {
    if (!_isPaused && _isContentLoaded && !_isLoading) {
      _storyTimer?.cancel();
      _progressAnimationController.stop();
      _videoController?.pause();
      setState(() {
        _isPaused = true;
      });
    }
  }

  void _resumeStory() {
    if (_isPaused && _isContentLoaded && !_isLoading) {
      _progressAnimationController.forward();
      final remainingTime = Duration(
          milliseconds: (_storyDuration.inMilliseconds *
              (1 - _progressAnimationController.value))
              .round());
      _storyTimer = Timer(remainingTime, _nextStory);
      _videoController?.play();
      setState(() {
        _isPaused = false;
      });
    }
  }

  bool _isVideoFile(String url) {
    final lowercaseUrl = url.toLowerCase();
    return lowercaseUrl.endsWith('.mp4') ||
        lowercaseUrl.endsWith('.webm') ||
        lowercaseUrl.endsWith('.mov') ||
        lowercaseUrl.endsWith('.avi');
  }

  String _getFormattedTime() {
    if (widget.storyUser.stories.isEmpty) return "";
    final firstStory = widget.storyUser.stories.first;
    final created = firstStory.createdAt;

    final now = DateTime.now();
    final difference = now.difference(created);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(created);
    }
  }

  void _deleteStory() {
    final story = widget.storyUser.stories[currentStoryIndex];
    // Delete logic here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Story deleted'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showViewersBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final viewers = widget.storyUser.stories[currentStoryIndex].viewers;
        return SizedBox(
          height: 400,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "Viewers (${viewers.length})",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: viewers.isEmpty
                    ? const Center(
                  child: Text(
                    'No viewers yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                )
                    : ListView.separated(
                  itemCount: viewers.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final viewer = viewers[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: viewer.imageUrl != null
                            ? NetworkImage(viewer.imageUrl!)
                            : null,
                        child: viewer.imageUrl == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(viewer.fullName),
                      subtitle: Text(viewer.phoneNumber),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildViewersWidget() {
    final currentStory = widget.storyUser.stories[currentStoryIndex];
    final viewersCount = currentStory.viewers.length;

    if (widget.isMe) {
      // For my story - always show the icon with count, and make it tappable
      return GestureDetector(
        onTap: _showViewersBottomSheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.remove_red_eye,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                viewersCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // For other users' stories - only show if there are viewers, and don't make it tappable
      if (viewersCount > 0) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.remove_red_eye,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                viewersCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.storyUser.stories.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No stories available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return GestureDetector(
      onTapDown: (details) {
        // Loading paytida tap ishlamasligi uchun
        if (_isLoading || !_isContentLoaded) return;

        final screenWidth = MediaQuery.of(context).size.width;
        final tapPosition = details.globalPosition.dx;

        if (tapPosition < screenWidth / 3) {
          _previousStory();
        } else if (tapPosition > screenWidth * 2 / 3) {
          _nextStory();
        } else {
          if (_isPaused) {
            _resumeStory();
          } else {
            _pauseStory();
          }
        }
      },
      onLongPressStart: (_) => _pauseStory(),
      onLongPressEnd: (_) => _resumeStory(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Story content
            PageView.builder(
              controller: _storyPageController,
              itemCount: widget.storyUser.stories.length,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                setState(() {
                  currentStoryIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final story = widget.storyUser.stories[index];
                return Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 15,
                  ),
                  child: _buildStoryContent(story),
                );
              },
            ),

            // Progress indicators
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 10,
              right: 10,
              child: Row(
                children: List.generate(
                  widget.storyUser.stories.length,
                      (index) => Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: index == currentStoryIndex
                          ? AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          return LinearProgressIndicator(
                            // Loading paytida progress 0 bo'ladi
                            value: _isLoading ? 0 : _progressAnimation.value,
                            backgroundColor: Colors.transparent,
                            valueColor:
                            const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          );
                        },
                      )
                          : Container(
                        decoration: BoxDecoration(
                          color: index < currentStoryIndex
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // User info overlay
            Positioned(
              top: MediaQuery.of(context).padding.top + 30,
              left: 10,
              right: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.green2,
                        backgroundImage: widget.storyUser.imageUrl != null
                            ? NetworkImage(widget.storyUser.imageUrl!)
                            : null,
                        child: widget.storyUser.imageUrl == null
                            ? Text(
                          widget.storyUser.fullName.isNotEmpty
                              ? widget.storyUser.fullName[0].toUpperCase()
                              : "?",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.storyUser.fullName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getFormattedTime(),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  PopupMenuButton<int>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Colors.white,
                    onSelected: (value) {
                      if (value == 1) {
                        showComingSoonDialog(context);
                      } else if (value == 2) {
                        _deleteStory();
                      }
                    },
                    itemBuilder: (context) => widget.isMe
                        ? [
                      PopupMenuItem(
                        value: 1,
                        child: Row(
                          children: const [
                            Icon(Icons.download, color: Colors.black54),
                            SizedBox(width: 10),
                            Text('Download'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 2,
                        child: Row(
                          children: const [
                            Icon(Icons.delete, color: Colors.redAccent),
                            SizedBox(width: 10),
                            Text('Delete',
                                style:
                                TextStyle(color: Colors.redAccent)),
                          ],
                        ),
                      ),
                    ]
                        : [
                      PopupMenuItem(
                        value: 1,
                        child: Row(
                          children: const [
                            Icon(Icons.download, color: Colors.black54),
                            SizedBox(width: 10),
                            Text('Download'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Viewers widget
            Positioned(
              bottom: 40,
              right: 20,
              child: _buildViewersWidget(),
            ),

            // Pause indicator
            if (_isPaused && !_isLoading)
              const Center(
                child: Icon(
                  Icons.pause,
                  color: Colors.white,
                  size: 80,
                ),
              ),

            // Loading indicator - faqat bir joyda ko'rsatiladi
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryContent(StoryModel story) {
    final isVideo = _isVideoFile(story.content);

    if (isVideo) {
      return _buildVideoContent(story);
    } else {
      return _buildImageContent(story);
    }
  }

  Widget _buildImageContent(StoryModel story) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Image.network(
        story.content,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            // Image yuklangan
            return child;
          }
          // Image yuklanmoqda, lekin biz loading markazda ko'rsatamiz
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 50,
                ),
                SizedBox(height: 10),
                Text(
                  'Rasm yuklanmadi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoContent(StoryModel story) {
    if (_videoController == null || !_isVideoInitialized) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
      );
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _storyTimer?.cancel();
    _progressAnimationController.dispose();
    _videoController?.removeListener(_videoListener);
    _videoController?.dispose();
    _storyPageController.dispose();
    super.dispose();
  }
}