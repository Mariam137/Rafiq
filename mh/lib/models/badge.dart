class UserBadge {
  final String name;
  final String description;
  final String icon;
  final int pointThreshold;

  const UserBadge({
    required this.name,
    required this.description,
    required this.icon,
    required this.pointThreshold,
  });
}

const List<UserBadge> allBadges = [
  UserBadge(
    name: 'Puppy Pal',
    description: 'Earned for reaching 100 points!',
    icon: '🐶',
    pointThreshold: 100,
  ),
  UserBadge(
    name: 'Kitty Companion',
    description: 'Earned for reaching 250 points!',
    icon: '🐱',
    pointThreshold: 250,
  ),
  UserBadge(
    name: 'Bird Buddy',
    description: 'Earned for reaching 500 points!',
    icon: '🐦',
    pointThreshold: 500,
  ),
  UserBadge(
    name: 'Fish Friend',
    description: 'Earned for reaching 1000 points!',
    icon: '🐟',
    pointThreshold: 1000,
  ),
  UserBadge(
    name: 'Pet Whisperer',
    description: 'Earned for reaching 2000 points!',
    icon: '🐾',
    pointThreshold: 2000,
  ),
  UserBadge(
    name: 'Ultimate Caretaker',
    description: 'Earned for reaching 5000 points!',
    icon: '🏆',
    pointThreshold: 5000,
  ),
];

List<UserBadge> getBadgesForPoints(int points) {
  return allBadges.where((badge) => points >= badge.pointThreshold).toList();
}
