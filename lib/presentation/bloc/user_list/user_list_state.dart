part of 'user_list_cubit.dart';

abstract class UserListState extends Equatable {
  const UserListState();

  @override
  List<Object> get props => [];
}

class UserListInitial extends UserListState {}

class UserListLoading extends UserListState {}

class UserListSuccess extends UserListState {
  final List<User> users;

  const UserListSuccess(this.users);

  @override
  List<Object> get props => [users];
}

class UserListFailure extends UserListState {
  final String message;

  const UserListFailure(this.message);

  @override
  List<Object> get props => [message];
}
