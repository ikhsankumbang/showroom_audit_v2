import 'package:flutter/material.dart';
import 'audit_data.dart';
import 'category_detail_screen.dart';

class AuditStep1Screen extends StatefulWidget {
  const AuditStep1Screen({super.key});

  @override
  State<AuditStep1Screen> createState() => _AuditStep1ScreenState();
}

class _AuditStep1ScreenState extends State<AuditStep1Screen> {
  // Store progress: CategoryID -> { 'completed': boolean, 'score': double }
  final Map<String, Map<String, dynamic>> _categoryProgress = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Audit Session'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: kAuditCategories.length,
        itemBuilder: (context, index) {
          final category = kAuditCategories[index];
          final progress = _categoryProgress[category.id];
          final bool isDone = progress != null && progress['completed'] == true;
          final int score = progress != null ? progress['scoreCount'] ?? 0 : 0;
          final int totalItems = category.questions.length;

          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDone ? Colors.green.shade100 : Colors.indigo.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category.icon, 
                  color: isDone ? Colors.green : Colors.indigo
                ),
              ),
              title: Text(
                category.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                isDone 
                   ? "Selesai (Nilai Terisi: $score/$totalItems)" 
                   : "Belum Diisi ($totalItems Poin)",
                style: TextStyle(
                  color: isDone ? Colors.green : Colors.grey
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () async {
                // Navigate to Detail and wait for result
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryDetailScreen(category: category)
                  ),
                );

                if (result != null && result is Map) {
                  // Calculate dummy completion logic (just counting answered items)
                  Map scores = result['scores'];
                  setState(() {
                    _categoryProgress[category.id] = {
                      'completed': true,
                      'scoreCount': scores.length
                    };
                  });
                }
              },
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isAllCompleted() 
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All Data Submitted!'))
                  );
                  Navigator.pop(context); // Finish
                } 
              : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.green,
            disabledBackgroundColor: Colors.grey.shade300,
          ),
          child: const Text('FINALIZE AUDIT', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  bool _isAllCompleted() {
    return _categoryProgress.length == kAuditCategories.length;
  }
}
