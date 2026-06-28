class InstagramStory {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isSeen;   // ¿ya viste esta story?
  final bool isOwn;    // ¿es tu propia story?

  const InstagramStory({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isSeen = false,
    this.isOwn = false,
  });
}