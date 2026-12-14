class Track {
  final String title;
  final int? discNumber;
  //keep the original position so we don't lose side labels like k3
  final String? position;
  final int? durationMs;

  const Track({
    required this.title,
    this.discNumber,
    this.position,
    this.durationMs,
  });

  String? get side {
    //plain track numbers don't tell us where the record flips
    final match = RegExp(r'^([a-zA-Z])(?:\d+[a-zA-Z]?)?$')
        .firstMatch(position?.trim() ?? '');
    return match?.group(1)?.toUpperCase();
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      title: json['title'] as String,
      discNumber: json['discNumber'] as int?,
      position: json['position']?.toString(),
      durationMs: json['durationMs'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'discNumber': discNumber,
      'position': position,
      'durationMs': durationMs,
    };
  }
}
