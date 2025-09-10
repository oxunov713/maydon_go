// my_club_state.dart
part of 'my_club_cubit.dart';

abstract class MyClubState extends Equatable {
  const MyClubState();

  @override
  List<Object?> get props => [];
}

class MyClubLoading extends MyClubState {}

class MyClubLoaded extends MyClubState {
  final UserModel user;
  final List<UserPoints> liderBoard;
  final List<Friendship> connections;
  final List<UserModel> searchResults;
  final List<ClubModel> clubs;
  final List<StoryUserModel> stories;
  final StoryUserModel myStory;

  const MyClubLoaded({
    required this.user,
    required this.liderBoard,
    required this.connections,
    required this.searchResults,
    required this.clubs,
    required this.stories,
    required this.myStory,
  });

  @override
  List<Object?> get props =>
      [user, liderBoard, connections, searchResults, clubs, stories, myStory];
}

class MyClubError extends MyClubState {
  final String error;

  const MyClubError(this.error);

  @override
  List<Object?> get props => [error];
}
