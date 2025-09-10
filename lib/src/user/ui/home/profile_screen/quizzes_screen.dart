import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:maydon_go/src/common/router/app_routes.dart';
import 'package:maydon_go/src/common/style/app_colors.dart';
import 'package:maydon_go/src/common/tools/language_extension.dart';

import '../../../../common/model/quiz_model.dart';
import '../../../bloc/quizzes_cubit/quizzes_cubit.dart';
import '../../../bloc/quizzes_cubit/quizzes_state.dart';

import 'package:flutter/cupertino.dart';

class QuizzesPage extends StatelessWidget {
  const QuizzesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuizPackCubit()..fetchQuizzes(),
      child: Scaffold(
        backgroundColor: AppColors.white2,
        appBar: AppBar(
          title: Text(
            context.lan.quizzes,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: AppColors.green,
        ),
        body: const SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: QuizzesContent(),
          ),
        ),
      ),
    );
  }
}

class QuizzesContent extends StatelessWidget {
  const QuizzesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizPackCubit, QuizzesState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildStateContent(context, state),
        );
      },
    );
  }

  Widget _buildStateContent(BuildContext context, QuizzesState state) {
    switch (state.runtimeType) {
      case QuizzesLoading:
        return const LoadingWidget();

      case QuizzesError:
        return ErrorStateWidget(
          message: (state as QuizzesError).message,
          onRetry: () => context.read<QuizPackCubit>().fetchQuizzes(),
        );

      case QuizzesLoaded:
        final loadedState = state as QuizzesLoaded;
        return loadedState.quizPacks.isEmpty
            ? EmptyStateWidget(
                onRefresh: () => context.read<QuizPackCubit>().fetchQuizzes(),
              )
            : QuizzesListView(
                quizPacks: loadedState.quizPacks,
              );

      default:
        return const Center(
          child: Text("Initializing..."),
        );
    }
  }
}

class QuizzesListView extends StatelessWidget {
  final List<QuizPack> quizPacks;

  const QuizzesListView({
    super.key,
    required this.quizPacks,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.blue,
      onRefresh: () => context.read<QuizPackCubit>().fetchQuizzes(),
      child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: quizPacks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final quiz = quizPacks[index];

            return FutureBuilder<List<int>>(
              future: context.read<QuizPackCubit>().getSolvedQuizIds(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink(); // yoki loader qo‘ysa bo‘ladi
                }

                final solvedQuizIds = snapshot.data ?? [];

                return QuizCard(
                  quiz: quiz,
                  solvedQuizIds: solvedQuizIds,
                  onTap: () => _navigateToQuizDetail(context, quiz),
                );
              },
            );
          }),
    );
  }

  void _navigateToQuizDetail(
    BuildContext context,
    QuizPack quiz,
  ) {
    try {
      if (quiz.isCompleted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ✅ Dekorativ ikonka
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.greenDark, width: 2),
                    ),
                    child: const Icon(
                      Icons.lock,
                      size: 48,
                      color: AppColors.greenDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ✅ Matnlar
                  Text(
                    "Bu quizni allaqachon yechib bo‘lgansiz",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.main,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Qaytadan urinib ko‘rishingiz mumkin emas,\nlekin yangi quizlarni sinab ko‘ring!",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.secondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ✅ Tugma
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenDark,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "OK",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      } else {
        // ✅ Hali yechilmagan bo‘lsa detail page ga o‘tamiz
        context.pushNamed(
          AppRoutes.quizDetail,
          extra: {
            "quizId": quiz.id,
            "packName": quiz.name,
          },
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open quiz: ${quiz.name}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator.adaptive(
            valueColor: AlwaysStoppedAnimation(AppColors.blue),
          ),
          SizedBox(height: 16),
          Text(
            "Loading quizzes...",
            style: TextStyle(
              fontSize: 16,
              color: AppColors.grey4,
            ),
          ),
        ],
      ),
    );
  }
}

class QuizCard extends StatelessWidget {
  final QuizPack quiz;
  final VoidCallback onTap;
  final List<int> solvedQuizIds; // ✅ yechilgan quiz packlar ro‘yxati

  const QuizCard({
    super.key,
    required this.quiz,
    required this.onTap,
    required this.solvedQuizIds,
  });

  @override
  Widget build(BuildContext context) {
    final difficultyInfo = _getDifficultyInfo(quiz.difficultyLevel);
    final estimatedCoins = context.read<QuizPackCubit>().calculateReward(quiz);
    final isSolved = quiz.isCompleted;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: AppColors.white,
      shadowColor: Colors.black.withOpacity(0.1),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        splashColor: AppColors.blue.withOpacity(0.1),
        highlightColor: AppColors.blue.withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.white,
                AppColors.mint.withOpacity(0.1),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(difficultyInfo),
              const SizedBox(height: 16),
              _buildFooter(estimatedCoins, isSolved),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(DifficultyInfo difficultyInfo) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quiz.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkBlue,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        DifficultyBadge(
          difficulty: quiz.difficultyLevel ?? "Easy",
          color: difficultyInfo.color,
          textColor: difficultyInfo.textColor,
        ),
      ],
    );
  }

  Widget _buildFooter(int estimatedCoins, bool isSolved) {
    return Row(
      children: [
        InfoChip(
          icon: CupertinoIcons.question_circle,
          text: "${quiz.quizzes.length} questions",
          color: AppColors.blue,
        ),
        const SizedBox(width: 8),
        InfoChip(
          icon: CupertinoIcons.money_dollar_circle,
          text: "$estimatedCoins coins",
          color: AppColors.greenDark,
        ),
        const Spacer(),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isSolved ? Colors.grey : AppColors.blue, // ✅ rang farqli
            shape: BoxShape.circle,
          ),
          child: Icon(
            isSolved ? Icons.lock : Icons.arrow_forward,
            color: Colors.white,
            size: 18,
          ),
        ),
      ],
    );
  }

  DifficultyInfo _getDifficultyInfo(String? difficulty) {
    switch (difficulty?.toLowerCase()) {
      case 'easy':
        return DifficultyInfo(
          color: AppColors.greenLight,
          textColor: AppColors.greenDark,
        );
      case 'medium':
        return DifficultyInfo(
          color: const Color(0xFFFFF0C8),
          textColor: const Color(0xFF9C6D08),
        );
      case 'hard':
        return DifficultyInfo(
          color: const Color(0xFFFFE0E0),
          textColor: const Color(0xFFC62828),
        );
      default:
        return DifficultyInfo(
          color: Colors.grey.shade100,
          textColor: Colors.grey.shade700,
        );
    }
  }
}

class InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const InfoChip({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class DifficultyBadge extends StatelessWidget {
  final String difficulty;
  final Color color;
  final Color textColor;

  const DifficultyBadge({
    super.key,
    required this.difficulty,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: textColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Text(
        difficulty,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle,
              size: 64,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              "Oops!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                "Try Again",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final VoidCallback onRefresh;

  const EmptyStateWidget({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.square_list,
              size: 80,
              color: AppColors.grey4.withOpacity(0.6),
            ),
            const SizedBox(height: 20),
            const Text(
              "No Quizzes Yet",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Check back later for new challenges!",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                "Refresh",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DifficultyInfo {
  final Color color;
  final Color textColor;

  DifficultyInfo({
    required this.color,
    required this.textColor,
  });
}
