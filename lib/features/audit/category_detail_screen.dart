import 'dart:io';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'audit_data.dart';

class CategoryDetailScreen extends StatefulWidget {
  final AuditCategory category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  // Store Scores: Question -> 0-100 (Scale 0-4 translated to score or raw 1-5 scale)
  // Let's use 1-4 Scale: 1(Buruk), 2(Cukup), 3(Baik), 4(Sangat Baik/Perfect)
  final Map<String, int> _scores = {};
  
  // Store Evidence Photo Paths: Question -> FilePath
  final Map<String, String> _photos = {};

  final ImagePicker _picker = ImagePicker();

  Future<void> _takePhoto(String question) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera, 
        imageQuality: 50
      );
      
      if (photo != null) {
        setState(() {
          _photos[question] = photo.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error taking photo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.category.questions.length,
        itemBuilder: (context, index) {
          final question = widget.category.questions[index];
          final currentScore = _scores[question] ?? 0;
          final hasPhoto = _photos.containsKey(question);

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                     "${index+1}. $question",
                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                   ),
                   const SizedBox(height: 12),
                   
                   // SKALA 1-4
                   Row(
                     children: [
                       const Text("Nilai:", style: TextStyle(color: Colors.grey)),
                       const SizedBox(width: 8),
                       Expanded(
                         child: Slider(
                           value: currentScore.toDouble(),
                           min: 0,
                           max: 4,
                           divisions: 4,
                           label: _getLabel(currentScore),
                           activeColor: _getColor(currentScore),
                           onChanged: (val) {
                             setState(() {
                               _scores[question] = val.toInt();
                             });
                           },
                         ),
                       ),
                       Text(
                         currentScore == 0 ? "-" : "$currentScore",
                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                       )
                     ],
                   ),
                   
                   const Divider(),
                   
                   // BUKTI FOTO
                   Row(
                     children: [
                       if (hasPhoto) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: kIsWeb 
                               ? Image.network(_photos[question]!, width: 60, height: 60, fit: BoxFit.cover)
                               : Image.file(File(_photos[question]!), width: 60, height: 60, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Bukti Foto Tersimpan", style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                                Text("Timestamp: ${DateTime.now().toString().split('.')[0]}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() => _photos.remove(question));
                            },
                          )
                       ] else ...[
                          TextButton.icon(
                            onPressed: () => _takePhoto(question), 
                            icon: const Icon(Icons.camera_alt), 
                            label: const Text("Ambil Bukti Foto"),
                          ),
                          const Spacer(),
                          const Text("(Wajib)", style: TextStyle(color: Colors.red, fontSize: 10))
                       ]
                     ],
                   )
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Return data to parent
          Navigator.pop(context, {'scores': _scores, 'photos': _photos});
        },
        label: const Text("Simpan Kategori"),
        icon: const Icon(Icons.check),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  // Helpers
  String _getLabel(int score) {
    if (score == 1) return "Buruk";
    if (score == 2) return "Cukup";
    if (score == 3) return "Baik";
    if (score == 4) return "Sempurna";
    return "Belum Dinilai";
  }

  Color _getColor(int score) {
    if (score == 0) return Colors.grey;
    if (score <= 2) return Colors.red;
    if (score == 3) return Colors.amber;
    return Colors.green;
  }
}
