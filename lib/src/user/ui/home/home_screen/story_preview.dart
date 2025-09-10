import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maydon_go/src/user/bloc/my_club_cubit/my_club_cubit.dart';
import 'package:video_player/video_player.dart';

import '../../../../common/style/app_colors.dart';
import '../../../bloc/story_cubit/story_cubit.dart';
import '../../../bloc/story_cubit/story_state.dart';

class StoryPreviewScreen extends StatelessWidget {
  const StoryPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoryCubit, StoryState>(
      builder: (context, state) {
        if (state.file == null) {
          return const Scaffold(
            body: Center(
              child: Text(
                "Hech qanday media tanlanmagan",
                style: TextStyle(fontSize: 16, color: AppColors.darkGrey),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            title: Text("Yangi hikoya"),
          ),
          body: Stack(
            children: [
              // Media content (to'liq ekran)
              Positioned.fill(
                child: state.isVideo
                    ? VideoPlayerWidget(file: state.file!)
                    : Image.file(
                        state.file!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
              ),

              // Bottom controls panel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.black.withOpacity(0.4),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isSmall =
                            constraints.maxWidth < 360; // kichik ekranlarda

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                /// Muddati (flex qilamiz)
                                Flexible(
                                  flex: isSmall ? 2 : 3,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: AppColors.green.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Icon(Icons.schedule,
                                            color: AppColors.green, size: 18),
                                        if (!isSmall) ...[
                                          const Text(
                                            "Muddati:",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        DropdownButtonHideUnderline(
                                          child: DropdownButton<int>(
                                            dropdownColor: Colors.grey[900],
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            value: state.expireHours,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            icon: Icon(
                                                Icons.keyboard_arrow_down,
                                                color: AppColors.green),
                                            items: const [
                                              DropdownMenuItem(
                                                  value: 6,
                                                  child: Text("6 soat")),
                                              DropdownMenuItem(
                                                  value: 12,
                                                  child: Text("12 soat")),
                                              DropdownMenuItem(
                                                  value: 24,
                                                  child: Text("1 kun")),
                                              DropdownMenuItem(
                                                  value: 48,
                                                  child: Text("2 kun")),
                                            ],
                                            onChanged: (value) {
                                              if (value != null) {
                                                context
                                                    .read<StoryCubit>()
                                                    .setExpireHours(value);
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                /// Yuklash tugmasi (always expand)
                                Expanded(
                                  flex: 2,
                                  child: SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.green,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                        ),
                                      ),
                                      onPressed: state.isUploading
                                          ? null
                                          : () async {
                                              // dialog ko‘rsatamiz
                                              showUploadDialog(context);

                                              // yuklashni boshlaymiz
                                              await context
                                                  .read<StoryCubit>()
                                                  .uploadStory();

                                              // yuklash tugagach dialog yopiladi
                                              if (context.mounted) {
                                                Navigator.pop(context);
                                                context
                                                    .read<MyClubCubit>()
                                                    .loadData();
                                                Navigator.pop(
                                                    context); // preview screen yopiladi
                                              }
                                            },
                                      child: state.isUploading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Text(
                                              "Yuklash",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final File file;

  const VideoPlayerWidget({super.key, required this.file});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _showControls = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.play();
          _controller.setLooping(true);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
      _showControls = !_controller.value.isPlaying;
    });

    // Hide controls after 3 seconds
    if (!_controller.value.isPlaying) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _controller.value.isPlaying) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _controller.value.isInitialized
        ? GestureDetector(
            onTap: _togglePlayPause,
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller),

                      // Play/Pause overlay
                      if (_showControls || !_controller.value.isPlaying)
                        AnimatedOpacity(
                          opacity: _showControls || !_controller.value.isPlaying
                              ? 1.0
                              : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Icon(
                              _controller.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 48,
                              color: Colors.white,
                            ),
                          ),
                        ),

                      // Progress indicator
                      Positioned(
                        top: 20,
                        left: 20,
                        right: 20,
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          padding: EdgeInsets.symmetric(horizontal: 50),
                          colors: VideoProgressColors(
                            playedColor: AppColors.green,
                            bufferedColor: Colors.white.withOpacity(0.3),
                            backgroundColor: Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        : Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.green,
              ),
            ),
          );
  }
}

Future<void> showUploadDialog(BuildContext context) async {
  return showDialog(
    context: context,
    barrierDismissible: false, // foydalanuvchi o‘zi yopib yuborolmaydi
    builder: (ctx) {
      return BlocBuilder<StoryCubit, StoryState>(
        builder: (context, state) {
          return AlertDialog(
            backgroundColor: Colors.black87,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Yuklanmoqda...",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: state.uploadProgress / 100,
                  color: AppColors.green,
                  backgroundColor: Colors.white24,
                ),
                const SizedBox(height: 12),
                Text(
                  "${state.uploadProgress}%",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
