// todo: Implement UserProfile model matching users/{uid}
// Fields: uid, name, email, createdAt, reminderTime
class UserProfile {
  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;
  final String reminderTime;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
    this.reminderTime = '20:00',
  });
}
