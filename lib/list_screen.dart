import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'influencer.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late Future<List<Influencer>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<Influencer>> _fetch() async {
    final rows = await Supabase.instance.client
        .from('influencers')
        .select()
        .order('followers', ascending: false)
        .timeout(const Duration(seconds: 10));
    return rows.map(Influencer.fromMap).toList();
  }

  void _reload() {
    setState(() {
      _future = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Influencer Tracker'),
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Influencer>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                  ElevatedButton(onPressed: _reload, child: const Text('Retry')),
                ],
              ),
            );
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No influencers yet'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final person = list[index];
              return ListTile(
                title: Text(person.name),
                subtitle: Text('${person.platform} • ${person.followers} followers'),
                trailing: person.contacted
                    ? const Icon(Icons.check_circle, semanticLabel: 'Contacted')
                    : null,
                onTap: () {},
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}