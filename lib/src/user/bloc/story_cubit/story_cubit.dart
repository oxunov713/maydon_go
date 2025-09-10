import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maydon_go/src/common/service/api/api_client.dart';
import '../../../common/service/api/user_service.dart';
import 'story_state.dart';

class StoryCubit extends Cubit<StoryState> {
  StoryCubit() : super(StoryState());

  final _apiService = UserService(ApiClient().dio);

  void setFile(File file, {required bool isVideo}) {
    emit(state.copyWith(file: file, isVideo: isVideo));
  }

  void setExpireHours(int hours) {
    emit(state.copyWith(expireHours: hours));
  }

  Future<void> uploadStory() async {
    if (state.file == null) return;

    emit(state.copyWith(isUploading: true, uploadProgress: 0));

    try {
      await _apiService.uploadStory(
        content: state.file!,
        expireHours: state.expireHours,
        onProgress: (sent, total) {
          final percent = total > 0 ? ((sent / total) * 100).floor() : 0;
          emit(state.copyWith(uploadProgress: percent));
        },
      );

      emit(state.copyWith(isUploading: false, file: null, uploadProgress: 100));
    } catch (e) {
      emit(state.copyWith(isUploading: false, uploadProgress: 0));
    }
  }
}
