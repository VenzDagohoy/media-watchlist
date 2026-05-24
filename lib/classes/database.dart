import 'dart:math';
import 'dart:convert';

class MediaEntry {
  String id;
  String title;
  String type;
  String status;
  double rating;
  String review;

  MediaEntry({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.rating,
    required this.review,
  });

  // Used by SQLite to read a row from the database
  factory MediaEntry.fromJson(Map<String, dynamic> json) => MediaEntry(
        id: json["id"],
        title: json["title"],
        type: json["type"],
        status: json["status"],
        rating: (json["rating"] as num).toDouble(),
        review: json["review"],
      );

  // Used by SQLite to write a row to the database
  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "type": type,
        "status": status,
        "rating": rating,
        "review": review,
      };

  // Generates a random ID for new entries
  static String generateId() => Random().nextInt(9999999).toString();
}

// The messenger class — still needed to pass data between screens
class MediaEdit {
  String action;
  MediaEntry mediaEntry;

  MediaEdit({required this.action, required this.mediaEntry});
}