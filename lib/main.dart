// lib/main.dart
import 'package:flutter/material.dart';
import 'services/hymn_service.dart'; // Add this import

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hymns Audio Player',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: AudioPlayerPage(),
    );
  }
}

class AudioPlayerPage extends StatefulWidget {
  @override
  _AudioPlayerPageState createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  List<Hymn> songs = []; // Now using Hymn class
  bool isLoading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    loadSongs();
  }

  Future<void> loadSongs() async {
    try {
      final fetchedSongs = await fetchSongs(); // This is now available
      setState(() {
        songs = fetchedSongs;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to load songs: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hymns Audio Player'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : error.isNotEmpty
              ? Center(child: Text(error))
              : songs.isEmpty
                  ? Center(child: Text('No hymns found'))
                  : ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, index) {
                        final hymn = songs[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(hymn.hymnCode.replaceAll('H', '')),
                          ),
                          title: Text(hymn.title),
                          subtitle: Text(
                            hymn.lyrics.split('\n').first,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: hymn.audioPath.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.play_arrow),
                                  onPressed: () {
                                    print('Playing: ${hymn.audioPath}');
                                  },
                                )
                              : null,
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: loadSongs,
        child: Icon(Icons.refresh),
      ),
    );
  }
}