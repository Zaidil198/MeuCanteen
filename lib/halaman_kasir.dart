import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_login.dart';
import 'provider/provider_kantin.dart';

class HalamanKasir extends StatefulWidget {
  const HalamanKasir({super.key});

  @override
  State<HalamanKasir> createState() => _HalamanKasirState();
}

class _HalamanKasirState extends State<HalamanKasir> {
  final namaMenu = TextEditingController();
  final hargaMenu = TextEditingController();

  @override
  void dispose() {
    namaMenu.dispose();
    hargaMenu.dispose();
    super.dispose();
  }

  void _dialogTambahMenu() {
    namaMenu.clear();
    hargaMenu.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Menu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaMenu,
              decoration: const InputDecoration(labelText: 'Nama Menu'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: hargaMenu,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nama = namaMenu.text.trim();
              final harga = int.tryParse(hargaMenu.text.trim()) ?? 0;
              if (nama.isNotEmpty && harga > 0) {
                await context.read<ProviderKantin>().tambahMenu(nama, harga);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProviderKantin>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            onPressed: p.ambilPesanan,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(onPressed: _dialogTambahMenu, icon: const Icon(Icons.add)),
          IconButton(
            onPressed: () async {
              await p.logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HalamanLogin()),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: p.pesanan.isEmpty
          ? const Center(child: Text('Belum ada pesanan masuk.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: p.pesanan.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final o = p.pesanan[i];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: ListTile(
                    title: Text('${o['pelanggan_nama']} - Rp ${o['total']}'),
                    subtitle: Text('Status: ${o['status']}'),
                    trailing: DropdownButton<String>(
                      value: o['status'],
                      items: const [
                        DropdownMenuItem(
                          value: 'Menunggu',
                          child: Text('Menunggu'),
                        ),
                        DropdownMenuItem(
                          value: 'Diproses',
                          child: Text('Diproses'),
                        ),
                        DropdownMenuItem(
                          value: 'Selesai',
                          child: Text('Selesai'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) p.ubahStatus(o['id'], v);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
