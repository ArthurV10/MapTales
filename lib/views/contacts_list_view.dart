import 'dart:io';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/contact_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Para navegar se quiser ver no mapa (opcional, ou podemos detalhar aqui)

class ContactsListView extends StatefulWidget {
  const ContactsListView({super.key});

  @override
  State<ContactsListView> createState() => _ContactsListViewState();
}

class _ContactsListViewState extends State<ContactsListView> {
  List<ContactModel> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return;

    final list = await DBHelper().getContacts(userId);
    setState(() {
      _contacts = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meus Locais',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading:
            false, // Esconde o back button se estivermos na bottom bar
      ),
      body: _contacts.isEmpty
          ? const Center(child: Text('Nenhum local salvo ainda.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final contact = _contacts[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                        image:
                            (contact.coverImage != null &&
                                contact.coverImage!.isNotEmpty)
                            ? DecorationImage(
                                image: FileImage(File(contact.coverImage!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child:
                          (contact.coverImage == null ||
                              contact.coverImage!.isEmpty)
                          ? const Icon(Icons.place, color: Colors.indigo)
                          : null,
                    ),
                    title: Text(
                      contact.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          contact.description ?? 'Sem descrição',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${contact.images.length} fotos',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
