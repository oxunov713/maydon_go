import 'dart:io';

import 'package:dio/dio.dart';
import 'package:maydon_go/src/common/model/story_model.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart';

import '../../model/bank_card_model.dart';
import '../../model/friend_model.dart';
import '../../model/main_model.dart';
import '../../model/stadium_model.dart';
import '../../model/time_slot_model.dart';
import '../shared_preference_service.dart';
import 'api_client.dart';

class UserService {
  final Dio dio;

  UserService(this.dio);

  Future<UserModel> getUser() async {
    try {
      final response = await dio.get(
        '/user/info',
      );
      return UserModel.fromJson(response.data);
    } on DioException {
      throw Exception("Foydalanuvchi ma'lumotlarini olishda xatolik!");
    }
  }

  Future<List<SubscriptionModel>> getOwnerSubscription() async {
    try {
      final response = await dio.get('/subscriptions/owner');
      List list = response.data;
      return list.map((json) => SubscriptionModel.fromJson(json)).toList();
    } on DioException {
      throw Exception("Foydalanuvchi ma'lumotlarini olishda xatolik!");
    }
  }

  Future<List<SubscriptionModel>> getClientSubscription() async {
    try {
      final response = await dio.get('/subscriptions/client');
      List list = response.data;
      return list.map((json) => SubscriptionModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception("Foydalanuvchi ma'lumotlarini olishda xatolik!");
    }
  }

  Future<List<BronModel>> getBookingsByStatus(String status) async {
    final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");
    final response =
        await pythonApi.dio.get("/user/get_bookings", queryParameters: {
      "booking_status": status,
    });

    if (response.statusCode == 200) {
      final List data = response.data as List;
      return data.map((e) => BronModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load $status bookings");
    }
  }

  Future<List<BankCard>> getUserDonation() async {
    try {
      final response = await dio.get('/donation/cards');
      List list = response.data;
      return list.map((json) => BankCard.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception("Foydalanuvchi ma'lumotlarini olishda xatolik!");
    }
  }

  //getAllUsers
  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await dio.get('/user/all/info');

      List<dynamic> jsonList = response.data; // JSON list
      return jsonList.map((json) => UserModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception("Foydalanuvchilar ma'lumotlarini olishda xatolik!");
    }
  }

  // Future<void> updateQuizIds({required int quizPackId}) async {
  //   try {
  //     // final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");
  //     // final response =
  //     //     await pythonApi.dio.put("/user/update_quiz_id", queryParameters: {
  //     //   "quiz_id": quizPackId,
  //     // });
  //     //
  //     // if (response.statusCode != 200 && response.statusCode != 201) {
  //     //   throw Exception("❌ Yuklashda xatolik: ${response.statusCode}");
  //     // }
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  Future<List<StoryUserModel>> getUserWithStories() async {
    try {
      final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");

      final response = await pythonApi.dio.get('/stories');

      if (response.statusCode == 200) {
        final data = response.data as List;

        // map qilamiz va faqat stories bo‘lganlarni qoldiramiz
        return data
            .map((json) => StoryUserModel.fromMap(json))
            .where((user) => user.stories.isNotEmpty) // <-- filter
            .toList();
      } else {
        throw Exception("Failed to load stories");
      }
    } on DioException catch (e) {
      throw Exception("Dio error: ${e.message}");
    }
  }

  /// Story upload
  Future<void> uploadStory({
    required File content,
    required int expireHours,
    required void Function(int sent, int total) onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        "content": await getMultipartFileWithMime(content),
        "expire_hours": expireHours,
      });
      final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");

      final response = await pythonApi.dio.post(
        "/story/upload",
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
            // "Authorization": "Bearer $token",
          },
        ),
        onSendProgress: onProgress, // ✅ progress kuzatish
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("❌ Yuklashda xatolik: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<StoryUserModel> getCurrentUserStory() async {
    try {
      final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");
      final response = await pythonApi.dio.get("/story/me");

      if (response.statusCode == 200) {
        final data = response.data as Map<String, Object?>;
        return StoryUserModel.fromMap(data);
      } else {
        throw Exception("Failed to load stories");
      }
    } on DioException catch (e) {
      throw Exception("Dio error: ${e.message}");
    }
  }

//getFriends
  Future<List<Friendship>> getFriends() async {
    try {
      final response = await dio.get('/friendship/get');

      List jsonList = response.data as List;
      return jsonList
          .map((json) => Friendship.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception("Friend ma'lumotlarini olishda xatolik!");
    }
  }

  Future<UserModel> addCoinsToUser(int userId, int amount) async {
    try {
      final response = await dio
          .post('/user/$userId/coins/add', queryParameters: {"amount": amount});

      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception("Ovoz berishda xatolik!");
    }
  }

  Future<UserModel> updateUserInfo({required String name}) async {
    try {
      final response = await dio.post('/user/update', data: {
        "fullName": name,
      });
      return UserModel.fromJson(response.data);
    } on DioException {
      throw Exception("Foydalanuvchi ma'lumotlarini olishda xatolik!");
    }
  } //Add to friends

//Add to favourites
  Future<void> addToFav({required int stadiumId}) async {
    try {
      await dio
          .post("/user/favourites", queryParameters: {'stadiumId': stadiumId});
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data;
      }

      throw Exception('fav davomida xatolik yuz berdi.');
    }
  }

  Future addToFriends({required int userId}) async {
    try {
      final response = await dio
          .post("/friendship/add", queryParameters: {"friendId": userId});

      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data;
      } else {
        throw Exception('Fav davomida xatolik yuz berdi: ${e.toString()}');
      }
    }
  }

