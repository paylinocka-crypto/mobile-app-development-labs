class AppUser {
  const AppUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      id == other.id &&
      name == other.name &&
      email == other.email;

  @override
  int get hashCode => Object.hash(id, name, email);
}
