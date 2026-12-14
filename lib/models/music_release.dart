import 'album.dart';

class MusicRelease {
  final Album album;
  final String groupId;
  final String? country;
  final String? edition;
  final String? catalogueNumber;

  const MusicRelease({
    required this.album,
    required this.groupId,
    this.country,
    this.edition,
    this.catalogueNumber,
  });
}
