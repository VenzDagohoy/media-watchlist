import 'package:flutter/material.dart';
import '../classes/database.dart';
import 'dart:math';

class EditMedia extends StatefulWidget {
  final bool add;
  final int index;
  final MediaEdit mediaEdit;

  const EditMedia({Key? key, required this.add, required this.index, required this.mediaEdit}) : super(key: key);

  @override
  _EditMediaState createState() => _EditMediaState();
}

class _EditMediaState extends State<EditMedia> {
  late MediaEdit _mediaEdit;
  late String _title;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();
  
  String _selectedType = 'Movie';
  String _selectedStatus = 'Plan to Watch';
  double _currentRating = 3.0;

  final List<String> _types = ['Movie', 'Book', 'Game'];
  final List<String> _statuses = ['Plan to Watch', 'Playing/Watching', 'Completed'];

  @override
  void initState() {
    super.initState();
    _mediaEdit = MediaEdit(action: 'Cancel', mediaEntry: widget.mediaEdit.mediaEntry);
    _title = widget.add ? 'Add Media' : 'Edit Media';
    _mediaEdit.mediaEntry = widget.mediaEdit.mediaEntry;

    if (!widget.add) {
      _titleController.text = _mediaEdit.mediaEntry.title;
      _reviewController.text = _mediaEdit.mediaEntry.review;
      _selectedType = _mediaEdit.mediaEntry.type;
      _selectedStatus = _mediaEdit.mediaEntry.status;
      _currentRating = _mediaEdit.mediaEntry.rating;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Title Field
              TextField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Title', icon: Icon(Icons.title)),
              ),
              const SizedBox(height: 16),
              
              // Type Dropdown
              Row(
                children: [
                  const Icon(Icons.category, color: Colors.grey),
                  const SizedBox(width: 16),
                  DropdownButton<String>(
                    value: _selectedType,
                    items: _types.map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (newValue) => setState(() => _selectedType = newValue!),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              Row(
                children: [
                  const Icon(Icons.play_circle_filled, color: Colors.grey),
                  const SizedBox(width: 16),
                  DropdownButton<String>(
                    value: _selectedStatus,
                    items: _statuses.map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (newValue) => setState(() => _selectedStatus = newValue!),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Rating Slider
              Text('Rating: ${_currentRating.toInt()} Stars', style: const TextStyle(color: Colors.grey)),
              Slider(
                value: _currentRating,
                min: 1,
                max: 5,
                divisions: 4,
                label: _currentRating.toInt().toString(),
                onChanged: (double value) => setState(() => _currentRating = value),
              ),

              // Review Field
              TextField(
                controller: _reviewController,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Review / Notes', icon: Icon(Icons.subject)),
                maxLines: null,
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    style: TextButton.styleFrom(backgroundColor: Colors.grey.shade200),
                    onPressed: () {
                      _mediaEdit.action = 'Cancel';
                      Navigator.pop(context, _mediaEdit);
                    },
                    child: const Text('Cancel', style: TextStyle(color: Colors.black)),
                  ),
                  const SizedBox(width: 8.0),
                  TextButton(
                    style: TextButton.styleFrom(backgroundColor: Colors.deepPurple.shade100),
                    onPressed: () {
                      _mediaEdit.action = 'Save';
                      String newId = widget.add ? Random().nextInt(9999999).toString() : _mediaEdit.mediaEntry.id;
                      _mediaEdit.mediaEntry = MediaEntry(
                        id: newId,
                        title: _titleController.text.isEmpty ? "Unknown" : _titleController.text,
                        type: _selectedType,
                        status: _selectedStatus,
                        rating: _currentRating,
                        review: _reviewController.text,
                      );
                      Navigator.pop(context, _mediaEdit);
                    },
                    child: const Text('Save', style: TextStyle(color: Colors.deepPurple)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}