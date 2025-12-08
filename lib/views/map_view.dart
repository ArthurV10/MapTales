import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../models/contact_model.dart';
import '../database/db_helper.dart';
import '../utils/map_marker_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_view.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  late GoogleMapController mapController;
  final Set<Marker> _markers = {};

  // Controladores de Texto
  final _descriptionController = TextEditingController();
  final _titleController = TextEditingController();
  final _phoneController = TextEditingController();

  // Lista para manipular as fotos durante a edição (Caminhos dos arquivos)
  List<String> _selectedImages = [];
  String _userName = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadMarkersFromDatabase();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? '';
    });
  }

  // --- 1. CARREGAMENTO ---
  Future<void> _loadMarkersFromDatabase() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) return; // Se não tiver usuário, não carrega nada

    List<ContactModel> contacts = await DBHelper().getContacts(userId);
    _markers.clear();
    for (var contact in contacts) {
      await _addMarkerToSet(contact);
    }
    setState(() {});
  }

  Future<void> _addMarkerToSet(ContactModel contact) async {
    BitmapDescriptor icon;

    // Lógica do Ícone: Usa a "coverImage" (primeira foto da lista)
    if (contact.coverImage != null && contact.coverImage!.isNotEmpty) {
      if (await File(contact.coverImage!).exists()) {
        icon = await MapMarkerHelper.getCustomMarker(contact.coverImage!);
      } else {
        icon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueViolet,
        );
      }
    } else {
      icon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
    }

    _markers.add(
      Marker(
        markerId: MarkerId(contact.id.toString()),
        position: LatLng(contact.latitude, contact.longitude),
        icon: icon,
        onTap: () {
          _showStylishBottomPanel(contact);
        },
      ),
    );
  }

  // --- 2. PAINEL DE DETALHES (GALERIA) ---
  void _showStylishBottomPanel(ContactModel contact) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: 450, // Aumentei um pouco para caber melhor a galeria
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 20),
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Cabeçalho
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "Lat: ${contact.latitude.toStringAsFixed(4)}",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _showEditDialog(contact);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Descrição
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    (contact.description != null &&
                            contact.description!.isNotEmpty)
                        ? contact.description!
                        : "Sem descrição.",
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // --- GALERIA DE VISUALIZAÇÃO ---
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Galeria de Fotos",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: contact.images.isNotEmpty
                    ? ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: contact.images.length,
                        itemBuilder: (ctx, index) {
                          // A primeira foto é a capa
                          bool isCover = (index == 0);
                          return _buildPhotoCard(
                            contact.images[index],
                            isCover,
                          );
                        },
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            _buildNoPhotoCard(),
                            const SizedBox(width: 10),
                            const Text(
                              "Nenhuma foto adicionada.",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoCard(String path, bool isCover) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: DecorationImage(image: FileImage(File(path)), fit: BoxFit.cover),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      child: isCover
          ? Align(
              alignment: Alignment.topRight,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "Capa",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildNoPhotoCard() {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  // --- 3. LÓGICA DE CRIAÇÃO E EDIÇÃO ---

  void _startAddFlow(LatLng position) {
    final tempId = MarkerId("temp_${position.latitude}");
    setState(() {
      _markers.add(
        Marker(
          markerId: tempId,
          position: position,
          alpha: 0.6,
          icon: BitmapDescriptor.defaultMarker,
        ),
      );
    });

    _showContactDialog(
      position: position,
      onCancel: () {
        setState(() {
          _markers.removeWhere((m) => m.markerId == tempId);
        });
      },
      onSave: (model) async {
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getInt('userId');

        // Adiciona userId ao modelo antes de salvar
        final contactWithUser = ContactModel(
          userId: userId, // Importante!
          name: model.name,
          email: model.email,
          phone: model.phone,
          latitude: model.latitude,
          longitude: model.longitude,
          description: model.description,
          images: model.images,
        );

        await DBHelper().insertContact(contactWithUser);
        _loadMarkersFromDatabase();
      },
    );
  }

  void _showEditDialog(ContactModel contact) {
    _titleController.text = contact.name;
    _descriptionController.text = contact.description ?? "";
    _phoneController.text = contact.phone;

    // Carrega as imagens existentes para a edição
    _selectedImages = List.from(contact.images);

    _showContactDialog(
      position: LatLng(contact.latitude, contact.longitude),
      isEdit: true,
      onCancel: () {},
      onSave: (model) async {
        final updatedContact = ContactModel(
          id: contact.id,
          name: model.name,
          email: model.email,
          phone: model.phone,
          latitude: model.latitude,
          longitude: model.longitude,
          description: model.description,
          images: model.images, // Lista atualizada
        );

        await DBHelper().updateContact(updatedContact);
        _loadMarkersFromDatabase();
      },
      onDelete: () async {
        if (contact.id != null) {
          await DBHelper().deleteContact(contact.id!);
          _loadMarkersFromDatabase();
        }
      },
    );
  }

  void _showContactDialog({
    required LatLng position,
    required Function() onCancel,
    required Function(ContactModel) onSave,
    Function()? onDelete,
    bool isEdit = false,
  }) {
    if (!isEdit) {
      _titleController.clear();
      _descriptionController.clear();
      _phoneController.clear();
      _selectedImages = []; // Começa vazio
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(isEdit ? 'Editar Local' : 'Novo Local'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Nome do Local',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.place),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Descrição / Memória',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.notes),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 15),

                      // --- ÁREA DE SELEÇÃO DE MÚLTIPLAS FOTOS ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Fotos",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              // Selecionar múltiplas imagens
                              final List<XFile> photos = await _picker
                                  .pickMultiImage();
                              if (photos.isNotEmpty) {
                                setDialogState(() {
                                  // Adiciona os caminhos novos à lista existente
                                  _selectedImages.addAll(
                                    photos.map((e) => e.path),
                                  );
                                });
                              }
                            },
                            icon: const Icon(Icons.add_photo_alternate),
                            label: const Text("Adicionar"),
                          ),
                        ],
                      ),

                      // Lista horizontal de miniaturas
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: _selectedImages.isEmpty
                            ? const Center(
                                child: Text(
                                  "Nenhuma foto selecionada",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.all(8),
                                itemCount: _selectedImages.length,
                                itemBuilder: (ctx, index) {
                                  final path = _selectedImages[index];
                                  return Stack(
                                    children: [
                                      Container(
                                        width: 80,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          image: DecorationImage(
                                            image: FileImage(File(path)),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 2,
                                        right: 10,
                                        child: GestureDetector(
                                          onTap: () {
                                            setDialogState(() {
                                              _selectedImages.removeAt(index);
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (index == 0)
                                        Positioned(
                                          bottom: 2,
                                          left: 2,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            color: Colors.black54,
                                            child: const Text(
                                              "Capa",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 8,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (isEdit && onDelete != null)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Excluir'),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onCancel();
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.isEmpty) return;

                    final model = ContactModel(
                      name: _titleController.text,
                      email: 'email@local.com',
                      phone: _phoneController.text,
                      latitude: position.latitude,
                      longitude: position.longitude,
                      description: _descriptionController.text,
                      images: _selectedImages, // Salva a lista inteira!
                    );
                    Navigator.pop(context);
                    onSave(model);
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Column(
          children: [
            if (_userName.isNotEmpty)
              Text(
                'Olá, $_userName',
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            tooltip: 'Sair',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginView()),
                );
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(-5.090333, -42.810675),
              zoom: 13,
            ),
            markers: _markers,
            onMapCreated: (controller) => mapController = controller,
            onLongPress: _startAddFlow,
            onTap: _startAddFlow,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          Positioned(
            top: 10,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              child: ListTile(
                leading: const Icon(Icons.search, color: Colors.grey),
                title: Text(
                  "Pesquisar local...",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final userId = prefs.getInt('userId');
                  if (userId == null) return;

                  final selectedContact = await showSearch(
                    context: context,
                    delegate: ContactSearchDelegate(
                      await DBHelper().getContacts(userId),
                    ),
                  );

                  if (selectedContact != null) {
                    mapController.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(
                          selectedContact.latitude,
                          selectedContact.longitude,
                        ),
                        16,
                      ),
                    );
                    _showStylishBottomPanel(selectedContact);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Método público para ser chamado pela HomeView
  Future<void> moveToUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
      );
    } catch (e) {
      debugPrint('Erro ao obter localização: $e');
    }
  }
}

class ContactSearchDelegate extends SearchDelegate<ContactModel?> {
  final List<ContactModel> contacts;

  ContactSearchDelegate(this.contacts);

  @override
  String get searchFieldLabel => 'Pesquisar local...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList();
  }

  Widget _buildList() {
    final results = contacts.where((contact) {
      return contact.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final contact = results[index];
        return ListTile(
          leading: const Icon(Icons.place, color: Colors.indigo),
          title: Text(contact.name),
          subtitle: Text(contact.description ?? ''),
          onTap: () {
            close(context, contact);
          },
        );
      },
    );
  }
}
