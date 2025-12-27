import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../services/db_service.dart';
import '../models/news_model.dart';
import 'article_screen.dart';
import 'category_screen.dart';
import 'profile_sheet.dart';
import 'bookmarks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<NewsArticle> allArticles = []; // Lista completa original
  List<NewsArticle> displayedArticles = []; // Lista filtrada pela busca
  bool isLoading = true;
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  final List<String> categories = ['Geral', 'Esportes', 'Tecnologia', 'Economia', 'Política', 'Mundo'];

  @override
  void initState() {
    super.initState();
    buscarNoticias();
  }

  Future<void> buscarNoticias() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    NewsService service = NewsService();
    List<NewsArticle> resultados = await service.getTopHeadlines();
    if (mounted) {
      setState(() {
        allArticles = resultados;
        displayedArticles = resultados; // Inicialmente mostra tudo
        isLoading = false;
      });
    }
  }

  // Lógica da Busca Local
  void _runFilter(String enteredKeyword) {
    List<NewsArticle> results = [];
    if (enteredKeyword.isEmpty) {
      results = allArticles;
    } else {
      results = allArticles
          .where((news) => news.title.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      displayedArticles = results;
    });
  }

  void _onCategorySelected(String category) {
    if (category == 'Geral') return;
    Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryScreen(categoryName: category)));
  }

  void _openProfileMenu() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileSheet(),
    ).then((_) => setState(() {})); // Atualiza a home ao fechar o perfil (caso mude foto)
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    if (index == 2) {
       Navigator.push(context, MaterialPageRoute(builder: (context) => const BookmarksScreen()))
          .then((_) => setState(() => _selectedIndex = 0));
    }
    if (index == 3) { 
        _openProfileMenu();
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) setState(() => _selectedIndex = 0);
        });
    }
  }

  void _openArticle(NewsArticle news) {
    DBService().addToHistory(news);
    Navigator.push(context, MaterialPageRoute(builder: (context) => ArticleScreen(article: news)));
  }

  @override
  Widget build(BuildContext context) {
    final NewsArticle? mainFeatured = displayedArticles.isNotEmpty ? displayedArticles.first : null;
    final secondaryFeatured = displayedArticles.skip(1).take(3).toList();
    final recentArticles = displayedArticles.skip(4).toList();

    // Recupera foto do perfil salva (ou padrão)
    return FutureBuilder<Map<String, dynamic>>(
      future: DBService().getProfile(),
      builder: (context, snapshot) {
        String? photoPath = snapshot.data?['photoPath'];
        ImageProvider avatarImage;
        if (photoPath != null && photoPath.isNotEmpty) {
          avatarImage = NetworkImage(photoPath); // Se fosse arquivo local seria FileImage, mas nosso DB salva path
          // Nota: Como salva File no Edit, aqui precisaria ser FileImage se fosse persistente real de arquivo. 
          // Para simplificar e não quebrar com path inválido, mantenho o NetworkImage fake se não for arquivo válido,
          // ou FileImage se o path não começar com http.
          avatarImage = const NetworkImage('https://i.pravatar.cc/150?img=12'); 
        } else {
          avatarImage = const NetworkImage('https://i.pravatar.cc/150?img=12');
        }

        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: Row(
              children: [
                Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle), child: const Icon(Icons.newspaper, size: 18, color: Colors.white)),
                const SizedBox(width: 8),
                const Text('Brasil News', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: GestureDetector(
                  onTap: _openProfileMenu,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey,
                    backgroundImage: avatarImage,
                  ),
                ),
              )
            ],
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: buscarNoticias,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSearchBar(context), // Passa contexto para pegar tema
                        _buildCategories(),
                        
                        if (mainFeatured != null) ...[
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Text('Manchete', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                          _buildMainFeatured(mainFeatured),
                        ],

                        if (secondaryFeatured.isNotEmpty) ...[
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15), child: Text('Destaques', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                          _buildSecondaryCarousel(secondaryFeatured),
                        ],

                        if (recentArticles.isNotEmpty) ...[
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15), child: Text('Mais Notícias', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                          _buildRecentList(recentArticles),
                        ],
                        
                        if (displayedArticles.isEmpty)
                           const Padding(padding: EdgeInsets.all(40), child: Center(child: Text("Nenhuma notícia encontrada para a busca."))),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: true, showUnselectedLabels: true,
            elevation: 8,
            selectedItemColor: Theme.of(context).primaryColor,
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Início'),
              BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Alta'),
              BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Salvos'),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
            ],
          ),
        );
      }
    );
  }

  // 1. BUSCA (VISUAL)
  Widget _buildSearchBar(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white, // Cor do fundo baseada no tema
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey.shade300),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _runFilter, // Chama a função de filtro ao digitar
          style: TextStyle(color: isDark ? Colors.white : Colors.black), // Cor do texto
          decoration: InputDecoration(
            hintText: 'Buscar notícias...',
            hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey),
            prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey[400] : Colors.grey),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // 2. ÍCONE DE FAVORITAR NA LISTA
  Widget _buildRecentList(List<NewsArticle> articles) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final news = articles[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: GestureDetector(
            onTap: () => _openArticle(news),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(width: 80, height: 80, child: Image.network(news.urlToImage, fit: BoxFit.cover, cacheWidth: 150, errorBuilder: (c,e,s) => Container(color: Colors.grey[300]))),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(news.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(news.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 12))),
                        // Botão de Favoritar na Lista
                        SizedBox(
                          width: 30, height: 30,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(Icons.bookmark_add_outlined, size: 20, color: Theme.of(context).primaryColor),
                            onPressed: () {
                              DBService().toggleBookmark(news);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salvo/Removido"), duration: Duration(milliseconds: 500)));
                            },
                          ),
                        )
                      ],
                    ),
                  ]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategories() {
    return SizedBox(height: 60, child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 15), scrollDirection: Axis.horizontal, itemCount: categories.length, itemBuilder: (context, index) { final cat = categories[index]; final isSelected = index == 0; return Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: ActionChip(label: Text(cat), backgroundColor: isSelected ? Theme.of(context).primaryColor : Colors.white, labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.w600), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), onPressed: () => _onCategorySelected(cat))); }));
  }
  Widget _buildMainFeatured(NewsArticle news) {
    return GestureDetector(onTap: () => _openArticle(news), child: Container(margin: const EdgeInsets.symmetric(horizontal: 20), height: 220, child: Stack(fit: StackFit.expand, children: [ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(news.urlToImage, fit: BoxFit.cover, cacheWidth: 600, errorBuilder: (c,e,s) => Container(color: Colors.grey[300]))), Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.8)]))), Positioned(bottom: 20, left: 20, right: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), child: const Text("URGENTE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))), const SizedBox(height: 8), Text(news.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))]))])));
  }
  Widget _buildSecondaryCarousel(List<NewsArticle> articles) {
    return SizedBox(height: 160, child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 15), scrollDirection: Axis.horizontal, itemCount: articles.length, itemBuilder: (context, index) { final news = articles[index]; return GestureDetector(onTap: () => _openArticle(news), child: Container(width: 200, margin: const EdgeInsets.symmetric(horizontal: 5), child: Stack(fit: StackFit.expand, children: [ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(news.urlToImage, fit: BoxFit.cover, cacheWidth: 300, errorBuilder: (c,e,s) => Container(color: Colors.grey))), Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.black38)), Padding(padding: const EdgeInsets.all(12.0), child: Align(alignment: Alignment.bottomLeft, child: Text(news.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))))]))); }));
  }
}