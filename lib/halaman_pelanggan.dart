import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_login.dart';
import 'provider/provider_kantin.dart';

class HalamanPelanggan extends StatelessWidget {
  const HalamanPelanggan({super.key});

  void _bukaKeranjang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        final p = context.watch<ProviderKantin>();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Keranjang',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D47A1),
                ),
              ),
              const SizedBox(height: 12),
              if (p.keranjang.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Keranjang masih kosong.')),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: p.keranjang.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final item = p.keranjang[i];
                      return ListTile(
                        title: Text(item['nama']),
                        subtitle: Text('Rp ${item['harga']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => p.hapusKeranjang(i),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Rp ${p.totalKeranjang}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D47A1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: p.keranjang.isEmpty
                    ? null
                    : () async {
                        final err = await p.kirimPesanan();
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Pesanan berhasil dikirim.'),
                          ),
                        );
                      },
                child: const Text('Pesan Sekarang'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProviderKantin>();
    final judul = p.namaUser.isEmpty ? 'Menu Kantin' : 'Menu - ${p.namaUser}';

    return Scaffold(
      appBar: AppBar(
        title: Text(judul),
        actions: [
          IconButton(
            onPressed: () => _bukaKeranjang(context),
            icon: Badge(
              label: Text('${p.keranjang.length}'),
              isLabelVisible: p.keranjang.isNotEmpty,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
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
      body: RefreshIndicator(
        onRefresh: p.ambilMenu,
        child: p.menu.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text(
                      'Belum ada menu tersedia.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: p.menu.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final m = p.menu[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: Text(
                        m['nama'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        'Rp ${m['harga']}',
                        style: const TextStyle(
                          color: Color(0xFF0D47A1),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          p.tambahKeranjang(m);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${m['nama']} masuk keranjang'),
                              duration: const Duration(milliseconds: 700),
                            ),
                          );
                        },
                        child: const Text('Keranjang'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