  Future<void> removeFromFav({required int stadiumId}) async {
    try {
      final response = await dio.delete("/user/favourites/$stadiumId/remove");
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data;
      }
      throw Exception('fav davomida xatolik yuz berdi.');
    }
  }

//Get favourites
  Future<List<StadiumDetail>> getFavourites() async {
    try {
      final response = await dio.get('/user/favourites');

      // Agar `data` null bo‘lsa, bo‘sh list qaytaramiz
      if (response.data == null) {
        return [];
      }

      // Agar `response.data` `List` formatida bo‘lmasa, bo‘sh list qaytaramiz
      if (response.data is! List) {
        return [];
      }

      // Stadionlarni JSON dan obyektga o‘girish
      final List<StadiumDetail> stadiums = (response.data as List)
          .map((item) => StadiumDetail.fromJson(item))
          .toList();

      return stadiums;
    } on DioException catch (e) {
      // Agar status kodi 404 bo‘lsa, bo‘sh list qaytaramiz (xatolik emas)
      if (e.response?.statusCode == 404) {
        return [];
      }

      throw Exception('Error fetching stadiums: ${e.message}');
    } catch (e) {
      throw Exception('Error fetching stadiums: $e');
    }
  }

//Remove friends
  Future removeFromFriends({required int userId}) async {
    try {
      final response = await dio.delete("/friendship/$userId/remove");

      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data;
      } else {
        throw Exception('Fav davomida xatolik yuz berdi: ${e.toString()}');
      }
    }
  }

  Future<void> saveTokenToBackend(
      {required String token, required int userId}) async {
    try {
      final pythonApi = ApiClient(baseUrl: "https://python.maydongo.uz");
      final response = await pythonApi.dio.post(
        '/tokens/create',
        data: {"user_id": userId, "token": token},
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("❌ Yuklashda xatolik: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }
}

Future<MultipartFile> getMultipartFileWithMime(File file) async {
  final mimeType =
      lookupMimeType(file.path); // Masalan: image/jpeg yoki video/mp4
  if (mimeType == null) {
    throw Exception("Fayl turini aniqlab bo‘lmadi");
  }
  final splitMime = mimeType.split('/');
  return await MultipartFile.fromFile(
    file.path,
    filename: basename(file.path),
    contentType: DioMediaType(splitMime[0], splitMime[1]),
  );
}
