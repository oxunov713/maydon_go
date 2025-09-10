import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maydon_go/src/common/service/api/api_client.dart';
import 'package:maydon_go/src/common/service/api/common_service.dart';
import 'package:maydon_go/src/common/service/api/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../common/model/quiz_model.dart';
import 'quizzes_state.dart';

class QuizPackCubit extends Cubit<QuizzesState> {
  QuizPackCubit() : super(QuizzesInitial());

  Timer? _questionTimer;
  final CommonService _apiService = CommonService(ApiClient().dio);
  final UserService _userService = UserService(ApiClient().dio);

  late int userId;
  bool _disposed = false;

  // Constants for better maintainability
  static const int _questionTimeMs = 30000;
  static const int _timerIntervalMs = 100;
  static const int _baseCoinsPerQuestion = 10; // Reduced from 5000
  static const int _maxRetryAttempts = 3;

  static const _solvedQuizKey = "solved_quiz_ids";

  // ✅ Quiz pack id’larini olish
  Future<List<int>> getSolvedQuizIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_solvedQuizKey) ?? [];
    return ids.map(int.parse).toList();
  }

  // ✅ Quiz pack id’ini qo‘shish
  Future<void> addSolvedQuizId(int packId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_solvedQuizKey) ?? [];
    if (!ids.contains(packId.toString())) {
      ids.add(packId.toString());
      await prefs.setStringList(_solvedQuizKey, ids);
    }
  }

  // ✅ Quiz pack yechilganmi-yo‘qmi tekshirish
  Future<bool> isQuizSolved(int packId) async {
    final ids = await getSolvedQuizIds();
    return ids.contains(packId);
  }

  Future<void> fetchQuizzes() async {
    if (_disposed) return;

    emit(QuizzesLoading());

    int attempts = 0;
    while (attempts < _maxRetryAttempts) {
      try {
        final List<QuizPack> quizPacks = await _apiService
            .getQuizWithPacks()
            .timeout(const Duration(seconds: 10));

        // ✅ Local solved ids
        final solvedIds = await getSolvedQuizIds();

        // ✅ endi har bir pack’ga flag qo‘shib qaytaramiz
        final updated = quizPacks.map((p) {
          return p.copyWith(
            isCompleted: solvedIds.contains(p.id),
          );
        }).toList();

        if (!_disposed) {
          emit(QuizzesLoaded(quizPacks: updated));
        }
        return;
      } catch (e) {
        attempts++;
        if (attempts >= _maxRetryAttempts) {
          if (!_disposed) {
            emit(QuizzesError(message: _getErrorMessage(e)));
          }
          return;
        }
        await Future.delayed(Duration(seconds: math.pow(2, attempts).toInt()));
      }
    }
  }


  Future<void> loadQuizPack({
    required int quizPackId,
    required int userId,
  }) async {
    if (_disposed) return;

    emit(QuizPackLoading());

    try {
      final quizPack = await _apiService
          .getQuizPack(quizPackId: quizPackId)
          .timeout(const Duration(seconds: 10));

      // Validate quiz pack
      if (quizPack.quizzes.isEmpty) {
        if (!_disposed) {
          emit(QuizzesError(message: 'Quiz pack is empty'));
        }
        return;
      }

      this.userId = userId;

      if (!_disposed) {
        emit(QuizPackLoaded(quizPack: quizPack));
      }
    } catch (e) {
      if (!_disposed) {
        emit(QuizzesError(message: _getErrorMessage(e)));
      }
    }
  }

  Future<void> startQuiz() async {
    if (_disposed || state is! QuizPackLoaded) return;

    final quizPack = (state as QuizPackLoaded).quizPack;

    // Double check for safety
    if (quizPack.quizzes.isEmpty) {
      emit(QuizzesError(message: 'No questions available'));
      return;
    }

    try {
      emit(QuizInProgress(
        quizPack: quizPack,
        currentQuiz: quizPack.quizzes.first,
        currentQuestionIndex: 0,
        totalQuestions: quizPack.quizzes.length,
        timeLeft: _questionTimeMs,
        totalTime: _questionTimeMs,
        selectedAnswer: null,
        selectedAnswers: {},
      ));

      _startQuestionTimer(quizPack);
    } catch (e) {
      if (!_disposed) {
        emit(QuizzesError(message: 'Failed to start quiz: ${e.toString()}'));
      }
    }
  }

  void selectAnswer(Answer answer) {
    if (_disposed || state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;

    // Prevent multiple selections
    if (currentState.selectedAnswer != null) return;

    try {
      emit(currentState.copyWith(
        selectedAnswer: answer,
        selectedAnswers: {
          ...currentState.selectedAnswers,
          currentState.currentQuestionIndex: answer,
        },
      ));

      _questionTimer?.cancel();
    } catch (e) {
      // Handle error silently or emit error state if needed
      print('Error selecting answer: $e');
    }
  }

  void moveToNextQuestion(QuizPack quizPack) {
    if (_disposed || state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;
    final nextIndex = currentState.currentQuestionIndex + 1;

    _questionTimer?.cancel();

    try {
      if (nextIndex < currentState.totalQuestions &&
          nextIndex < quizPack.quizzes.length) {
        emit(currentState.copyWith(
          currentQuiz: quizPack.quizzes[nextIndex],
          currentQuestionIndex: nextIndex,
          timeLeft: _questionTimeMs,
          selectedAnswer: null,
        ));
        _startQuestionTimer(quizPack);
      } else {
        _finishQuiz(quizPack);
      }
    } catch (e) {
      if (!_disposed) {
        emit(QuizzesError(
            message: 'Error moving to next question: ${e.toString()}'));
      }
    }
  }

  Future<void> _finishQuiz(QuizPack quizPack) async {
    if (_disposed || state is! QuizInProgress) return;

    final currentState = state as QuizInProgress;

    try {
      int correctAnswers = 0;

      // Calculate correct answers safely
      for (final entry in currentState.selectedAnswers.entries) {
        final index = entry.key;
        final answer = entry.value;

        if (index >= 0 && index < quizPack.quizzes.length) {
          final question = quizPack.quizzes[index];
          final isCorrect = question.answers
              .any((a) => a.answerText == answer.answerText && (a.correct));

          if (isCorrect) {
            correctAnswers++;
          }
        }
      }

      // Calculate coins with improved logic
      final coins = _calculateCoins(correctAnswers, currentState.totalQuestions,
          quizPack.difficultyLevel);

      // Add coins to user with error handling
      try {
        await _userService
            .addCoinsToUser(userId, coins)
            .timeout(const Duration(seconds: 10));
        // await _userService.updateQuizIds(quizPackId: quizPack.id);
        await addSolvedQuizId(quizPack.id);
      } catch (e) {
        print('Failed to add coins to user: $e');
      }

      if (!_disposed) {
        emit(QuizFinished(
          quizPack: quizPack,
          correctAnswers: correctAnswers,
          totalQuestions: currentState.totalQuestions,
          difficulty: quizPack.difficultyLevel ?? 'Easy',
          difficultyMultiplier:
              _getMultiplierForDifficulty(quizPack.difficultyLevel),
          earnedCoins: coins,
        ));
      }
    } catch (e) {
      if (!_disposed) {
        emit(QuizzesError(message: 'Error finishing quiz: ${e.toString()}'));
      }
    }
  }

  // Improved coin calculation with more realistic values
  int _calculateCoins(
      int correctAnswers, int totalQuestions, String? difficultyLevel) {
    if (correctAnswers < 0 || totalQuestions <= 0) return 0;

    final baseReward = correctAnswers * _baseCoinsPerQuestion;
    final difficultyMultiplier = _getMultiplierForDifficulty(difficultyLevel);

    // Bonus for perfect score
    final perfectBonus =
        (correctAnswers == totalQuestions) ? (baseReward * 0.5).toInt() : 0;

    // Completion bonus
    final completionBonus = (correctAnswers > 0) ? 5 : 0;

    final totalCoins =
        ((baseReward * difficultyMultiplier) + perfectBonus + completionBonus)
            .toInt();

    return math.max(0, totalCoins); // Ensure non-negative
  }

  // Simplified reward calculation for display purposes
  int calculateReward(QuizPack pack) {
    return _calculateCoins(
        pack.quizzes.length, pack.quizzes.length, pack.difficultyLevel);
  }

  double _getMultiplierForDifficulty(String? difficulty) {
    switch (difficulty?.toLowerCase().trim()) {
      case 'easy':
        return 1.0;
      case 'medium':
        return 1.5; // Reduced from 2.0
      case 'hard':
        return 2.0; // Reduced from 3.0
      default:
        return 1.0;
    }
  }

  void _startQuestionTimer(QuizPack quizPack) {
    _questionTimer?.cancel();

    _questionTimer =
        Timer.periodic(const Duration(milliseconds: _timerIntervalMs), (timer) {
      if (_disposed || state is! QuizInProgress) {
        timer.cancel();
        return;
      }

      final currentState = state as QuizInProgress;
      final newTimeLeft = math.max(0, currentState.timeLeft - _timerIntervalMs);

      try {
        if (newTimeLeft > 0) {
          emit(currentState.copyWith(timeLeft: newTimeLeft));
        } else {
          timer.cancel();
          moveToNextQuestion(quizPack);
        }
      } catch (e) {
        timer.cancel();
        if (!_disposed) {
          emit(QuizzesError(message: 'Timer error: ${e.toString()}'));
        }
      }
    });
  }

  String _getErrorMessage(dynamic error) {
    if (error is TimeoutException) {
      return 'Request timeout. Please check your internet connection.';
    } else if (error.toString().contains('SocketException')) {
      return 'No internet connection. Please check your network.';
    } else if (error.toString().contains('FormatException')) {
      return 'Invalid data format received from server.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }

  // Add method to safely restart quiz
  void restartQuiz() {
    _questionTimer?.cancel();
    if (state is QuizFinished || state is QuizzesError) {
      final lastQuizPack = _getLastQuizPack();
      if (lastQuizPack != null) {
        startQuiz();
      }
    }
  }

  QuizPack? _getLastQuizPack() {
    final currentState = state;
    if (currentState is QuizFinished) {
      return currentState.quizPack;
    } else if (currentState is QuizInProgress) {
      return currentState.quizPack;
    } else if (currentState is QuizPackLoaded) {
      return currentState.quizPack;
    }
    return null;
  }

  @override
  Future<void> close() {
    _disposed = true;
    _questionTimer?.cancel();
    return super.close();
  }
}
