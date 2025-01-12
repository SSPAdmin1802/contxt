class User {
  final UserInfo info;

  const User({
    required this.info,
  });
}

class UserInfo {
  final String name;
  final String id;

  const UserInfo({
    required this.name,
    required this.id,
  });
}