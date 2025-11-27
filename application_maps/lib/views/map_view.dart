import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/contact_model.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  late GoogleMapController mapController;
  final Set<Marker> _markers = {};
  
  // Localização inicial (IFPI Central, por exemplo, ou Teresina)
  final LatLng _initialPosition = const LatLng(-5.090333, -42.810675);

  // Lista simulada de contatos (Posteriormente virá do Banco de Dados )
  final List<ContactModel> _contacts = [
    ContactModel(id: '1', name: 'João Silva', email: 'joao@ifpi.edu.br', latitude: -5.089, longitude: -42.811),
    ContactModel(id: '2', name: 'Maria Souza', email: 'maria@teste.com', latitude: -5.092, longitude: -42.809),
  ];

  @override
  void initState() {
    super.initState();
    _loadContactMarkers();
    _determinePosition();
  }

  // Requisito: Listar os contatos no mapa
  void _loadContactMarkers() {
    for (var contact in _contacts) {
      _markers.add(
        Marker(
          markerId: MarkerId(contact.id),
          position: LatLng(contact.latitude, contact.longitude),
          // Requisito Plus: Mudar icone (aqui mudamos a cor)
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: contact.name, // Requisito[cite: 58]: Visualizar dados
            snippet: contact.email,
            onTap: () {
              // Aqui você pode navegar para a tela de detalhes
              print("Clicou em ${contact.name}");
            },
          ),
        ),
      );
    }
    setState(() {});
  }

  // Requisito: Mostrar sua localização
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    // Se tiver permissão, o mapa vai mostrar a bolinha azul nativa
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Localização dos Contatos')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _initialPosition,
          zoom: 14.0,
        ),
        markers: _markers,
        myLocationEnabled: true, // Habilita a bolinha azul da localização 
        myLocationButtonEnabled: true,
        onMapCreated: (GoogleMapController controller) {
          mapController = controller;
        },
      ),
    );
  }
}