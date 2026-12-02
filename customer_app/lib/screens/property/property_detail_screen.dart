import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api/favorites_api.dart';
import '../../core/api/reviews_api.dart';
import '../../core/api/api_client.dart';
import '../../core/api/messaging_api.dart';
import '../../core/api/property_api.dart';
import '../../models/property.dart';
import '../../models/property_details.dart';
import '../booking/booking_selection_screen.dart';
import '../messages/chat_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Property property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  static const purple = Color(0xFF896AFB);

  PropertyDetails? details;

  bool loading = true;

  String? error;
  bool startingConversation = false;

  bool isSaved = false;
  bool favoriteLoading = false;

  List<Map<String, dynamic>> reviews = [];

  bool loadingReviews = true;
  String? reviewsError;

  double reviewAverage = 0;
  int reviewCount = 0;

  @override
  void initState() {
    super.initState();
    _loadDetails();
    _loadFavoriteState();
    _loadReviews();
  }

  Future<void> _loadDetails() async {
    try {
      final result = await PropertyApi.getPropertyDetails(widget.property.id);

      if (!mounted) {
        return;
      }

      setState(() {
        details = result;
        loading = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  Future<void> _loadFavoriteState() async {
    try {
      final savedIds = await FavoritesApi.getSavedPropertyIds();

      if (!mounted) {
        return;
      }

      setState(() {
        isSaved = savedIds.contains(widget.property.id);
      });
    } catch (_) {
      // Property details should still work even if
      // favorites fail to load.
    }
  }

  Future<void> _loadReviews() async {
    try {
      final result = await ReviewsApi.getPropertyReviews(widget.property.id);

      final rawReviews = result['reviews'] as List<dynamic>? ?? [];

      final summary = result['summary'] as Map<String, dynamic>? ?? {};

      if (!mounted) {
        return;
      }

      setState(() {
        reviews = rawReviews
            .map((review) => review as Map<String, dynamic>)
            .toList();

        reviewAverage = (summary['averageRating'] as num?)?.toDouble() ?? 0;

        reviewCount = (summary['reviewCount'] as num?)?.toInt() ?? 0;

        loadingReviews = false;
        reviewsError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        loadingReviews = false;
        reviewsError = e.toString();
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (favoriteLoading) {
      return;
    }

    setState(() {
      favoriteLoading = true;
    });

    try {
      if (isSaved) {
        await FavoritesApi.removeStay(widget.property.id);
      } else {
        await FavoritesApi.saveStay(widget.property.id);
      }

      if (!mounted) {
        return;
      }

      setState(() {
        isSaved = !isSaved;
        favoriteLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isSaved ? 'Stay saved' : 'Removed from saved stays'),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        favoriteLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: purple)),
      );
    }

    if (error != null || details == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Unable to load this stay.'),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  setState(() {
                    loading = true;
                    error = null;
                  });

                  _loadDetails();
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final property = details!;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildReserveBar(property),
      body: CustomScrollView(
        slivers: [
          _buildImageHeader(property),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle(property),

                  const SizedBox(height: 22),

                  const Divider(),

                  const SizedBox(height: 20),

                  _buildStaySummary(property),

                  const SizedBox(height: 22),

                  const Divider(),

                  const SizedBox(height: 20),

                  _buildHost(property),

                  const SizedBox(height: 22),

                  const Divider(),

                  const SizedBox(height: 20),

                  _buildDescription(property),

                  const SizedBox(height: 26),

                  const Divider(),

                  const SizedBox(height: 20),

                  _buildAmenities(property),
                  const SizedBox(height: 26),

                  const Divider(),

                  const SizedBox(height: 20),

                  _buildReviewsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageHeader(PropertyDetails property) {
    final imageUrl = property.imageUrls.isEmpty
        ? null
        : '${ApiClient.baseUrl}${property.imageUrls.first}';

    return SliverAppBar(
      expandedHeight: 330,
      pinned: true,
      backgroundColor: Colors.white,

      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),

      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              onPressed: favoriteLoading ? null : _toggleFavorite,
              icon: favoriteLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: purple,
                      ),
                    )
                  : Icon(
                      isSaved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isSaved ? purple : Colors.black,
                    ),
            ),
          ),
        ),
      ],

      flexibleSpace: FlexibleSpaceBar(
        background: imageUrl != null
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _imageFallback(),
              )
            : _imageFallback(),
      ),
    );
  }

  Widget _buildTitle(PropertyDetails property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          property.title,
          style: GoogleFonts.urbanist(
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),

            const SizedBox(width: 4),

            Text(
              property.averageRating.toStringAsFixed(1),
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),

            const SizedBox(width: 6),

            Text(
              '· ${property.reviewCount} review${property.reviewCount == 1 ? '' : 's'}',
              style: GoogleFonts.inter(decoration: TextDecoration.underline),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          '${property.city}, ${property.state}, ${property.country}',
          style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  Widget _buildStaySummary(PropertyDetails property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Entire rental unit',
          style: GoogleFonts.urbanist(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          '${property.maxGuests} guests · '
          '${property.bedrooms} bedrooms · '
          '${property.bathrooms} bathrooms',
          style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  Widget _buildHost(PropertyDetails property) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFFF3F0FF),
          child: Text(
            property.host.firstName.isEmpty
                ? '?'
                : property.host.firstName[0].toUpperCase(),
            style: GoogleFonts.urbanist(
              color: purple,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hosted by ${property.host.fullName}',
                style: GoogleFonts.urbanist(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                property.host.isVerified ? 'Verified host' : 'Host',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),

        if (property.host.isVerified) const Icon(Icons.verified, color: purple),
      ],
    );
  }

  Widget _buildDescription(PropertyDetails property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this stay',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          property.description,
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.55,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildAmenities(PropertyDetails property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What this place offers',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 18),

        ...property.amenities.map(
          (amenity) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              children: [
                Icon(_amenityIcon(amenity.icon), size: 24),

                const SizedBox(width: 16),

                Text(amenity.name, style: GoogleFonts.inter(fontSize: 15)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    final mentions = _getGuestMentions();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rating header
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFF181820), size: 28),
            const SizedBox(width: 6),
            Text(
              reviewCount == 0
                  ? 'No reviews yet'
                  : '${reviewAverage.toStringAsFixed(2)} · '
                        '$reviewCount review${reviewCount == 1 ? '' : 's'}',
              style: GoogleFonts.urbanist(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF181820),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        InkWell(
          onTap: () {
            // Can connect this to a review explanation sheet later.
          },
          child: Text(
            'How reviews work',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade700,
              decoration: TextDecoration.underline,
              decorationColor: Colors.grey.shade700,
            ),
          ),
        ),

        const SizedBox(height: 32),

        Divider(color: Colors.grey.shade300),

        const SizedBox(height: 26),

        if (loadingReviews)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: CircularProgressIndicator(color: purple),
            ),
          )
        else if (reviewsError != null)
          _buildReviewsError()
        else if (reviews.isEmpty)
          _buildNoReviews()
        else ...[
          if (mentions.isNotEmpty) ...[
            Text(
              'Guests mention',
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF181820),
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: mentions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final mention = mentions[index];

                  return _buildMentionChip(
                    emoji: mention['emoji'] as String,
                    label: mention['label'] as String,
                    count: mention['count'] as int,
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
          ],

          SizedBox(
            height: 265,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              clipBehavior: Clip.none,
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.76,
                  child: _buildReviewCard(reviews[index]),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton(
              onPressed: () {
                _showAllReviews();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF181820),
                side: BorderSide(color: Colors.grey.shade300),
                backgroundColor: const Color(0xFFF7F7F7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Show all $reviewCount '
                'review${reviewCount == 1 ? '' : 's'}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final user = review['user'] as Map<String, dynamic>? ?? {};

    final firstName = user['firstName']?.toString() ?? '';

    final lastName = user['lastName']?.toString() ?? '';

    final fullName = '$firstName $lastName'.trim();

    final rating = (review['rating'] as num?)?.toInt() ?? 0;

    final comment = review['comment']?.toString().trim() ?? '';

    final createdAt = review['createdAt']?.toString();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFF3F0FF),
                child: Text(
                  firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                  style: GoogleFonts.urbanist(
                    color: purple,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'Jivami guest' : fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.urbanist(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF181820),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Jivami guest',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              ...List.generate(
                5,
                (index) => Icon(
                  index < rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: const Color(0xFF181820),
                  size: 16,
                ),
              ),

              if (createdAt != null) ...[
                const SizedBox(width: 7),
                Text(
                  '· ${_formatReviewDate(createdAt)}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 14),

          Expanded(
            child: Text(
              comment.isEmpty ? 'Guest left a rating for this stay.' : comment,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.5,
                color: const Color(0xFF262626),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMentionChip({
    required String emoji,
    required String label,
    required int count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAEAEA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF181820),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getGuestMentions() {
    final categories = <Map<String, dynamic>>[
      {
        'label': 'Cleanliness',
        'emoji': '✨',
        'keywords': ['clean', 'cleanliness', 'spotless', 'tidy'],
      },
      {
        'label': 'Location',
        'emoji': '📍',
        'keywords': ['location', 'area', 'neighborhood', 'near', 'close'],
      },
      {
        'label': 'Hospitality',
        'emoji': '🎁',
        'keywords': [
          'host',
          'helpful',
          'friendly',
          'hospitality',
          'responsive',
        ],
      },
      {
        'label': 'Parking',
        'emoji': '🚗',
        'keywords': ['parking', 'park'],
      },
      {
        'label': 'Comfort',
        'emoji': '🛏️',
        'keywords': ['comfortable', 'comfort', 'cozy', 'bed'],
      },
    ];

    final results = <Map<String, dynamic>>[];

    for (final category in categories) {
      int count = 0;

      final keywords = category['keywords'] as List<String>;

      for (final review in reviews) {
        final comment = review['comment']?.toString().toLowerCase() ?? '';

        final mentioned = keywords.any((keyword) => comment.contains(keyword));

        if (mentioned) {
          count++;
        }
      }

      if (count > 0) {
        results.add({
          'label': category['label'],
          'emoji': category['emoji'],
          'count': count,
        });
      }
    }

    results.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    return results;
  }

  String _formatReviewDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) {
      return '';
    }

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  void _showAllReviews() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${reviewAverage.toStringAsFixed(2)} · '
                          '$reviewCount reviews',
                          style: GoogleFonts.urbanist(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        height: 260,
                        child: _buildReviewCard(reviews[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReviewsError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Unable to load reviews.',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                loadingReviews = true;
                reviewsError = null;
              });

              _loadReviews();
            },
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoReviews() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'No reviews yet. Be the first guest to share your experience.',
        style: GoogleFonts.inter(
          fontSize: 14,
          height: 1.5,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  Future<void> _messageHost(PropertyDetails property) async {
    if (startingConversation) {
      return;
    }

    setState(() {
      startingConversation = true;
    });

    try {
      final created = await MessagingApi.createConversation(
        propertyId: property.id,
      );

      final conversationId = created['id']?.toString();

      if (conversationId == null || conversationId.isEmpty) {
        throw Exception('Unable to open conversation.');
      }

      final conversation = await MessagingApi.getConversation(
        conversationId: conversationId,
      );

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(conversation: conversation),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          startingConversation = false;
        });
      }
    }
  }

  Widget _buildReserveBar(PropertyDetails property) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '₦${_formatPrice(property.pricePerNight)}',
                    style: GoogleFonts.urbanist(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' / night',
                    style: GoogleFonts.inter(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: purple,
                        side: const BorderSide(color: purple),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: startingConversation
                          ? null
                          : () {
                              _messageHost(property);
                            },
                      icon: startingConversation
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: purple,
                              ),
                            )
                          : const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 19,
                            ),
                      label: Text(
                        startingConversation ? 'Opening...' : 'Message',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                BookingSelectionScreen(property: property),
                          ),
                        );
                      },
                      child: Text(
                        'Reserve',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _amenityIcon(String icon) {
    switch (icon) {
      case 'ac':
        return Icons.ac_unit;
      case 'power':
        return Icons.electric_bolt_outlined;
      case 'hot-water':
        return Icons.hot_tub_outlined;
      case 'kitchen':
        return Icons.kitchen_outlined;
      case 'parking':
        return Icons.local_parking_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  static Widget _imageFallback() {
    return Container(
      color: const Color(0xFFF3F0FF),
      child: const Center(
        child: Icon(Icons.home_work_outlined, size: 70, color: purple),
      ),
    );
  }

  static String _formatPrice(String price) {
    final value = double.tryParse(price)?.toInt() ?? 0;

    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }
}
