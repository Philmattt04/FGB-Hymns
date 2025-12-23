import 'package:flutter/material.dart';

class HymnsScreen extends StatefulWidget {
  @override
  _HymnsScreenState createState() => _HymnsScreenState();
}

class _HymnsScreenState extends State<HymnsScreen> {
  late Future<List<Hymn>> futureHymns;

  @override
  void initState() {
    super.initState();
    futureHymns = fetchSongs(); // Calls the updated function
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hymns'),
        backgroundColor: Colors.blue[800],
      ),
      body: FutureBuilder<List<Hymn>>(
        future: futureHymns,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading hymns:',
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    '${snapshot.error}',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        futureHymns = fetchSongs();
                      });
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          if (snapshot.hasData) {
            final hymns = snapshot.data!;
            
            return Column(
              children: [
                // Header with count
                Container(
                  padding: EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Hymns: ${hymns.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Icon(Icons.music_note, color: Colors.blue),
                    ],
                  ),
                ),
                
                // Hymns List
                Expanded(
                  child: ListView.builder(
                    itemCount: hymns.length,
                    itemBuilder: (context, index) {
                      final hymn = hymns[index];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[100],
                            child: Text(
                              hymn.hymnCode.replaceAll('H', ''),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                          ),
                          title: Text(
                            hymn.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Text(
                                hymn.lyrics.split('\n').first,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 14),
                              ),
                              SizedBox(height: 4),
                              if (hymn.audioPath.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(Icons.audiotrack, size: 16, color: Colors.green),
                                    SizedBox(width: 4),
                                    Text(
                                      'Audio available',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          trailing: Icon(Icons.chevron_right),
                          onTap: () {
                            // Navigate to hymn detail page or play audio
                            print('Selected hymn: ${hymn.hymnCode}');
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }
          
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}