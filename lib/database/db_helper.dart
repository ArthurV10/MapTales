import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  factory DBHelper() {
    return _instance;
  }

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(
      await getDatabasesPath(),
      'map_tales_v4.db',
    ); // V4 para incluir userId na tabela contacts
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabela 1: Dados do Local
    await db.execute('''
      CREATE TABLE contacts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        name TEXT,
        email TEXT,
        phone TEXT,
        latitude REAL,
        longitude REAL,
        description TEXT
      )
    ''');

    // Tabela 2: Fotos do Local (Relação 1 para N)
    await db.execute('''
      CREATE TABLE contact_photos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contact_id INTEGER,
        path TEXT,
        FOREIGN KEY(contact_id) REFERENCES contacts(id) ON DELETE CASCADE
      )
    ''');

    // Tabela 3: Usuários (Login)
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT
      )
    ''');
  }

  // --- CRUD ATUALIZADO ---

  // 1. INSERIR (Contato + Fotos)
  Future<int> insertContact(ContactModel contact) async {
    Database db = await database;

    // A. Salva o contato e pega o ID gerado
    int contactId = await db.insert('contacts', contact.toMap());

    // B. Salva as fotos na tabela secundária
    for (String path in contact.images) {
      await db.insert('contact_photos', {
        'contact_id': contactId,
        'path': path,
      });
    }

    return contactId;
  }

  // 2. LISTAR TODOS (Filtrado por Usuário)
  // Agora exige o userId para garantir privacidade
  Future<List<ContactModel>> getContacts(int userId) async {
    Database db = await database;

    // A. Pega contatos APENAS do usuário logado
    final List<Map<String, dynamic>> contactMaps = await db.query(
      'contacts',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    List<ContactModel> list = [];

    for (var map in contactMaps) {
      int id = map['id'];

      // B. Para cada contato, busca as fotos dele
      final List<Map<String, dynamic>> photoMaps = await db.query(
        'contact_photos',
        where: 'contact_id = ?',
        whereArgs: [id],
      );

      // Transforma a lista de maps em lista de Strings
      List<String> photos = photoMaps.map((e) => e['path'] as String).toList();

      // Cria o modelo completo
      list.add(ContactModel.fromMap(map, photos));
    }

    return list;
  }

  // 3. ATUALIZAR
  Future<int> updateContact(ContactModel contact) async {
    Database db = await database;

    // A. Atualiza dados básicos
    int result = await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );

    // B. Atualiza fotos: Estratégia "Limpar e Inserir de Novo" (Mais simples)
    // Primeiro deleta todas as fotos antigas desse contato
    await db.delete(
      'contact_photos',
      where: 'contact_id = ?',
      whereArgs: [contact.id],
    );

    // Depois insere a lista nova atualizada
    for (String path in contact.images) {
      await db.insert('contact_photos', {
        'contact_id': contact.id,
        'path': path,
      });
    }

    return result;
  }

  // 4. DELETAR
  Future<int> deleteContact(int id) async {
    Database db = await database;
    // O Cascade delete deve cuidar das fotos, mas por garantia deletamos fotos primeiro
    await db.delete('contact_photos', where: 'contact_id = ?', whereArgs: [id]);
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  // --- 5. AUTH METHODS ---
  Future<int> registerUser(String name, String email, String password) async {
    Database db = await database;
    try {
      return await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
      });
    } catch (e) {
      // Provavelmente email duplicado
      return -1;
    }
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }
}
