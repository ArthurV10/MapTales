class ContactModel {
  final int? id;
  final int? userId; // Novo campo
  final String name;
  final String email;
  final String phone;
  final double latitude;
  final double longitude;
  final String? description;

  // Agora armazenamos uma LISTA de caminhos
  final List<String> images;

  ContactModel({
    this.id,
    this.userId, // Novo parâmetro
    required this.name,
    required this.email,
    required this.phone,
    required this.latitude,
    required this.longitude,
    this.description,
    this.images = const [], // Começa vazia por padrão
  });

  // Getter inteligente: A primeira foto da lista é a "Capa" (Ícone do mapa)
  String? get coverImage => images.isNotEmpty ? images.first : null;

  // Converte do Banco para o Modelo
  factory ContactModel.fromMap(
    Map<String, dynamic> map,
    List<String> photoPaths,
  ) {
    return ContactModel(
      id: map['id'],
      userId: map['userId'], // Lê do banco
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      description: map['description'],
      images: photoPaths, // Recebe a lista separada
    );
  }

  // Converte do Modelo para o Banco (Apenas dados do contato)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId, // Grava no banco
      'name': name,
      'email': email,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      // Nota: As imagens não vão aqui, elas vão para a tabela 'contact_photos'
    };
  }
}
