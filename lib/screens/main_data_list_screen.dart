// File: lib/screens/main_data_list_screen.dart (Revisi)

import 'package:flutter/material.dart';

class MainDataListScreen extends StatelessWidget {
  final List<Map<String, String>> newsItems = [
    {
      'title': 'Implementasi AI di Indonesia',
      'image': 'https://picsum.photos/id/10/400/300',
      'category': 'Teknologi'
    },
    {
      'title': 'Perkembangan Harga Komoditas Global',
      'image': 'https://picsum.photos/id/11/400/300',
      'category': 'Ekonomi'
    },
    {
      'title': 'Analisis Kebijakan Fiskal Terbaru',
      'image': 'https://picsum.photos/id/12/400/300',
      'category': 'Politik'
    },
    {
      'title': 'Tren Aplikasi Mobile di 2024',
      'image': 'https://picsum.photos/id/13/400/300',
      'category': 'Teknologi'
    },
    {
      'title': 'Tips dan Trik Keamanan Cyber',
      'image': 'https://picsum.photos/id/14/400/300',
      'category': 'Keamanan'
    },
    {
      'title': 'Perkembangan Pasar Saham Lokal',
      'image': 'https://picsum.photos/id/15/400/300',
      'category': 'Ekonomi'
    },
    {
      'title': 'Dampak Perubahan Iklim Global',
      'image': 'https://picsum.photos/id/16/400/300',
      'category': 'Lingkungan'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita Utama'), // Nama header baru
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 1,
      ),
      // --- Peningkatan UI: GridView (Menggantikan List) ---
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, 
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.75, 
        ),
        itemCount: newsItems.length,
        itemBuilder: (context, index) {
          final item = newsItems[index];
          return Card(
            clipBehavior: Clip.antiAlias, 
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Membuka detail: ${item['title']}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Area Gambar Berita
                  Expanded(
                    flex: 5,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          item['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.broken_image, size: 40),
                              ),
                        ),
                        // Overlay Kategori
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item['category']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Area Konten Teks
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title']!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Baca selengkapnya...',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}