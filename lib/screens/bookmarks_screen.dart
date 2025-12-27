import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/news_model.dart';
import 'article_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<NewsArticle> bookmarks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  // Função para recarregar a lista sempre que a tela aparecer
  Future<void> _loadBookmarks() async {
    final list = await DBService().getBookmarks();
    if (mounted) {
      setState(() {
        bookmarks = list;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Itens Salvos'),
        centerTitle: true,
        // Botão de atualizar manual
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadBookmarks)],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookmarks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark_border, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      const Text("Você ainda não salvou nada.", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bookmarks.length,
                  itemBuilder: (context, index) {
                    final news = bookmarks[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            news.urlToImage,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(width: 80, height: 80, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                          ),
                        ),
                        title: Text(news.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Toque para ler", style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await DBService().toggleBookmark(news);
                            _loadBookmarks(); // Recarrega a lista ao deletar
                          },
                        ),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ArticleScreen(article: news)));
                        },
                      ),
                    );
                  },
                ),
    );
  }
}