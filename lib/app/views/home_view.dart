import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dartz/dartz.dart';
import 'package:spotify_integration_app/app/controllers/spotify_controller.dart';
import 'package:spotify_integration_app/app/models/track_model.dart';

class HomeView extends StatelessWidget {
  final SpotifyController controller = Get.put(SpotifyController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Spotify App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<Either<String, List<AlbumModel>>>(
                future: controller.fetchNewReleases(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else {
                    return snapshot.data!.fold(
                      (error) => Center(child: Text('Error: $error')),
                      (albums) => ListView.builder(
                        itemCount: albums.length,
                        itemBuilder: (context, index) {
                          final album = albums[index];
                          return ListTile(
                            leading: Image.network(
                              album.coverUrl,
                              width: 50,
                              height: 50,
                            ),
                            title: Text(album.name),
                            subtitle: Text(album.artist),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
