import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/news_model.dart';
import 'article_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<NewsArticle> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() async {
    final list = await DBService().getHistory();
    if (mounted) setState(() => history = list);
  }

  void _clearHistory() async {
    await DBService().clearHistory();
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Leitura'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: "Limpar Histórico",
            onPressed: _clearHistory,
          )
        ],
      ),
      body: history.isEmpty
          ? const Center(child: Text("Seu histórico está vazio."))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final news = history[index];
                return ListTile(
                  leading: const Icon(Icons.history, color: Colors.grey),
                  title: Text(news.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: const Text("Lido recentemente"),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ArticleScreen(article: news)));
                  },
                );
              },
            ),
    );
  }
}