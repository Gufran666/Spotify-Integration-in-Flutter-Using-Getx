import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

class SpotifyApiService {
  final storage = FlutterSecureStorage();
  final String _authEndpoint = 'https://accounts.spotify.com/api/token';
  final String _apiBaseUrl = 'https://api.spotify.com/v1';

  Future<Either<String, String>> getAccessToken() async {
    try {
      String? clientId = dotenv.env['SPOTIFY_CLIENT_ID'];
      String? clientSecret = dotenv.env['SPOTIFY_CLIENT_SECRET'];

      if (clientId == null || clientSecret == null) {
        return Left("Missing Spotify client credentials");
      }

      final response = await http.post(
        Uri.parse(_authEndpoint),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic ${base64Encode(utf8.encode('$clientId:$clientSecret'))}',
        },
        body: {
          'grant_type': 'client_credentials',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Right(data['access_token']);
      } else {
        return Left('Failed to obtain access token');
      }
    } catch (e) {
      return Left('Error obtaining access token: $e');
    }
  }

  Future<Either<String, http.Response>> makeApiRequest(String endpoint) async {
    String? token = await storage.read(key: 'access_token');

    if (token == null) {
      final tokenResult = await getAccessToken();
      token = tokenResult.fold((l) => null, (r) => r);
      if (token != null) {
        await storage.write(key: 'access_token', value: token);
      } else {
        return Left('Access token not available');
      }
    }

    try {
      final url = Uri.parse('$_apiBaseUrl$endpoint');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      return Right(response);
    } catch (e) {
      return Left('Error making API request: $e');
    }
  }
}