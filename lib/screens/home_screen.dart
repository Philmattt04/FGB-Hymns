import 'package:flutter/material.dart';
import 'dart:html' as html; // For web audio
import 'package:flutter/foundation.dart' show kIsWeb; // For platform detection
import '../widgets/hymn_card.dart';
import '../models/hymn.dart';
import '../services/aws_service.dart';

enum FilterType { none, favorites, playlist }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AwsService _awsService = AwsService();
  List<Hymn> _allHymns = [];
  List<Hymn> _filteredHymns = [];
  String _searchQuery = '';
  int _favoriteCount = 0;
  int _playlistCount = 0;
  FilterType _activeFilter = FilterType.none;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHymnsFromApi();
  }

  Future<void> _loadHymnsFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔄 Loading hymns from API...');
      final hymnsData = await _awsService.fetchAllHymns();
      print('✅ Received ${hymnsData.length} hymns from API');
      
      final hymns = hymnsData.map((data) => Hymn.fromJson(data)).toList();
      
      setState(() {
        _allHymns = hymns;
        _filteredHymns = List.from(hymns);
        _updateCounts();
        _isLoading = false;
      });
      
      print('🎉 Successfully loaded ${hymns.length} hymns');
    } catch (e) {
      print('❌ Failed to load hymns: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _updateCounts() {
    setState(() {
      _favoriteCount = _allHymns.where((hymn) => hymn.isFavorite).length;
      _playlistCount = _allHymns.where((hymn) => hymn.isInPlaylist).length;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      
      if (query.isEmpty) {
        _filteredHymns = List.from(_allHymns);
      } else {
        _filteredHymns = _allHymns
            .where((hymn) =>
                hymn.title.toLowerCase().contains(query.toLowerCase()) ||
                hymn.hymnCode.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _toggleFavorite(Hymn hymn) {
    setState(() {
      hymn.isFavorite = !hymn.isFavorite;
      _updateCounts();
      
      // If filtering favorites and user unfavorites, remove from list
      if (_activeFilter == FilterType.favorites && !hymn.isFavorite) {
        _filteredHymns = _filteredHymns.where((h) => h.hymnCode != hymn.hymnCode).toList();
      }
    });
  }

  void _togglePlaylist(Hymn hymn) {
    setState(() {
      hymn.isInPlaylist = !hymn.isInPlaylist;
      _updateCounts();
      
      // If filtering playlist and user removes, remove from list
      if (_activeFilter == FilterType.playlist && !hymn.isInPlaylist) {
        _filteredHymns = _filteredHymns.where((h) => h.hymnCode != hymn.hymnCode).toList();
      }
    });
  }

  void _playAudio(Hymn hymn) {
    if (hymn.audioPath.isNotEmpty) {
      final audioUrl = 'https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/${hymn.audioPath}';
      print('🎵 Playing: ${hymn.title}');
      print('🔗 URL: $audioUrl');
      
      if (kIsWeb) {
        // Open in new browser tab (works perfectly since S3 URL is accessible)
        html.window.open(audioUrl, '_blank');
      } else {
        // For mobile, we'll implement later
        print('📱 Audio URL for mobile: $audioUrl');
        // TODO: Add mobile audio player later
      }
    } else {
      print('⚠️ No audio available for ${hymn.title}');
    }
  }

  void _clearAllSelections() {
    setState(() {
      for (var hymn in _allHymns) {
        hymn.isFavorite = false;
        hymn.isInPlaylist = false;
      }
      _updateCounts();
      
      // If we're in a filtered view, show all hymns again
      if (_activeFilter != FilterType.none) {
        _activeFilter = FilterType.none;
        _filteredHymns = List.from(_allHymns);
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All selections cleared'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: (_favoriteCount > 0 || _playlistCount > 0)
          ? FloatingActionButton.extended(
              onPressed: _clearAllSelections,
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear All'),
              tooltip: 'Remove all favorites and playlist selections',
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoading();
    }
    
    if (_errorMessage != null) {
      return _buildError();
    }
    
    if (_allHymns.isEmpty) {
      return _buildEmpty();
    }
    
    return Column(
      children: [
        _buildSearchBar(),
        _buildCountersRow(),
        const SizedBox(height: 16),
        _buildSongList(),
      ],
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text(
            'Loading hymns from server...',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'API: ${_awsService.apiBaseUrl}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Hymns',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unknown error',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadHymnsFromApi,
              child: const Text('Retry'),
            ),
            const SizedBox(height: 16),
            Text(
              'API Endpoint: ${_awsService.apiBaseUrl}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.blueGrey,
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.music_note_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Hymns Found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add hymns to your DynamoDB table\nor check your API connection',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadHymnsFromApi,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: '🔍 Search hymns...',
            hintStyle: const TextStyle(color: Colors.grey),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () => _onSearchChanged(''),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildCountersRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // FAVORITES COUNTER
          GestureDetector(
            onTap: () {
              setState(() {
                if (_activeFilter == FilterType.favorites) {
                  _activeFilter = FilterType.none;
                  _filteredHymns = List.from(_allHymns);
                } else {
                  _activeFilter = FilterType.favorites;
                  _filteredHymns = _allHymns.where((hymn) => hymn.isFavorite).toList();
                }
              });
            },
            child: _buildCounterButton(
              icon: Icons.favorite,
              count: _favoriteCount,
              label: 'Favorites',
              color: Colors.red,
              isActive: _activeFilter == FilterType.favorites,
            ),
          ),
          
          // PLAYLIST COUNTER
          GestureDetector(
            onTap: () {
              setState(() {
                if (_activeFilter == FilterType.playlist) {
                  _activeFilter = FilterType.none;
                  _filteredHymns = List.from(_allHymns);
                } else {
                  _activeFilter = FilterType.playlist;
                  _filteredHymns = _allHymns.where((hymn) => hymn.isInPlaylist).toList();
                }
              });
            },
            child: _buildCounterButton(
              icon: Icons.playlist_play,
              count: _playlistCount,
              label: 'Playlist',
              color: Colors.green,
              isActive: _activeFilter == FilterType.playlist,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required int count,
    required String label,
    required Color color,
    bool isActive = false,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: isActive ? Border.all(color: color, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isActive ? 0.4 : 0.2),
            blurRadius: isActive ? 5 : 3,
            offset: Offset(0, isActive ? 2 : 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isActive ? color : color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : color,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? color : Colors.grey,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              Text(
                '($count)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isActive ? color : color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSongList() {
    return Expanded(
      child: Column(
        children: [
          // Filter status indicator
          if (_activeFilter != FilterType.none)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: _activeFilter == FilterType.favorites 
                  ? Colors.red.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
              child: Row(
                children: [
                  Icon(
                    _activeFilter == FilterType.favorites 
                        ? Icons.favorite 
                        : Icons.playlist_play,
                    color: _activeFilter == FilterType.favorites 
                        ? Colors.red 
                        : Colors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _activeFilter == FilterType.favorites
                        ? 'Showing favorites only'
                        : 'Showing playlist only',
                    style: TextStyle(
                      color: _activeFilter == FilterType.favorites
                          ? Colors.red
                          : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  // Clear filter button
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _activeFilter = FilterType.none;
                        _filteredHymns = List.from(_allHymns);
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.clear, size: 16),
                        SizedBox(width: 4),
                        Text('Show All'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          
          // Song list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _filteredHymns.length,
              itemBuilder: (context, index) {
                final hymn = _filteredHymns[index];
                return HymnCard(
                  hymn: hymn,
                  onTap: () => _playAudio(hymn),
                  onFavoritePressed: () => _toggleFavorite(hymn),
                  onPlaylistPressed: () => _togglePlaylist(hymn),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fanmi Gwoup Bousòl',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B4226),
            ),
          ),
          Text(
            'FGB Source – ${_allHymns.length} hymns loaded',
            style: TextStyle(
              fontSize: 12,
              color: Colors.brown[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}