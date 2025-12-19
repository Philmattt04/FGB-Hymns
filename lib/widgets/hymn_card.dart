// Import Flutter's Material Design library for UI components
import 'package:flutter/material.dart';
// Import the Song model from home_screen.dart to use its structure
import '../screens/home_screen.dart';
import '../models/hymn.dart';

// ============================================
// HYMN CARD WIDGET: A reusable, stateless UI component
// ============================================
// StatelessWidget: This widget doesn't manage its own state.
// It receives all data and callbacks from its parent (HomeScreen).
class HymnCard extends StatelessWidget {
  final Hymn hymn;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;
  final VoidCallback onPlaylistPressed;

  const HymnCard({
    super.key,
    required this.hymn,
    required this.onTap,
    required this.onFavoritePressed,
    required this.onPlaylistPressed,
  });

  // ============================================
  // BUILD METHOD: Creates the visual representation
  // ============================================
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildHymnBadge(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hymn.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hymn.audioPath.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.audiotrack,
                              size: 12,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Audio available',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }
  // ============================================
  // PRIVATE HELPER METHODS: Build individual parts
  // ============================================

  /// Builds the hymn number/code badge (left side)
  Widget _buildHymnBadge() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.brown.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          hymn.hymnCode, // ✅ Make sure it's hymnCode
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B4226),
          ),
        ),
      ),
    );
  }
  /// Builds the hymn title text (middle section)
  Widget _buildHymnTitle() {
  return Expanded(
    child: Text(
      hymn.title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

  /// Builds the action buttons (right side)
/// Builds the action buttons (right side)
  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            hymn.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: hymn.isFavorite ? Colors.red : Colors.grey,
          ),
          onPressed: onFavoritePressed,
          tooltip: hymn.isFavorite ? 
            'Remove from Favorites' : 
            'Add to Favorites',
        ),
        IconButton(
          icon: Icon(
            hymn.isInPlaylist ? Icons.playlist_add_check : Icons.playlist_add,
            color: hymn.isInPlaylist ? Colors.green : Colors.grey,
          ),
          onPressed: onPlaylistPressed,
          tooltip: hymn.isInPlaylist ? 
            'Remove from Playlist' : 
            'Add to Playlist',
        ),
      ],
    );
  }
}
