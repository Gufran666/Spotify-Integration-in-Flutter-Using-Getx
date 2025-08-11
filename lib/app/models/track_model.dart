class TrackModel {
  final String id;
  final String name;
  final String artist;
  final String album;
  final String coverUrl;
  final int duration;

  TrackModel({
    required this.id,
    required this.name,
    required this.artist,
    required this.album,
    required this.coverUrl,
    required this.duration,
  });

  factory TrackModel.fromJson(Map<String, dynamic> json) {
    return TrackModel(
      id: json['id'],
      name: json['name'],
      artist: json['artists'][0]['name'],
      album: json['album']['name'],
      coverUrl: json['album']['images'][0]['url'],
      duration: json['duration_ms'],
    );
  }
}

class AlbumModel {
  final String id;
  final String name;
  final String artist;
  final String coverUrl;

  AlbumModel({
    required this.id,
    required this.name,
    required this.artist,
    required this.coverUrl,
  });

  factory AlbumModel.fromJson(Map<String, dynamic> json) {
    return AlbumModel(
      id: json['id'],
      name: json['name'],
      artist: json['artists']?.isNotEmpty == true ? json['artists'][0]['name'] : 'Unknown Artist',
      coverUrl: json['images']?.isNotEmpty == true ? json['images'][0]['url'] : '',
    );
  }
}