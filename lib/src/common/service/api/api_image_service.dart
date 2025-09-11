import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class ApiImageService {
  final Dio dio;

  ApiImageService(this.dio);

  Future<void> addStadiumImages(int stadiumId, List<XFile> images) async {
    try {
      FormData formData = FormData();

      final random = Random();

      for (var image in images) {
        // Fayl extension (masalan .jpg yoki .png)
        final ext = path.extension(image.path);

        // Unikal nom: stadiumId + vaqt + random
        final uniqueName =
            'stadium_${stadiumId}_${DateTime.now().millisecondsSinceEpoch}_${random.nextInt(100000)}$ext';

        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(image.path, filename: uniqueName),
        ));
      }

      final response =
          await dio.post('/stadium/$stadiumId/add-image', data: formData);

      if (response.statusCode == 200) {
        print('Rasmlar muvaffaqiyatli yuklandi');
      } else {
        throw Exception('Rasmlarni yuklashda xatolik: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Tarmoq xatosi: ${e.message}');
    } catch (e) {
      throw Exception('Rasmlarni yuklashda xatolik: ${e.toString()}');
    }
  }

  Future<String> uploadProfileImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file":
            await MultipartFile.fromFile(imageFile.path, filename: fileName),
      });

      Response response = await dio.post(
        "/user/img/update",
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception("Image upload failed");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }
}
