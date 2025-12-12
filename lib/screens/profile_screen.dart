// File: lib/screens/profile_screen.dart (Final Version)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:portal_berita_app/services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = Provider.of<AuthService>(context, listen: false).currentUser;
    _nameController.text = _currentUser?.displayName ??
        _currentUser?.email?.split('@').first ??
        '';
  }

  // --- CRUD: UPDATE Display Name ---
  Future<void> _updateProfileName() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnackbar('Nama tidak boleh kosong', isError: true);
      return;
    }

    try {
      await _currentUser?.updateDisplayName(_nameController.text.trim());
      await _currentUser?.reload();
      _currentUser = FirebaseAuth.instance.currentUser;
      setState(() {
        _nameController.text = _currentUser?.displayName ?? '';
      });
      _showSnackbar('Nama Profil berhasil diperbarui!');
    } catch (e) {
      _showSnackbar('Gagal memperbarui nama: ${e.toString()}', isError: true);
    }
  }

  // --- CRUD: UPDATE Password ---
  Future<void> _changePassword() async {
    final newPassword = _passwordController.text.trim();
    if (newPassword.length < 6) {
      _showSnackbar('Password baru minimal 6 karakter', isError: true);
      return;
    }

    try {
      await _currentUser?.updatePassword(newPassword);
      _passwordController.clear();
      _showSnackbar('Password berhasil diubah!');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showSnackbar(
            'Operasi sensitif! Silakan logout dan login kembali, lalu coba ubah password.',
            isError: true);
      } else {
        _showSnackbar('Gagal mengubah password: ${e.message}', isError: true);
      }
    } catch (e) {
      _showSnackbar('Gagal mengubah password: ${e.toString()}', isError: true);
    }
  }

  // --- CRUD: DELETE Akun ---
  Future<void> _deleteAccount() async {
    final confirmed = await _showConfirmDialog(
        'Hapus Akun', 'Apakah Anda yakin ingin menghapus akun Anda? Tindakan ini tidak dapat dibatalkan!');
    if (confirmed != true) return;

    try {
      await _currentUser?.delete();
      _showSnackbar('Akun berhasil dihapus. Sampai jumpa!', isError: true);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showSnackbar(
            'Operasi sensitif! Silakan logout dan login kembali, lalu coba hapus akun.',
            isError: true);
      } else {
        _showSnackbar('Gagal menghapus akun: ${e.message}', isError: true);
      }
    } catch (e) {
      _showSnackbar('Gagal menghapus akun: ${e.toString()}', isError: true);
    }
  }

  // Helper untuk menampilkan SnackBar
  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  // Helper untuk menampilkan Dialog Konfirmasi
  Future<bool?> _showConfirmDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Lanjutkan', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Widget Helper untuk menu fiktif
  Widget _buildFictionalSetting(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade600),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        _showSnackbar('$title (Fiktif)', isError: false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // --- READ: Informasi Dasar ---
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0xFFE0E7FF),
                      child: Icon(Icons.person, size: 40, color: Color(0xFF1E3A8A)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _currentUser?.email ?? 'Tidak Ada Email',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            const Divider(height: 40, thickness: 1, color: Colors.grey),

            // --- CRUD: UPDATE Nama Profil ---
            const Text('Pengaturan Dasar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                // Tampilan profil
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text('Simpan Nama', style: TextStyle(color: Colors.white)),
                onPressed: _updateProfileName,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),

            const Divider(height: 40, thickness: 1, color: Colors.grey),

            // --- CRUD: UPDATE Password ---
            const Text('Keamanan Akun',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password Baru (min 6 karakter)',
                // Tampilan  profil
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock, color: Colors.black54),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.lock_reset, color: Colors.white),
                label: const Text('Ganti Password', style: TextStyle(color: Colors.white)),
                onPressed: _changePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),

            const Divider(height: 40, thickness: 1, color: Colors.grey),

            // --- Menu Fiktif Tambahan ---
            const Text('Pengaturan Lainnya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
            const SizedBox(height: 10),
            _buildFictionalSetting(Icons.language, 'Pilih Bahasa'),
            _buildFictionalSetting(Icons.palette, 'Ubah Tema Aplikasi'),
            _buildFictionalSetting(Icons.help_outline, 'Pusat Bantuan'),
            const Divider(height: 40, thickness: 1, color: Colors.grey),

            // --- CRUD: DELETE Akun ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.delete_forever, color: Colors.white),
                label: const Text('Hapus Akun Permanen', style: TextStyle(color: Colors.white)),
                onPressed: _deleteAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}