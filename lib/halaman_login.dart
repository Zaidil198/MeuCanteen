import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_kasir.dart';
import 'halaman_pelanggan.dart';
import 'provider/provider_kantin.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final nama = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  String roleDipilih = 'pelanggan';
  bool modeDaftar = false;
  bool loading = false;

  @override
  void dispose() {
    nama.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(modeDaftar ? 'Daftar Pelanggan' : 'Login Kantin'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'MeuCanteen',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D47A1),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                modeDaftar
                    ? 'Buat akun pelanggan baru.'
                    : 'Pilih peran lalu masuk ke aplikasi.',
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              if (!modeDaftar) ...[
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'pelanggan',
                      label: Text('Pelanggan'),
                      icon: Icon(Icons.person),
                    ),
                    ButtonSegment(
                      value: 'kasir',
                      label: Text('Kasir'),
                      icon: Icon(Icons.store),
                    ),
                  ],
                  selected: {roleDipilih},
                  onSelectionChanged: (v) {
                    setState(() => roleDipilih = v.first);
                  },
                ),
                const SizedBox(height: 16),
              ],
              if (modeDaftar) ...[
                TextField(
                  controller: nama,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading
                    ? null
                    : () async {
                        setState(() => loading = true);
                        final p = context.read<ProviderKantin>();
                        final err = modeDaftar
                            ? await p.daftarPelanggan(
                                nama.text.trim(),
                                email.text.trim(),
                                password.text,
                              )
                            : await p.login(
                                email.text.trim(),
                                password.text,
                                roleDipilih,
                              );
                        if (!context.mounted) return;
                        setState(() => loading = false);
                        if (err != null) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        final tujuan = p.roleUser == 'kasir'
                            ? const HalamanKasir()
                            : const HalamanPelanggan();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => tujuan),
                        );
                      },
                child: Text(
                  loading ? 'Memproses...' : (modeDaftar ? 'Daftar' : 'Masuk'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => modeDaftar = !modeDaftar),
                child: Text(
                  modeDaftar
                      ? 'Sudah punya akun? Login'
                      : 'Belum punya akun? Daftar',
                  style: const TextStyle(color: Color(0xFF0D47A1)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
