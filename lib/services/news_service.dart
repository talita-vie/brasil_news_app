import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  final String _rssToJsonBase = 'https://api.rss2json.com/v1/api.json?rss_url=';

  final Map<String, String> _feeds = {
    'Geral': 'https://g1.globo.com/rss/g1/',
    'Esportes': 'https://ge.globo.com/rss/ge/',
    'Tecnologia': 'https://g1.globo.com/rss/g1/tecnologia/',
    'Economia': 'https://g1.globo.com/rss/g1/economia/',
    'Política': 'https://g1.globo.com/rss/g1/politica/',
    'Mundo': 'https://g1.globo.com/rss/g1/mundo/',
  };

  Future<List<NewsArticle>> getTopHeadlines({String? category}) async {
    String categoryKey = category ?? 'Geral';
    // Para garantir que a categoria existe, senão vai para Geral
    if (!_feeds.containsKey(categoryKey)) {
      // Tenta capitalizar a primeira letra (ex: "esportes" -> "Esportes")
      String capitalized = categoryKey[0].toUpperCase() + categoryKey.substring(1).toLowerCase();
      if (_feeds.containsKey(capitalized)) {
        categoryKey = capitalized;
      } else {
        categoryKey = 'Geral';
      }
    }

    String feedUrl = _feeds[categoryKey]!;
    final url = Uri.parse('$_rssToJsonBase$feedUrl');

    print("--> Buscando $categoryKey...");

    try {
      // Timeout de 10 segundos para não travar o app
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        
        if (jsonResponse['status'] == 'ok') {
          final List<dynamic> items = jsonResponse['items'];

          return items.map((item) {
            return NewsArticle(
              title: item['title'] ?? 'Sem título',
              description: _cleanDescription(item['description'] ?? ''),
              // Lógica melhorada para imagens:
              urlToImage: (item['thumbnail'] != null && item['thumbnail'].toString().isNotEmpty) 
                  ? item['thumbnail'] 
                  : (item['enclosure'] != null && item['enclosure']['link'] != null)
                      ? item['enclosure']['link'] // Tenta pegar do enclosure se thumbnail falhar
                      : 'https://s2.glbimg.com/Q8ZRe76p3wM_C_bJ0j5W-A3vO5E=/i.s3.glbimg.com/v1/AUTH_59edd422c0c84a879bd37670ae4f538a/internal_photos/bs/2024/B/x/t1vI2vTGu6xJ4k50vj8A/g1-placeholder.jpg',
              url: item['link'] ?? '',
            );
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print("Erro ou Timeout: $e");
      return [];
    }
  }

  String _cleanDescription(String htmlText) {
    // Remove tags HTML e limita tamanho para não pesar
    String text = htmlText.replaceAll(RegExp(r'<[^>]*>'), '').trim();
    return text.length > 200 ? text.substring(0, 200) : text;
  }
}