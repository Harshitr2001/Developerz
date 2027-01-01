enum Vote { up, down }

class Project {
  final String id;
  final String name;
  final String about;
  final String codeUrl;
  final String liveUrl;
  final List<String> techStacksUsed;

  /// Address of the picture, or empty. See [ApiClient.fileUrl].
  final String image;
  final String? developerId;
  final String developerName;
  final int upvotes;
  final int downvotes;

  /// The vote of the person using the app.
  final Vote? myVote;

  const Project({
    required this.id,
    required this.name,
    required this.about,
    this.codeUrl = '',
    this.liveUrl = '',
    this.techStacksUsed = const [],
    this.image = '',
    this.developerId,
    this.developerName = '',
    this.upvotes = 0,
    this.downvotes = 0,
    this.myVote,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    final developer = json['developer'] as Map<String, dynamic>?;
    return Project(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      about: json['about'] as String? ?? '',
      codeUrl: json['codeUrl'] as String? ?? '',
      liveUrl: json['liveUrl'] as String? ?? '',
      techStacksUsed: List<String>.from(json['techStacksUsed'] as List? ?? const []),
      image: json['image'] as String? ?? '',
      developerId: developer?['id'] as String?,
      developerName: developer?['name'] as String? ?? '',
      upvotes: json['upvotes'] as int? ?? 0,
      downvotes: json['downvotes'] as int? ?? 0,
      myVote: Vote.values.asNameMap()[json['myVote']],
    );
  }
}
