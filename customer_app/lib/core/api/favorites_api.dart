import '../storage/token_storage.dart';
import 'api_client.dart';

class FavoritesApi {
  static Future<List<Map<String, dynamic>>> getMyFavorites() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    final response = await ApiClient.get('/favorites/me', token: token);

    final items = response as List<dynamic>;

    return items.map((item) => item as Map<String, dynamic>).toList();
  }

  static Future<Set<String>> getSavedPropertyIds() async {
    final favorites = await getMyFavorites();

    return favorites
        .map((favorite) => favorite['propertyId'].toString())
        .toSet();
  }

  static Future<Map<String, dynamic>> saveStay(String propertyId) async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    return ApiClient.post('/favorites', {
      'propertyId': propertyId,
    }, token: token);
  }

  static Future<void> removeStay(String propertyId) async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    await ApiClient.delete('/favorites/$propertyId', token: token);
  }
}
