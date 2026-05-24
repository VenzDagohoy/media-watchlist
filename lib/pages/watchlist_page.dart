import 'package:flutter/material.dart';
import '../classes/database.dart';
import '../classes/db_helper.dart';
import 'edit_media.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({Key? key}) : super(key: key);

  @override
  _WatchlistPageState createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  List<MediaEntry> _mediaList = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';
  String _selectedSort = 'Title'; // default sort
  String _searchQuery = '';

  final List<String> _filters = ['All', 'Movie','Book', 'Game'];
  final List<String> _sortOptions = ['Title', 'Rating', 'Status'];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMedia() async {
    final data = await DBHelper.instance.getAllMedia();
    setState(() {
      _mediaList = data;
      _isLoading = false;
    });
  }

  // Apply filter, search, and sort all at once
  List<MediaEntry> get _processedList {
    List<MediaEntry> list = _mediaList;

    // 1. Filter by type
    if (_selectedFilter != 'All') {
      list = list.where((m) => m.type == _selectedFilter).toList();
    }

    // 2. Filter by search query
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((m) =>
              m.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // 3. Sort
    if (_selectedSort == 'Title') {
      list.sort((a, b) => a.title.compareTo(b.title));
    } else if (_selectedSort == 'Rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating)); // highest first
    } else if (_selectedSort == 'Status') {
      list.sort((a, b) => a.status.compareTo(b.status));
    }

    return list;
  }

  void _addOrEditMedia({
    required bool add,
    required MediaEntry entry,
  }) async {
    MediaEdit mediaEdit = MediaEdit(action: '', mediaEntry: entry);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMedia(
          add: add,
          index: 0,
          mediaEdit: mediaEdit,
        ),
        fullscreenDialog: true,
      ),
    );

    if (result != null) {
      mediaEdit = result;
    }

    if (mediaEdit.action == 'Save') {
      if (add) {
        await DBHelper.instance.insertMedia(mediaEdit.mediaEntry);
      } else {
        await DBHelper.instance.updateMedia(mediaEdit.mediaEntry);
      }
      _loadMedia();
    }
  }

  IconData _getMediaIcon(String type) {
    if (type == 'Movie') return Icons.movie;
    if (type == 'Game') return Icons.sports_esports;
    return Icons.book;
  }

  // Search bar
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by title...',
          prefixIcon: const Icon(Icons.search, color: Colors.blue),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  // Filter buttons
  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Sort dropdown
  Widget _buildSortBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Row(
        children: [
          const Icon(Icons.sort, color: Colors.grey, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Sort by:',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(width: 8),
          ...(_sortOptions.map((option) {
            final isSelected = _selectedSort == option;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSort = option;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      isSelected ? Colors.deepPurple : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList()),
        ],
      ),
    );
  }

  Widget _buildListView() {
    final list = _processedList;

    if (list.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isNotEmpty
              ? 'No results found for "$_searchQuery"'
              : _selectedFilter == 'All'
                  ? 'Your list is empty! Tap + to add media.'
                  : 'No ${_selectedFilter}s in your list yet.',
          style: const TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (BuildContext context, int index) {
        MediaEntry entry = list[index];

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
          onDismissed: (direction) async {
            await DBHelper.instance.deleteMedia(entry.id);
            _loadMedia();
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurple.shade100,
                child: Icon(_getMediaIcon(entry.type),
                    color: Colors.deepPurple),
              ),
              title: Text(entry.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  "${entry.status} • ${entry.rating.toInt()} Stars"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.grey),
              onTap: () {
                _addOrEditMedia(add: false, entry: entry);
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSearchBar(),
                _buildFilterBar(),
                _buildSortBar(),
                Expanded(child: _buildListView()),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _addOrEditMedia(
            add: true,
            entry: MediaEntry(
              id: MediaEntry.generateId(),
              title: '',
              type: 'Movie',
              status: 'Plan to Watch',
              rating: 3.0,
              review: '',
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}