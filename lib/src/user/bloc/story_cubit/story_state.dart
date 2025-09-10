import 'dart:io';

class StoryState {
  final File? file;
  final bool isVideo;
  final bool isUploading;
  final int expireHours;
  final int uploadProgress; // 0 - 100

  StoryState({
    this.file,
    this.isVideo = false,
    this.isUploading = false,
    this.expireHours = 24,
    this.uploadProgress = 0,
  });

  StoryState copyWith({
    File? file,
    bool? isVideo,
    bool? isUploading,
    int? expireHours,
    int? uploadProgress,
  }) {
    return StoryState(
      file: file ?? this.file,
      isVideo: isVideo ?? this.isVideo,
      isUploading: isUploading ?? this.isUploading,
      expireHours: expireHours ?? this.expireHours,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }
}
