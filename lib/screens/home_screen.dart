import 'package:flutter/material.dart';
import '../services/db.dart';
import '../models/hymn.dart';
import '../widgets/hymn_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Hymn>> _hymnsFuture;

  @override
  void initState() {
    super.initState();
    _hymnsFuture = DBProvider.getAllByNumber();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Hymn>>(
      future: _hymnsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final hymns = snapshot.data ?? [];
        return ListView.builder(
          itemCount: hymns.length,
          itemBuilder: (context, index) {
            final hymn = hymns[index];
            return HymnTile(
              hymn: hymn,
              onTap: () {
                Navigator.pushNamed(context, '/hymn/${hymn.number}');
              },
            );
          },
        );
      },
    );
  }
}
