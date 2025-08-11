import 'dart:convert';
import 'package:get/get.dart';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:spotify_integration_app/app/data/spotify_service.dart';
import 'package:spotify_integration_app/app/models/track_model.dart';

class SpotifyController extends GetxController {
  final SpotifyApiService apiService = SpotifyApiService();


  RxBool isPlaying = false.obs;
  RxDouble currentProgress = 0.0.obs;
  RxDouble totalDuration = 0.0.obs;
  RxString currentTrackTitle = ''.obs;
  RxString currentTrackArtist = ''.obs;
  RxString currentTrackCoverUrl = ''.obs;

  Future<Either<String, List<AlbumModel>>> fetchNewReleases() async {
    final Either<String, http.Response> responseResult =
        await apiService.makeApiRequest('/browse/new-releases?limit=20');

    return responseResult.fold(
      (error) => Left(error),
      (response) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          List<AlbumModel> albums = [];
          final items = data['albums']?['items'] ?? [];

          for (var item in items) {
            albums.add(AlbumModel.fromJson(item));
          }

          return Right(albums);
        } else {
          return Left('Failed to fetch new releases');
        }
      },
    );
  }
}