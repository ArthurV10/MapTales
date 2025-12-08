import 'dart:io';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/contact_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RankingView extends StatefulWidget {
  const RankingView({super.key});

  @override
  State<RankingView> createState() => _RankingViewState();
}

class _RankingViewState extends State<RankingView> {
  List<ContactModel> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadRanking();
  }

  Future<void> _loadRanking() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return;

    List<ContactModel> list = await DBHelper().getContacts(userId);
    // Ordenar por número de fotos (decrescente)
    list.sort((a, b) => b.images.length.compareTo(a.images.length));
    setState(() {
      _contacts = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Top Exploradores',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: _contacts.isEmpty
          ? const Center(
              child: Text('Salve locais e adicione fotos para ver o ranking!'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final contact = _contacts[index];

                // Medalhas para os top 3
                Widget? trophy;
                if (index == 0) {
                  trophy = const Icon(
                    Icons.emoji_events,
                    color: Colors.amber,
                    size: 30,
                  );
                } else if (index == 1)
                  trophy = const Icon(
                    Icons.emoji_events,
                    color: Colors.grey,
                    size: 28,
                  );
                else if (index == 2)
                  trophy = const Icon(
                    Icons.emoji_events,
                    color: Colors.brown,
                    size: 26,
                  );

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo[50],
                      child: Text(
                        "#${index + 1}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    title: Text(
                      contact.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${contact.images.length} fotos'),
                    trailing: trophy,
                  ),
                );
              },
            ),
    );
  }
}
