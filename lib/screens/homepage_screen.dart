// File: lib/screens/homepage_screen.dart (Revisi)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:portal_berita_app/services/auth_service.dart';
import 'package:portal_berita_app/screens/profile_screen.dart';
import 'package:portal_berita_app/screens/main_data_list_screen.dart';

// Placeholder untuk gambar berita (Ganti dengan URL/Asset actual)
final List<String> dummyNewsImages = [
  'https://picsum.photos/id/237/800/400',
  'https://picsum.photos/id/238/800/400',
  'https://picsum.photos/id/239/800/400',
];

class HomepageScreen extends StatefulWidget {
  @override
  _HomepageScreenState createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _getUserDisplayName(User? user) {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    return user?.email?.split('@').first ?? 'Pengguna';
  }

  Future<void> _handleLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await Provider.of<AuthService>(context, listen: false).signOut();
    }
  }

  Widget _buildNewsCard(String imageUrl, int index) {
    // Efek transparan untuk gambar yang tidak fokus
    double scale = (index == _currentPage) ? 1.0 : 0.85;
    double opacity = (index == _currentPage) ? 1.0 : 0.4;

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                height: 200,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    color: Colors.grey.shade300,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context).currentUser;
    final String welcomeName = _getUserDisplayName(user);
    final String userEmail = user?.email ?? 'Tidak ada email';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bahlil Goblin'), // Nama portal baru
        elevation: 0,
        actions: <Widget>[
          // Ikon Profil dengan Shadow
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.person,
                    color: Color(0xFF1E3A8A), size: 24),
              ),
            ),
          ),
        ],
      ),
      // --- Peningkatan UI: Drawer ---
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            // Header Drawer yang ditingkatkan
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1), blurRadius: 8)
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar Profil
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const Icon(Icons.person,
                          size: 30, color: Color(0xFF1E3A8A)),
                    ),
                    const SizedBox(height: 8),
                    // Nama (Font lebih besar, ditebalkan)
                    Text(welcomeName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18)),
                    // Email (Kurang tengah, lebih rapi)
                    Text(userEmail,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),
            ),
            // Daftar Menu dengan Shadow/Box
            _buildDrawerTile(context, Icons.article_outlined, 'Berita Utama', () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => MainDataListScreen()),
              );
            }),
            _buildDrawerTile(context, Icons.settings, 'Profil', () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            }),
            _buildDrawerTile(context, Icons.analytics, 'Statistik Akun', () {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Statistik Akun - Fiktif')));
            }),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _handleLogout(context);
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // --- Image Carousel (Menggantikan Halo Zidan dan Globe) ---
            const Padding(
              padding: EdgeInsets.only(top: 20.0, left: 20, right: 20, bottom: 10),
              child: Text(
                'Berita Terkini',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            SizedBox(
              height: 250,
              child: PageView.builder(
                controller: _pageController,
                itemCount: dummyNewsImages.length,
                itemBuilder: (context, index) {
                  return _buildNewsCard(dummyNewsImages[index], index);
                },
              ),
            ),
            
            // --- Welcome Message di bawah Carousel ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
              child: Text(
                'Selamat Datang, $welcomeName!', // Pesan yang lebih profesional
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Dapatkan informasi terbaru yang kredibel dan mendalam.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 30),

            // --- Menu Utama (Tombol dengan Shadow) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  _buildMenuButton(
                    context,
                    label: 'Berita Utama', // Nama baru
                    icon: Icons.article,
                    color: const Color(0xFF1E40AF),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (context) => MainDataListScreen()),
                      );
                    },
                  ),
                  _buildMenuButton(
                    context,
                    label: 'Profil', // Nama baru
                    icon: Icons.person_pin,
                    color: const Color(0xFF4F46E5),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => ProfileScreen()),
                      );
                    },
                  ),
                  // Tombol Fiktif 1
                  _buildMenuButton(
                    context,
                    label: 'Pengaturan Notifikasi',
                    icon: Icons.notifications_active,
                    color: const Color(0xFF06B6D4),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Fitur Notifikasi (Fiktif)')));
                    },
                  ),
                  // Tombol Fiktif 2
                  _buildMenuButton(
                    context,
                    label: 'Riwayat Bacaan',
                    icon: Icons.history,
                    color: const Color(0xFFD97706),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Fitur Riwayat Bacaan (Fiktif)')));
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk Tombol Menu di Home Screen
  Widget _buildMenuButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          icon: Icon(icon, color: Colors.white),
          label: Text(label,
              style: const TextStyle(fontSize: 18, color: Colors.white)),
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            minimumSize: const Size(double.infinity, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  // Widget Helper untuk ListTile di Drawer
  Widget _buildDrawerTile(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).primaryColor),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          trailing: const Icon(Icons.arrow_right, color: Colors.grey),
          onTap: onTap,
        ),
      ),
    );
  }
}