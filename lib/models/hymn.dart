class Hymn {
  final String hymnCode;
  final String title;
  final String audioPath;
  final String lyrics;
  bool isFavorite;
  bool isInPlaylist;

  Hymn({
    required this.hymnCode,
    required this.title,
    required this.audioPath,
    required this.lyrics,
    this.isFavorite = false,
    this.isInPlaylist = false,
  });

  factory Hymn.fromJson(Map<String, dynamic> json) {
    return Hymn(
      hymnCode: json['hymn_code'] ?? json['hymnCode'] ?? json['code'] ?? '',
      title: json['title'] ?? '',
      audioPath: json['audio_path'] ?? json['audioPath'] ?? '',
      lyrics: json['lyrics'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hymnCode': hymnCode,
      'title': title,
      'audioPath': audioPath,
      'lyrics': lyrics,
      'isFavorite': isFavorite,
      'isInPlaylist': isInPlaylist,
    };
  }
}