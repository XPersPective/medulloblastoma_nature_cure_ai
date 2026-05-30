import 'dart:convert';
import 'package:http/http.dart' as http;

class LiteratureEngine {
  // Uses Europe PMC REST API to fetch recent open access articles
  Future<List<Map<String, dynamic>>> fetchRecentArticles(String keyword) async {
    final query = Uri.encodeComponent('("$keyword" AND "medulloblastoma")');
    final url = 'https://www.ebi.ac.uk/europepmc/webservices/rest/search?query=$query&format=json&resultType=lite&cursorMark=*&pageSize=10';
    
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final results = body['resultList']['result'] as List;
        
        return results.map((item) {
          return {
            'id': item['pmid'] ?? item['id'],
            'title': item['title'],
            'journal': item['journalTitle'],
            'pubYear': item['pubYear'],
          };
        }).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching literature: \$e");
      return [];
    }
  }
}
