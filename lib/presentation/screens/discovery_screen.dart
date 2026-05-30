import 'package:flutter/material.dart';
import '../../data/services/literature_engine.dart';
import '../../l10n/app_localizations.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({Key? key}) : super(key: key);

  @override
  _DiscoveryScreenState createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final LiteratureEngine _engine = LiteratureEngine();
  List<Map<String, dynamic>> _articles = [];
  bool _isLoading = false;

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final results = await _engine.fetchRecentArticles('curcumin OR "wnt inhibitor"');
    setState(() {
      _articles = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discovery)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchData,
              icon: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.cloud_download),
              label: Text(l10n.fetchLatest),
            ),
          ),
          Expanded(
            child: _articles.isEmpty && !_isLoading
                ? const Center(child: Text('Press the button to fetch latest research.'))
                : ListView.builder(
                    itemCount: _articles.length,
                    itemBuilder: (context, index) {
                      final item = _articles[index];
                      return ListTile(
                        leading: const Icon(Icons.article),
                        title: Text(item['title'] ?? 'Unknown Title'),
                        subtitle: Text('${item['journal']} (${item['pubYear']})'),
                        trailing: Text('PMID: ${item['id']}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
