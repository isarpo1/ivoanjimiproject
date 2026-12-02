import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api/favorites_api.dart';
import '../../models/property.dart';
import '../property/property_detail_screen.dart';

class SavedStaysScreen extends StatefulWidget {
  const SavedStaysScreen({super.key});

  @override
  State<SavedStaysScreen> createState() => _SavedStaysScreenState();
}

class _SavedStaysScreenState extends State<SavedStaysScreen> {
  static const purple = Color(0xFF896AFB);
  static const background = Color(0xFFF9F9FB);
  static const darkText = Color(0xFF181820);

  List<Property> savedProperties = [];
  Set<String> removingIds = {};

  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadSavedStays();
  }

  Future<void> _loadSavedStays() async {
    try {
      final favorites = await FavoritesApi.getMyFavorites();

      final properties = favorites
          .map((favorite) {
            final propertyJson = favorite['property'];

            if (propertyJson is Map<String, dynamic>) {
              return Property.fromJson(propertyJson);
            }

            return null;
          })
          .whereType<Property>()
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        savedProperties = properties;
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

  Future<void> _removeSavedStay(Property property) async {
    if (removingIds.contains(property.id)) {
      return;
    }

    setState(() {
      removingIds.add(property.id);
    });

    try {
      await FavoritesApi.removeStay(property.id);

      if (!mounted) {
        return;
      }

      setState(() {
        savedProperties.removeWhere((item) => item.id == property.id);

        removingIds.remove(property.id);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        removingIds.remove(property.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove saved stay: $e')),
      );
    }
  }

  Future<void> _openProperty(Property property) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PropertyDetailScreen(property: property),
      ),
    );

    // Refresh in case the user removed the favorite
    // from the property details screen.
    await _loadSavedStays();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Saved Stays',
          style: GoogleFonts.urbanist(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: darkText,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: purple));
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 44, color: purple),
              const SizedBox(height: 14),
              Text(
                'Unable to load your saved stays.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() {
                    loading = true;
                    error = null;
                  });

                  _loadSavedStays();
                },
                style: FilledButton.styleFrom(backgroundColor: purple),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (savedProperties.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F0FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: purple,
                  size: 34,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No saved stays yet',
                style: GoogleFonts.urbanist(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the heart on a property you love and it will appear here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: purple,
      onRefresh: _loadSavedStays,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        itemCount: savedProperties.length,
        separatorBuilder: (_, _) => const SizedBox(height: 18),
        itemBuilder: (context, index) {
          final property = savedProperties[index];

          return _SavedStayCard(
            property: property,
            removing: removingIds.contains(property.id),
            onTap: () => _openProperty(property),
            onRemove: () => _removeSavedStay(property),
          );
        },
      ),
    );
  }
}

class _SavedStayCard extends StatelessWidget {
  final Property property;
  final bool removing;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _SavedStayCard({
    required this.property,
    required this.removing,
    required this.onTap,
    required this.onRemove,
  });

  static const purple = Color(0xFF896AFB);
  static const darkText = Color(0xFF181820);

  @override
  Widget build(BuildContext context) {
    const imageUrl =
        'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea'
        '?auto=format&fit=crop&w=1200&q=90';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 190,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return Container(
                        color: const Color(0xFFF0EEF8),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.home_work_outlined,
                          size: 48,
                          color: purple,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: removing ? null : onRemove,
                      icon: removing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: purple,
                              ),
                            )
                          : const Icon(Icons.favorite_rounded, color: purple),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.urbanist(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${property.city}, ${property.state}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_formatNaira(property.pricePerNight)} / night',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: darkText,
                          ),
                        ),
                      ),
                      const Icon(Icons.star_rounded, size: 18, color: purple),
                      const SizedBox(width: 4),
                      Text(
                        property.reviewCount == 0
                            ? 'New'
                            : '${property.averageRating.toStringAsFixed(1)} (${property.reviewCount})',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: darkText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatNaira(String price) {
    final amount = double.tryParse(price) ?? 0;

    final wholeNumber = amount.round().toString();

    final result = wholeNumber.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );

    return '₦$result';
  }
}
