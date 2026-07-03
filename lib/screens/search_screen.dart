import 'package:flutter/material.dart';
import '../services/db.dart';
import '../models/hymn.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Hymn> _searchResults = [];
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    setState(() {
      _searchQuery = query;
      _isLoading = true;
    });

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    try {
      final results = await DBProvider.search(query);
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search hymns...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            onChanged: (_) => _performSearch(),
            onSubmitted: (_) => _performSearch(),
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              if (_isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_searchResults.isEmpty && _searchQuery.isNotEmpty) {
                return const Center(child: Text('No hymns found'));
              }
              if (_searchResults.isEmpty) {
                return const Center(
                  child: Text('Enter a hymn title to search'),
                );
              }
              return ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final hymn = _searchResults[index];
                  return ListTile(
                    title: Text(
                      hymn.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text('Hymn ${hymn.number}'),
                    onTap: () {
                      Navigator.pushNamed(context, '/hymn/${hymn.number}');
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
