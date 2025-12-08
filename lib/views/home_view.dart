import 'package:flutter/material.dart';
import 'contacts_list_view.dart';
import 'map_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 1; // Começa no Mapa (Centro)

  // Chave para controlar o MapView
  final GlobalKey<State<MapView>> _mapKey = GlobalKey();

  Future<void> _onCenterLocation() async {
    // Muda para a aba do mapa se não estiver nela
    if (_currentIndex != 1) {
      setState(() => _currentIndex = 1);
      // Pequeno delay para garantir que o widget foi construído
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // Chama o método moveToUserLocation do estado do MapView
    final mapState = _mapKey.currentState;
    if (mapState != null) {
      // ignore: avoid_dynamic_calls
      (mapState as dynamic).moveToUserLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lista de telas
    final List<Widget> screens = [
      const ContactsListView(),
      MapView(key: _mapKey), // Passamos a chave aqui
      Container(), // Placeholder para manter índice 2 se necessário, ou só usamos 2 telas reais
    ];

    return Scaffold(
      body: Stack(
        children: [
          // 1. Conteúdo Principal
          IndexedStack(index: _currentIndex, children: screens),

          // 2. Barra Flutuante Customizada (Estilo "Card")
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(35),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Botão Esquerdo: Centralizar Localização (Agora na Esquerda)
                  IconButton(
                    icon: const Icon(
                      Icons.my_location,
                      size: 30,
                      color: Colors.grey,
                    ),
                    onPressed: _onCenterLocation,
                  ),

                  // Botão Central: Busca (Mapa)
                  GestureDetector(
                    onTap: () {
                      setState(() => _currentIndex = 1);
                    },
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: const BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent,
                            blurRadius: 8,
                            spreadRadius: 1,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),

                  // Botão Direito: Lista (Agora na Direita)
                  IconButton(
                    icon: Icon(
                      Icons.list_alt_rounded,
                      size: 30,
                      color: _currentIndex == 0
                          ? Colors.blueAccent
                          : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() => _currentIndex = 0);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
