import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../common/model/story_model.dart';
import '../../../../common/tools/language_extension.dart';
import '../../../../common/constants/config.dart';
import '../../../../common/router/app_routes.dart';
import '../../../../common/style/app_colors.dart';
import '../../../../common/widgets/club_card.dart';
import '../../../../common/widgets/create_club.dart';
import '../../../../common/widgets/custom_coin.dart';
import '../../../../common/widgets/premium_widget.dart';
import '../../../../common/widgets/story_avatar.dart';
import '../../../bloc/my_club_cubit/fab_visibility_cubit.dart';
import '../../../bloc/my_club_cubit/my_club_cubit.dart';
import '../../../bloc/story_cubit/story_cubit.dart';
import 'messages_screen.dart';
import 'story_preview.dart';

class MyClubScreen extends StatefulWidget {
  const MyClubScreen({super.key});

  @override
  State<MyClubScreen> createState() => _MyClubScreenState();
}

class _MyClubScreenState extends State<MyClubScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final fabCubit = context.read<FabVisibilityCubit>();
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      fabCubit.hide();
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      fabCubit.show();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: AppColors.white2,
      appBar: AppBar(
        title: Text(context.lan.appName),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
              onPressed: () {
                showSearch(
                  context: context,
                  delegate: UserSearchDelegate(
                    context.read<MyClubCubit>(),
                  ),
                );
              },
              icon: Icon(Icons.person_add_alt_rounded))
        ],
      ),
      floatingActionButton: BlocBuilder<FabVisibilityCubit, bool>(
        builder: (context, isVisible) {
          return AnimatedSlide(
            offset: isVisible ? Offset.zero : const Offset(0, 2),
            duration: const Duration(milliseconds: 300),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isVisible ? 1 : 0,
              child: FloatingActionButton(
                heroTag: "heroTegFAB",
                backgroundColor: AppColors.green3,
                onPressed: () {
                  context.pushNamed(AppRoutes.messages);
                },
                child: const Icon(
                  Icons.chat,
                  color: AppColors.white,
                ),
              ),
            ),
          );
        },
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<MyClubCubit>().loadData(),
        color: AppColors.green,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
          child: BlocBuilder<MyClubCubit, MyClubState>(
            builder: (context, state) {
              if (state is MyClubLoaded) {
                return CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    //Friends

                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          itemCount: state.stories.length + 1,
                          // 1 ta "Your Story" + do'stlar
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Column(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      if (state.myStory.stories.isNotEmpty) {
                                        context.pushNamed(
                                          AppRoutes.story,
                                          extra: {
                                            "stories": <StoryUserModel>[],
                                            "index": 0,
                                            "myStory": state.myStory,
                                          },
                                        );
                                      }
                                    },
                                    child: Stack(
                                      alignment: Alignment.bottomRight,
                                      children: [
                                        // Outer circle with conditional color
                                        buildStoryAvatar(
                                          hasSeenStory:
                                              state.myStory.stories.isEmpty,
                                          imageUrl: state.myStory.imageUrl,
                                          fullName: state.myStory.fullName,
                                        ),
                                        // Plus button
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: InkWell(
                                            onTap: () async {
                                              final picker = ImagePicker();
                                              showModalBottomSheet(
                                                context: context,
                                                backgroundColor: Colors.white,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                    top: Radius.circular(20),
                                                  ),
                                                ),
                                                builder: (sheetContext) {
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 20,
                                                        horizontal: 16),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 40,
                                                          height: 4,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey.shade300,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 20),
                                                        const Text(
                                                          'Add to Your Story',
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 16),
                                                        ListTile(
                                                          leading: const Icon(
                                                              Icons
                                                                  .photo_library,
                                                              color: AppColors
                                                                  .green),
                                                          title: const Text(
                                                              'Pick Image from Gallery'),
                                                          onTap: () async {
                                                            final XFile? image =
                                                                await picker.pickImage(
                                                                    source: ImageSource
                                                                        .gallery);
                                                            if (image != null &&
                                                                context
                                                                    .mounted) {
                                                              context
                                                                  .read<
                                                                      StoryCubit>()
                                                                  .setFile(
                                                                      File(image
                                                                          .path),
                                                                      isVideo:
                                                                          false);
                                                              Navigator.pop(
                                                                  sheetContext);
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (_) =>
                                                                      const StoryPreviewScreen(),
                                                                ),
                                                              );
                                                            }
                                                          },
                                                        ),
                                                        ListTile(
                                                          leading: const Icon(
                                                              Icons.videocam,
                                                              color: AppColors
                                                                  .green),
                                                          title: const Text(
                                                              'Pick Video from Gallery'),
                                                          onTap: () async {
                                                            final XFile? video =
                                                                await picker.pickVideo(
                                                                    source: ImageSource
                                                                        .gallery);
                                                            if (video != null &&
                                                                context
                                                                    .mounted) {
                                                              context
                                                                  .read<
                                                                      StoryCubit>()
                                                                  .setFile(
                                                                      File(video
                                                                          .path),
                                                                      isVideo:
                                                                          true);
                                                              Navigator.pop(
                                                                  sheetContext);
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (_) =>
                                                                      const StoryPreviewScreen(),
                                                                ),
                                                              );
                                                            }
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: Container(
                                              width: 20,
                                              height: 20,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: (state.myStory.stories
                                                          .isNotEmpty)
                                                      ? AppColors.green
                                                      : Colors.blueAccent,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.add,
                                                size: 16,
                                                color: (state.myStory.stories
                                                        .isNotEmpty)
                                                    ? AppColors.green
                                                    : Colors.blueAccent,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    "Your Story",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              );
                            }
                            // === Friend's Stories ===
                            final storyUser = state
                                .stories[index - 1]; // <-- stories dan olamiz

                            return GestureDetector(
                              onTap: () {
                                context.pushNamed(
                                  AppRoutes.story,
                                  extra: {
                                    "stories": state.stories,
                                    "index": index - 1,
                                  },
                                );
                              },
                              child: Column(
                                children: [
                                  buildStoryAvatar(
                                    hasSeenStory: false,
                                    // modeldan kelishi mumkin
                                    imageUrl: storyUser.imageUrl,
                                    fullName: storyUser.fullName,
                                  ),
                                  const SizedBox(height: 5),
                                  SizedBox(
                                    width: 70,
                                    child: Text(
                                      storyUser.fullName ?? "No Name",
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    //Clubs
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 15, right: 5),
                        child: Text(
                          "Your clubs",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.4,
                        child: state.clubs.isEmpty
                            ? Center(
                                child: GestureDetector(
                                  onTap: () => showCreateClubDialog(context),
                                  child: DottedBorder(
                                    borderType: BorderType.RRect,
                                    radius: Radius.circular(16),
                                    color: Colors.grey,
                                    dashPattern: [6, 3],
                                    child: Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.6, // Kattaroq qilish
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.2,
                                      padding: EdgeInsets.all(16),
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children:  [
                                            Icon(Icons.add,
                                                size: 40, color: Colors.grey),
                                            SizedBox(height: 12),
                                            Text(
                                              context.lan.noClubsYet,
                                              style: TextStyle(fontSize: 14),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                separatorBuilder: (context, index) =>
                                    const SizedBox(width: 16),
                                itemCount: state.clubs.length + 1,
                                itemBuilder: (context, index) {
                                  if (index < state.clubs.length) {
                                    final club = state.clubs[index];
                                    final isOwnedByUser =
                                        club.ownerId == state.user.id;
                                    final visibleFriends =
                                        club.members.take(3).toList();

                                    final remainingFriends =
                                        club.members.length > 3
                                            ? club.members.length - 3
                                            : 0;

                                    return ClubCard(
                                      visibleFriends: visibleFriends,
                                      remainingFriends: remainingFriends,
                                      index: index,
                                      state: state,
                                      imageUrl: club.imageUrl,
                                      isOwnedByUser: isOwnedByUser,
                                      clubId: club.id,
                                      chatId: club.chatId,
                                    );
                                  } else {
                                    // Bu holatda index == state.clubs.length, ya'ni oxirgi "Create Club" item
                                    return GestureDetector(
                                      onTap: () =>
                                          showCreateClubDialog(context),
                                      child: DottedBorder(
                                        borderType: BorderType.RRect,
                                        radius: Radius.circular(16),
                                        color: Colors.grey,
                                        dashPattern: [6, 3],
                                        child: Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.3,
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.add,
                                                    size: 40,
                                                    color: Colors.grey),
                                                SizedBox(height: 8),
                                                Text(context.lan.createClub,
                                                    style: TextStyle(
                                                        fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                      ),
                    ),
                    //LiderBoard
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 15, top: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "World ranking",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                            TextButton(
                              onPressed: () =>
                                  context.pushNamed(AppRoutes.coinsRanking),
                              child: Text(
                                "Barchasi",
                                style: TextStyle(
                                    fontSize: 15, color: AppColors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    BlocBuilder<MyClubCubit, MyClubState>(
                      builder: (context, state) {
                        if (state is MyClubLoading) {
                          return SliverToBoxAdapter(
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        } else if (state is MyClubLoaded) {
                          final liders = state.liderBoard;

                          return SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 12),
                                  child: UserCoinsDiagram(
                                    userName:
                                        liders[index].fullName ?? "No name",
                                    index: index,
                                    userAvatarUrl: liders[index].imageUrl,
                                    coins: liders[index].points,
                                  ),
                                );
                              },
                              childCount: liders.length,
                            ),
                          );
                        }

                        return SliverToBoxAdapter(
                          child: const Center(
                            child: Text("No data"),
                          ),
                        );
                      },
                    ),
                  ],
                );
              } else if (state is MyClubLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                  color: AppColors.green,
                ));
              } else if (state is MyClubError) {
                return ListView(
                    padding: EdgeInsets.only(top: 250),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Center(
                        child: Text(
                            "Xatolik yuz berdi, iltimos qayta urinib ko‘ring."),
                      )
                    ]);
              }
              return Center(
                child: Text(context.lan.noData),
              );
            },
          ),
        ),
      ),
    );
  }
}

class UserCoinsDiagram extends StatelessWidget {
  final String userName;
  final String? userAvatarUrl;
  final int coins;
  final int index;
  final Color? backgroundColor;
  final Color? textColor;

  const UserCoinsDiagram({
    super.key,
    required this.userName,
    required this.userAvatarUrl,
    required this.coins,
    required this.index,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);

    final bgColor = backgroundColor ?? Colors.white;
    final primaryTextColor = textColor ?? Colors.black;
    final secondaryTextColor = Colors.grey[600]!;
    final coinColor = Colors.orangeAccent;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            alignment: Alignment.center,
            child: Text(
              "${index + 1}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: secondaryTextColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: CircleAvatar(
              radius: size.width * 0.06,
              backgroundColor: theme.cardColor,
              child: userAvatarUrl != null && userAvatarUrl!.isNotEmpty
                  ? CircleAvatar(
                      radius: size.width * 0.055,
                      backgroundImage:
                          CachedNetworkImageProvider(userAvatarUrl!),
                    )
                  : CircleAvatar(
                      radius: size.width * 0.055,
                      backgroundColor: AppColors.green2,
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : "?",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Text(
              userName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primaryTextColor,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: coinColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatCoins(coins),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: coinColor,
                  ),
                ),
                const SizedBox(width: 4),
                CustomPaint(
                  size: const Size(20, 20),
                  painter: CoinPainter(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Kattaroq raqamlarni qisqartirib formatlaydi (masalan: 1.2K, 3.4M)
  String formatCoins(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toString();
    }
  }
}
