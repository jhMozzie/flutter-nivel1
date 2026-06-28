class InstagramPost{
  final String id;
  final String username;
  final String userAvatarUrl;
  final String imageUrl;
  final String caption;
  final int likes;
  final int commentsCount;
  final String timeAgo;
  final bool isLiked;   // ← tiene valor por defecto
  final bool isSaved;   // ← tiene valor por defecto

  const InstagramPost({
    required this.id,
    required this.username,
    required this.userAvatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    required this.commentsCount,
    required this.timeAgo,
    this.isLiked = false,  // opcional — si no se pasa, es false
    this.isSaved = false,  // opcional — si no se pasa, es false
  });

  String get formattedLikes{
    if(likes >= 1000) return '${(likes / 1000).toStringAsFixed(1)}k';
    return likes.toString();
  }
}