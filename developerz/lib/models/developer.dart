class Developer {
  final String id;
  final String name;
  final String bio;
  final List<String> skills;
  final String github;
  final String linkedin;
  final String twitter;
  final String website;

  /// Address of the picture, or empty. See [ApiClient.fileUrl].
  final String image;

  /// Whether the person using the app follows this developer.
  final bool isFollowing;

  /// Only sent with a single profile, not in lists.
  final int followers;
  final int following;

  /// Only sent for the logged-in developer.
  final String email;

  const Developer({
    required this.id,
    required this.name,
    this.bio = '',
    this.skills = const [],
    this.github = '',
    this.linkedin = '',
    this.twitter = '',
    this.website = '',
    this.image = '',
    this.isFollowing = false,
    this.followers = 0,
    this.following = 0,
    this.email = '',
  });

  factory Developer.fromJson(Map<String, dynamic> json) => Developer(
    id: json['id'] as String,
    name: json['name'] as String,
    bio: json['bio'] as String? ?? '',
    skills: List<String>.from(json['skills'] as List? ?? const []),
    github: json['github'] as String? ?? '',
    linkedin: json['linkedin'] as String? ?? '',
    twitter: json['twitter'] as String? ?? '',
    website: json['website'] as String? ?? '',
    image: json['image'] as String? ?? '',
    isFollowing: json['isFollowing'] as bool? ?? false,
    followers: json['followers'] as int? ?? 0,
    following: json['following'] as int? ?? 0,
    email: json['email'] as String? ?? '',
  );
}
