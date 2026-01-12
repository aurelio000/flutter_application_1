// lib/widgets/catatan_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CatatanCard extends StatelessWidget {
  final Map<String, dynamic> catatan;
  final VoidCallback onTap;
  final VoidCallback? onArchive;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;

  const CatatanCard({
    super.key,
    required this.catatan,
    required this.onTap,
    this.onArchive,
    this.onDelete,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final warna = Color(int.parse(catatan['warna'] ?? '0xFF4CAF50'));
    final judul = catatan['judul'] ?? '';
    final isi = catatan['isi'] ?? '';
    final kategori = catatan['kategori'] ?? 'Tanpa kategori';
    final tanggal = DateFormat('dd MMM yyyy HH:mm')
        .format(DateTime.parse(catatan['tanggal_diubah'] ?? DateTime.now().toIso8601String()));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: warna, width: 6),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  isi.length > 150 ? '${isi.substring(0, 150)}...' : isi,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
                
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: warna.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        kategori.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          color: warna,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    Text(
                      tanggal,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    
                    // Tombol Share
                    if (onShare != null)
                      IconButton(
                        icon: const Icon(Icons.share, size: 18),
                        onPressed: onShare,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Bagikan via WhatsApp',
                      ),
                    
                    if (onArchive != null)
                      IconButton(
                        icon: const Icon(Icons.archive, size: 18),
                        onPressed: onArchive,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Arsipkan',
                      ),
                    
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.delete, size: 18),
                        onPressed: onDelete,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Hapus',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}