import '../storage/token_storage.dart';
import 'api_client.dart';

class ReviewsApi {
  static Future<Map<String, dynamic>> getPropertyReviews(
    String propertyId,
  ) async {
    final response = await ApiClient.get('/properties/$propertyId/reviews');

    return response;
  }

  static Future<List<Map<String, dynamic>>> getMyReviews() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    final response = await ApiClient.get('/users/me/reviews', token: token);

    final items = response as List<dynamic>;

    return items.map((item) => item as Map<String, dynamic>).toList();
  }

  static Future<Map<String, dynamic>> createReview({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    final response = await ApiClient.post('/reviews', {
      'bookingId': bookingId,
      'rating': rating,
      if (comment != null && comment.trim().isNotEmpty)
        'comment': comment.trim(),
    }, token: token);

    return response;
  }
}
