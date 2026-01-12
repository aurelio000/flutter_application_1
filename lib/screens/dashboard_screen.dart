import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/storage.dart';
import '../widgets/catatan_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  
  List<Map<String, dynamic>> _daftarCatatan = [];
  List<Map<String, dynamic>> _filteredCatatan = [];
  List<Map<String, dynamic>> _daftarArsip = [];

  final Storage _storage = Storage();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterCatatan);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final catatan = await _storage.getCatatanList();
    final arsip = await _storage.getArsipList();
    setState(() {
      _daftarCatatan = catatan;
      _daftarArsip = arsip;
      _filteredCatatan = List.from(_daftarCatatan);
    });
  }

  void _filterCatatan() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      if (query.isEmpty) {
        _filteredCatatan = List.from(_daftarCatatan);
      } else {
        _filteredCatatan = _daftarCatatan.where((catatan) {
          return catatan['judul'].toLowerCase().contains(query) ||
              catatan['isi'].toLowerCase().contains(query) ||
              (catatan['kategori']?.toLowerCase() ?? '').contains(query);
        }).toList();
      }
    });
  }

  Future<void> _tambahAtauEditCatatan({Map<String, dynamic>? catatanEdit}) async {
    final judulCtrl = TextEditingController(text: catatanEdit?['judul'] ?? '');
    final isiCtrl = TextEditingController(text: catatanEdit?['isi'] ?? '');
    final kategoriCtrl = TextEditingController(text: catatanEdit?['kategori'] ?? '');

    final isEdit = catatanEdit != null;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Catatan' : 'Tambah Catatan Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: judulCtrl,
                decoration: const InputDecoration(labelText: 'Judul *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: isiCtrl,
                decoration: const InputDecoration(labelText: 'Isi Catatan *'),
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kategoriCtrl,
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (judulCtrl.text.isEmpty || isiCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Judul dan isi wajib diisi!')),
                );
                return;
              }

              final newCatatan = {
                'id': catatanEdit?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
                'judul': judulCtrl.text.trim(),
                'isi': isiCtrl.text.trim(),
                'kategori': kategoriCtrl.text.trim(),
                'warna': catatanEdit?['warna'] ?? _getRandomColor(),
                'tanggal_dibuat': catatanEdit?['tanggal_dibuat'] ?? DateTime.now().toIso8601String(),
                'tanggal_diubah': DateTime.now().toIso8601String(),
                'status': 'aktif',
              };

              if (isEdit) {
                final index = _daftarCatatan.indexWhere(
                  (c) => c['id'] == catatanEdit?['id'],
                );
                if (index != -1) _daftarCatatan[index] = newCatatan;
              } else {
                _daftarCatatan.add(newCatatan);
              }

              _storage.saveCatatanList(_daftarCatatan).then((_) => _loadData());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEdit ? 'Catatan diperbarui' : 'Catatan ditambahkan',
                  ),
                ),
              );
            },
            child: Text(isEdit ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  String _getRandomColor() {
    final colors = [
      '0xFF4CAF50', // Green
      '0xFF2196F3', // Blue
      '0xFF9C27B0', // Purple
      '0xFFFF9800', // Orange
      '0xFFF44336', // Red
      '0xFF00BCD4', // Cyan
    ];
    return colors[DateTime.now().millisecond % colors.length];
  }

  Future<void> _arsipkanCatatan(Map<String, dynamic> catatan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan Catatan?'),
        content: Text(
          'Arsipkan catatan "${catatan['judul']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _daftarCatatan.removeWhere((c) => c['id'] == catatan['id']);
      final catatanArsip = Map<String, dynamic>.from(catatan);
      catatanArsip['status'] = 'arsip';
      _daftarArsip.add(catatanArsip);
      
      await _storage.saveCatatanList(_daftarCatatan);
      await _storage.saveArsipList(_daftarArsip);
      _loadData();
    }
  }

  Future<void> _hapusCatatan(Map<String, dynamic> catatan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text(
          'Hapus catatan "${catatan['judul']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (catatan['status'] == 'arsip') {
        _daftarArsip.removeWhere((c) => c['id'] == catatan['id']);
        await _storage.saveArsipList(_daftarArsip);
      } else {
        _daftarCatatan.removeWhere((c) => c['id'] == catatan['id']);
        await _storage.saveCatatanList(_daftarCatatan);
      }
      _loadData();
    }
  }

  Future<void> _pulihkanCatatan(Map<String, dynamic> catatan) async {
    _daftarArsip.removeWhere((c) => c['id'] == catatan['id']);
    final catatanPulih = Map<String, dynamic>.from(catatan);
    catatanPulih['status'] = 'aktif';
    catatanPulih['tanggal_diubah'] = DateTime.now().toIso8601String();
    _daftarCatatan.add(catatanPulih);
    
    await _storage.saveArsipList(_daftarArsip);
    await _storage.saveCatatanList(_daftarCatatan);
    _loadData();
  }

  // Fungsi untuk membagikan catatan ke WhatsApp
  Future<void> _shareToWhatsApp(Map<String, dynamic> catatan) async {
    final judul = catatan['judul'] ?? 'Catatan';
    final isi = catatan['isi'] ?? '';
    final kategori = catatan['kategori'] ?? 'Tanpa kategori';
    final tanggal = DateFormat('dd/MM/yyyy HH:mm')
        .format(DateTime.parse(catatan['tanggal_diubah']));

    final message = '''
📝 *${judul.toUpperCase()}*

${isi}

📂 Kategori: ${kategori}
📅 Dibuat: ${tanggal}

_Dikirim dari Aplikasi Catatan Iwan_
''';

    final encodedMessage = Uri.encodeComponent(message);
    final url = 'https://wa.me/?text=$encodedMessage';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka WhatsApp'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _shareToSpecificWhatsApp(
      Map<String, dynamic> catatan, String phoneNumber) async {
    final judul = catatan['judul'] ?? 'Catatan';
    final isi = catatan['isi'] ?? '';
    final kategori = catatan['kategori'] ?? 'Tanpa kategori';
    final tanggal = DateFormat('dd/MM/yyyy HH:mm')
        .format(DateTime.parse(catatan['tanggal_diubah']));

    final message = '''
📝 *${judul.toUpperCase()}*

${isi}

📂 Kategori: ${kategori}
📅 Dibuat: ${tanggal}

_Dikirim dari Aplikasi Catatan Iwan_
''';

    final encodedMessage = Uri.encodeComponent(message);
    
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    String formattedNumber;
    if (cleanNumber.startsWith('0')) {
      formattedNumber = '62${cleanNumber.substring(1)}';
    } else if (cleanNumber.startsWith('62')) {
      formattedNumber = cleanNumber;
    } else {
      formattedNumber = '62$cleanNumber';
    }

    final url = 'https://wa.me/$formattedNumber?text=$encodedMessage';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka WhatsApp'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Dialog untuk memilih opsi share (DIPERBAIKI)
  Future<void> _showShareOptions(Map<String, dynamic> catatan) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Bagikan Catatan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.message, color: Colors.green), // Ikon yang tersedia
              title: const Text('Bagikan ke WhatsApp'),
              subtitle: const Text('Kirim ke kontak WhatsApp'),
              onTap: () {
                Navigator.pop(context);
                _shareToWhatsApp(catatan);
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.blue), // Ikon yang tersedia
              title: const Text('Bagikan ke Nomor Tertentu'),
              subtitle: const Text('Pilih nomor telepon'),
              onTap: () {
                Navigator.pop(context);
                _showPhoneNumberDialog(catatan);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.grey),
              title: const Text('Salin Teks'),
              subtitle: const Text('Salin teks catatan ke clipboard'),
              onTap: () {
                Navigator.pop(context);
                _copyToClipboard(catatan);
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPhoneNumberDialog(Map<String, dynamic> catatan) async {
    final phoneController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bagikan ke WhatsApp'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan nomor WhatsApp tujuan:'),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                hintText: 'Contoh: 081234567890',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),
            Text(
              'Format: 08xx atau 628xx',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (phoneController.text.isNotEmpty) {
                Navigator.pop(context);
                _shareToSpecificWhatsApp(catatan, phoneController.text);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan nomor telepon'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyToClipboard(Map<String, dynamic> catatan) async {
    final judul = catatan['judul'] ?? 'Catatan';
    final isi = catatan['isi'] ?? '';
    final kategori = catatan['kategori'] ?? 'Tanpa kategori';
    
    final text = '''
${judul.toUpperCase()}

${isi}

Kategori: ${kategori}
''';

    await Clipboard.setData(ClipboardData(text: text));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Teks catatan berhasil disalin'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildCatatanTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari judul, isi, atau kategori...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filterCatatan();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FloatingActionButton(
                onPressed: () => _tambahAtauEditCatatan(),
                child: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: _filteredCatatan.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_add, size: 60, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        'Tidak ada catatan\nMulai dengan menambah catatan baru',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredCatatan.length,
                  itemBuilder: (context, index) {
                    final catatan = _filteredCatatan[index];
                    return CatatanCard(
                      catatan: catatan,
                      onTap: () => _tambahAtauEditCatatan(catatanEdit: catatan),
                      onArchive: () => _arsipkanCatatan(catatan),
                      onDelete: () => _hapusCatatan(catatan),
                      onShare: () => _showShareOptions(catatan),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildArsipTab() {
    return _daftarArsip.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.archive, size: 60, color: Colors.grey),
                SizedBox(height: 10),
                Text('Belum ada catatan di arsip'),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _daftarArsip.length,
            itemBuilder: (context, index) {
              final catatan = _daftarArsip[index];
              final isi = catatan['isi'] as String? ?? '';
              final judul = catatan['judul'] as String? ?? 'Catatan';
              final kategori = catatan['kategori'] as String? ?? 'Tanpa kategori';
              final tanggalDiubah = catatan['tanggal_diubah'] as String? ?? DateTime.now().toIso8601String();
              
              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    judul,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isi.length > 100 
                            ? '${isi.substring(0, 100)}...'
                            : isi,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kategori: $kategori',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Diarsipkan: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(tanggalDiubah))}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: () => _showShareOptions(catatan),
                        tooltip: 'Bagikan',
                      ),
                      IconButton(
                        icon: const Icon(Icons.unarchive),
                        onPressed: () => _pulihkanCatatan(catatan),
                        tooltip: 'Pulihkan',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _hapusCatatan(catatan),
                        tooltip: 'Hapus',
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Iwan'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Bagikan Catatan'),
                  content: const Text(
                    'Gunakan fitur share untuk membagikan catatan ke WhatsApp:\n\n'
                    '1. Tekan ikon share pada kartu catatan\n'
                    '2. Pilih opsi "Bagikan ke WhatsApp"\n'
                    '3. Atau pilih "Bagikan ke Nomor Tertentu" untuk mengirim ke nomor spesifik\n\n'
                    'Catatan akan dikirim dalam format teks yang rapi.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Mengerti'),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Info Bagikan Catatan',
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildCatatanTab() : _buildArsipTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.note_outlined),
            selectedIcon: Icon(Icons.note),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.archive_outlined),
            selectedIcon: Icon(Icons.archive),
            label: 'Arsip',
          ),
        ],
      ),
    );
  }
}