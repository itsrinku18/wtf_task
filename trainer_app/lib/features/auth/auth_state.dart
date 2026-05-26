import 'package:shared/shared.dart';

class TrainerAuthState {
  const TrainerAuthState({this.user});

  final User? user;

  bool get isLoggedIn => user != null;
}
