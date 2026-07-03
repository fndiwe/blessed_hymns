import 'package:flutter/material.dart';
import '../services/db.dart';
import '../models/hymn.dart';
import '../widgets/hymn_tile.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Hymn>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _refreshFavorites();
  }

  void _refreshFavorites() {
    _favoritesFuture = DBProvider.getFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Hymn>>(
      future: _favoritesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final favorites = snapshot.data ?? [];
        if (favorites.isEmpty) {
          return const Center(
            child: Text('No favorites yet', style: TextStyle(fontSize: 18)),
          );
        }
        return ListView.builder(
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final hymn = favorites[index];
            return HymnTile(
              hymn: hymn,
              onTap: () async {
                await Navigator.pushNamed(context, '/hymn/${hymn.number}');
                setState(() => _refreshFavorites());
              },
            );
          },
        );
      },
    );
  }
}
