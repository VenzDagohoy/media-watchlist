import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';

class DatabaseFileRoutines {
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/watchlist_persistence.json');
  }

  Future<String> readMedia() async {
    try {
      final file = await _localFile;
      if (!file.existsSync()) {
        print("File does not Exist: ${file.absolute}");
        await writeMedia('{"media": []}');
      }
      String contents = await file.readAsString();
      return contents;
    } catch (e) {
      print("error readMedia: $e");
      return "";
    }
  }

  Future<File> writeMedia(String json) async {
    final file = await _localFile;
    return file.writeAsString(json);
  }
}

// JSON Translators
Database databaseFromJson(String str) {
  final dataFromJson = json.decode(str);
  return Database.fromJson(dataFromJson);
}

String databaseToJson(Database data) {
  final dataToJson = data.toJson();
  return json.encode(dataToJson);
}

// The Main Database Manager
class Database {
  List<MediaEntry> media;

  Database({required this.media});

  factory Database.fromJson(Map<String, dynamic> json) => Database(
        media: List<MediaEntry>.from(
            json["media"].map((x) => MediaEntry.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "media": List<dynamic>.from(media.map((x) => x.toJson())),
      };
}

// The Media Object Blueprint
class MediaEntry {
  String id;
  String title;
  String type; // e.g., "Movie", "Book", "Game"
  String status; // e.g., "Plan to Watch", "Completed"
  double rating; // 1.0 to 5.0
  String review;

  MediaEntry({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.rating,
    required this.review,
  });

  factory MediaEntry.fromJson(Map<String, dynamic> json) => MediaEntry(
        id: json["id"],
        title: json["title"],
        type: json["type"],
        status: json["status"],
        rating: json["rating"].toDouble(),
        review: json["review"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "type": type,
        "status": status,
        "rating": rating,
        "review": review,
      };
}

// The Messenger Class for the Edit Screen
class MediaEdit {
  String action;
  MediaEntry mediaEntry;

  MediaEdit({required this.action, required this.mediaEntry});
}