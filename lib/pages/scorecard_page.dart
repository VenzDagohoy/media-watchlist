import 'package:flutter/material.dart';
import '../classes/database.dart';
import '../classes/db_helper.dart';

class ScorecardPage extends StatefulWidget {
  const ScorecardPage({Key? key}) : super(key: key);

  @override
  _ScorecardPageState createState() => _ScorecardPageState();
}

class _ScorecardPageState extends State<ScorecardPage> {

  // Now reads from SQLite instead of JSON file
  Future<List<MediaEntry>> _loadMedia() async {
    return await DBHelper.instance.getAllMedia();
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold)),
          Text(title,
              style:
                  const TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildDashboard(List<MediaEntry> mediaList) {
    int total = mediaList.length;
    int movies = mediaList.where((m) => m.type == 'Movie').length;
    int games = mediaList.where((m) => m.type == 'Game').length;
    int books = mediaList.where((m) => m.type == 'Book').length;
    int completed =
        mediaList.where((m) => m.status == 'Completed').length;

    double totalRating = 0;
    for (var m in mediaList) {
      totalRating += m.rating;
    }
    double avgRating = total > 0 ? (totalRating / total) : 0.0;

    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildStatCard('Total Tracked', total.toString(),
            Icons.library_books, Colors.blue),
        _buildStatCard('Completed', completed.toString(),
            Icons.check_circle, Colors.green),
        _buildStatCard(
            'Movies', movies.toString(), Icons.movie, Colors.deepPurple),
        _buildStatCard('Games', games.toString(),
            Icons.sports_esports, Colors.orange),
        _buildStatCard(
            'Books', books.toString(), Icons.menu_book, Colors.brown),
        _buildStatCard('Avg Rating',
            '${avgRating.toStringAsFixed(1)} ★', Icons.star, Colors.amber),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visual Scorecard',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: FutureBuilder<List<MediaEntry>>(
        future: _loadMedia(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(
                child: Text(
                    'Add media to your Watchlist to see stats!'));
          }
          return Container(
            color: Colors.grey.shade100,
            child: _buildDashboard(snapshot.data!),
          );
        },
      ),
    );
  }
}