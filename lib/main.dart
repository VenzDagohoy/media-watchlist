import 'package:flutter/material.dart';
import 'pages/home.dart';

void main() => runApp(const MediaWatchlistApp());

class MediaWatchlistApp extends StatelessWidget {
  const MediaWatchlistApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Media Tracker',
      theme: ThemeData(
        // Deep purple gives a nice modern "Movie Theater / Gaming" vibe
        primarySwatch: Colors.deepPurple, 
      ),
      home: const Home(),
    );
  }
}