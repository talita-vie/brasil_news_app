import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/news_model.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Usamos 'app_noticias_v5.db' para garantir que todas as tabelas novas (profile, history, etc.) 
    // sejam criadas do zero, evitando erros de migração durante o desenvolvimento.
    String path = join(await getDatabasesPath(), 'app_noticias_v5.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        // 1. Tabela de Configurações (Tema)
        db.execute('CREATE TABLE settings(id INTEGER PRIMARY KEY, isDarkMode INTEGER)');
        
        // 2. Tabela de Sessão (Login persistente)
        db.execute('CREATE TABLE session(id INTEGER PRIMARY KEY, isLoggedIn INTEGER)');
        
        // 3. Tabela de Favoritos (Bookmarks)
        // A URL serve como ID único para evitar duplicatas
        db.execute('CREATE TABLE bookmarks(url TEXT PRIMARY KEY, title TEXT, description TEXT, urlToImage TEXT)');

        // 4. Tabela de Histórico
        // readAt guarda a data/hora da leitura para ordenar
        db.execute('CREATE TABLE history(url TEXT PRIMARY KEY, title TEXT, description TEXT, urlToImage TEXT, readAt TEXT)');

        // 5. Tabela de Perfil do Usuário
        db.execute('CREATE TABLE profile(id INTEGER PRIMARY KEY, name TEXT, email TEXT, phone TEXT, photoPath TEXT)');
        
        // Cria um perfil padrão inicial para não ficar vazio
        db.insert('profile', {'id': 1, 'name': 'Estudante Mobile', 'email': 'aluno@faculdade.edu.br', 'phone': '', 'photoPath': ''});
      },
    );
  }

  // ==========================================================================
  // MÉTODOS DE PERFIL (Login, Cadastro e Edição)
  // ==========================================================================

  // Salva ou Atualiza o Perfil do usuário
  Future<void> saveProfile({required String name, required String email, String? phone, String? photoPath}) async {
    final db = await database;
    await db.insert(
      'profile',
      {'id': 1, 'name': name, 'email': email, 'phone': phone ?? '', 'photoPath': photoPath ?? ''},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Recupera os dados do Perfil
  Future<Map<String, dynamic>> getProfile() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('profile', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return {'name': 'Usuário', 'email': 'email@exemplo.com', 'photoPath': ''};
  }

  // Valida se o usuário existe (Simulação de Login)
  Future<bool> validateUser(String email, String password) async {
    // Admin padrão sempre funciona (Backdoor para testes/professor)
    if (email == 'admin' && password == '1234') return true;

    final db = await database;
    
    // Verifica se o e-mail digitado bate com o e-mail salvo no perfil
    // (Num app real, verificaríamos também a senha com hash)
    final List<Map<String, dynamic>> maps = await db.query(
      'profile', 
      where: 'email = ?', 
      whereArgs: [email]
    );
    
    return maps.isNotEmpty;
  }

  // ==========================================================================
  // MÉTODOS DE CONFIGURAÇÃO (Tema e Sessão)
  // ==========================================================================

  Future<void> saveTheme(bool isDark) async {
    final db = await database;
    await db.insert('settings', {'id': 1, 'isDarkMode': isDark ? 1 : 0}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> getTheme() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('settings', where: 'id = ?', whereArgs: [1]);
    return maps.isNotEmpty && maps.first['isDarkMode'] == 1;
  }

  Future<void> saveLoginState(bool isLoggedIn) async {
    final db = await database;
    await db.insert('session', {'id': 1, 'isLoggedIn': isLoggedIn ? 1 : 0}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> isLoggedIn() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('session', where: 'id = ?', whereArgs: [1]);
    return maps.isNotEmpty && maps.first['isLoggedIn'] == 1;
  }

  // ==========================================================================
  // MÉTODOS DE FAVORITOS (Bookmarks)
  // ==========================================================================

  // Adiciona ou Remove (Toggle)
  Future<void> toggleBookmark(NewsArticle article) async {
    final db = await database;
    var exists = await db.query('bookmarks', where: 'url = ?', whereArgs: [article.url]);
    
    if (exists.isNotEmpty) {
      await db.delete('bookmarks', where: 'url = ?', whereArgs: [article.url]);
    } else {
      await db.insert('bookmarks', article.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // Verifica se já está salvo (para pintar o ícone)
  Future<bool> isBookmarked(String url) async {
    final db = await database;
    var res = await db.query('bookmarks', where: 'url = ?', whereArgs: [url]);
    return res.isNotEmpty;
  }

  // Lista todos os favoritos
  Future<List<NewsArticle>> getBookmarks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bookmarks');
    return List.generate(maps.length, (i) => NewsArticle.fromMap(maps[i]));
  }

  // ==========================================================================
  // MÉTODOS DE HISTÓRICO
  // ==========================================================================

  Future<void> addToHistory(NewsArticle article) async {
    final db = await database;
    Map<String, dynamic> data = article.toMap();
    data['readAt'] = DateTime.now().toIso8601String(); // Salva data atual
    
    await db.insert('history', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<NewsArticle>> getHistory() async {
    final db = await database;
    // Retorna ordenado do mais recente para o mais antigo
    final List<Map<String, dynamic>> maps = await db.query('history', orderBy: 'readAt DESC');
    return List.generate(maps.length, (i) => NewsArticle.fromMap(maps[i]));
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }
}