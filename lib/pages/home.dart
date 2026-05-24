import 'package:flutter/material.dart';
import 'watchlist_page.dart'; // We will create this next
import 'scorecard_page.dart'; // We will create this next

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;
  List<Widget> _listPages = [];

  @override
  void initState() {
    super.initState();
    // These are the two screens we can switch between
    _listPages
      ..add(const WatchlistPage())
      ..add(const ScorecardPage());
  }

  void _changePage(int selectedIndex) {
    setState(() {
      _currentIndex = selectedIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // This displays whichever page is currently selected
        child: _listPages[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue, 
        selectedItemColor: Colors.white, 
        unselectedItemColor: Colors.white70,

        currentIndex: _currentIndex,
        onTap: _changePage,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.format_list_bulleted),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Scorecard',
          ),
        ],
      ),
    );
  }
}