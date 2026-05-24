import 'package:flutter/material.dart';
import '../classes/database.dart';
import 'edit_media.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({Key? key}) : super(key: key);

  @override
  _WatchlistPageState createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  late Database _database;

  Future<List<MediaEntry>> _loadMedia() async {
    await DatabaseFileRoutines().readMedia().then((mediaJson) {
      _database = databaseFromJson(mediaJson);
    });
    return _database.media;
  }

  void _addOrEditMedia({required bool add, required int index, required MediaEntry entry}) async {
    MediaEdit _mediaEdit = MediaEdit(action: '', mediaEntry: entry);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => EditMedia(add: add, index: index, mediaEdit: _mediaEdit),
          fullscreenDialog: true),
    );

    if (result != null) {
      _mediaEdit = result;
    }

    if (_mediaEdit.action == 'Save') {
      setState(() {
        if (add) {
          _database.media.add(_mediaEdit.mediaEntry);
        } else {
          _database.media[index] = _mediaEdit.mediaEntry;
        }
      });
      DatabaseFileRoutines().writeMedia(databaseToJson(_database));
    }
  }

  // Returns a specific icon based on the type of media
  IconData _getMediaIcon(String type) {
    if (type == 'Movie') return Icons.movie;
    if (type == 'Game') return Icons.sports_esports;
    return Icons.book;
  }

  Widget _buildListView(AsyncSnapshot snapshot) {
    return ListView.builder(
      itemCount: snapshot.data.length,
      itemBuilder: (BuildContext context, int index) {
        MediaEntry entry = snapshot.data[index];

        return Dismissible(
          key: Key(entry.id),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 16.0),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          secondaryBackground: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16.0),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            setState(() {
              _database.media.removeAt(index);
            });
            DatabaseFileRoutines().writeMedia(databaseToJson(_database));
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurple.shade100,
                child: Icon(_getMediaIcon(entry.type), color: Colors.deepPurple),
              ),
              title: Text(entry.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${entry.status} • ${entry.rating.toInt()} Stars"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {
                _addOrEditMedia(add: false, index: index, entry: entry);
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlist', 
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue, 
        elevation: 0,
      ),
      body: FutureBuilder(
        initialData: const [],
        future: _loadMedia(),
        builder: (BuildContext context, AsyncSnapshot snapshot) {
          return !snapshot.hasData || (snapshot.data as List).isEmpty
              ? const Center(child: Text("Your list is empty! Click + to add media."))
              : _buildListView(snapshot);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _addOrEditMedia(
            add: true,
            index: -1,
            entry: MediaEntry(id: '', title: '', type: 'Movie', status: 'Plan to Watch', rating: 3.0, review: ''),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}