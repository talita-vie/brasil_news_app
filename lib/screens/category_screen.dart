import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../models/news_model.dart';
import 'article_screen.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;

  const CategoryScreen({super.key, required this.categoryName});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<NewsArticle> articles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    carregarNoticias();
  }

  Future<void> carregarNoticias() async {
    NewsService service = NewsService();
    List<NewsArticle> resultados = await service.getTopHeadlines(category: widget.categoryName);
    
    if (mounted) {
      setState(() {
        articles = resultados;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        // A seta de voltar aparece automaticamente aqui
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : articles.isEmpty
              ? const Center(child: Text("Não foi possível carregar notícias."))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final news = articles[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ArticleScreen(article: news))),
                        child: Card(
                          elevation: 0,
                          color: Theme.of(context).cardTheme.color,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Imagem Otimizada
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 100, height: 100,
                                  child: Image.network(
                                    news.urlToImage, 
                                    fit: BoxFit.cover, 
                                    cacheWidth: 200, 
                                    errorBuilder: (c,e,s) => Container(color: Colors.grey[300], child: const Icon(Icons.image)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Texto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(news.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    const SizedBox(height: 8),
                                    Text(news.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}