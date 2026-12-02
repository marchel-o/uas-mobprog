import 'package:flutter/material.dart';

/// Widget 7 — CreatePlaylistDialog
/// Dialog untuk membuat playlist baru (nama + deskripsi opsional).
///
/// [onCreate] sekarang async: dialog menunggu hasilnya sebelum menutup diri,
/// supaya kalau insert ke Supabase gagal (koneksi putus, dsb.) pengguna lihat
/// pesan error dan form tidak hilang begitu saja.
///
/// Catatan: input teks & tombol di sini sengaja dibuat sendiri (plain
/// TextField/ElevatedButton) supaya widget ini tidak bergantung pada
/// CustomTextField / PrimaryButton milik Anggota 5. Begitu widget mereka
/// sudah jadi, tinggal ganti TextField -> CustomTextField dan
/// ElevatedButton -> PrimaryButton tanpa mengubah logikanya.
class CreatePlaylistDialog extends StatefulWidget {
  /// Dipanggil saat tombol "Buat" ditekan dengan nama & deskripsi yang
  /// diisi. Kembalikan/lempar error (throw) kalau gagal — dialog akan
  /// menampilkan [errorText] dan tidak menutup diri.
  final Future<void> Function(String name, String description) onCreate;

  const CreatePlaylistDialog({
    super.key,
    required this.onCreate,
  });

  /// Helper supaya pemanggilan dialog ini singkat:
  /// `CreatePlaylistDialog.show(context, onCreate: (name, desc) async { ... });`
  static Future<void> show(
    BuildContext context, {
    required Future<void> Function(String name, String description) onCreate,
  }) {
    return showDialog(
      context: context,
      builder: (_) => CreatePlaylistDialog(onCreate: onCreate),
    );
  }

  @override
  State<CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<CreatePlaylistDialog> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF282828),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _handleCreate() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Nama playlist tidak boleh kosong');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      await widget.onCreate(name, _descController.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = 'Gagal membuat playlist. Periksa koneksi internetmu.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Buat Playlist Baru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              enabled: !_isSubmitting,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Nama playlist'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              enabled: !_isSubmitting,
              style: const TextStyle(color: Colors.white),
              decoration: _decoration('Deskripsi (opsional)'),
              maxLines: 2,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DB954),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _handleCreate,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text('Buat'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
