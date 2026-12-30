import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProviderKantin extends ChangeNotifier {
  final db = Supabase.instance.client;

  String namaUser = '';
  String roleUser = 'pelanggan';
  List<dynamic> menu = [];
  List<dynamic> keranjang = [];
  List<dynamic> pesanan = [];

  int get totalKeranjang =>
      keranjang.fold(0, (sum, item) => sum + ((item['harga'] ?? 0) as int));

  Future<String?> login(
    String email,
    String password,
    String roleDipilih,
  ) async {
    try {
      final res = await db.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final uid = res.user!.id;
      final prof = await db
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
      namaUser = (prof?['nama'] as String?) ?? email.split('@').first;
      roleUser = (prof?['role'] as String?) ?? roleDipilih;
      await ambilMenu();
      await ambilPesanan();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> daftarPelanggan(
    String nama,
    String email,
    String password,
  ) async {
    try {
      final res = await db.auth.signUp(email: email, password: password);
      final uid = res.user!.id;
      await db.from('profiles').upsert({
        'id': uid,
        'nama': nama,
        'role': 'pelanggan',
      });
      namaUser = nama;
      roleUser = 'pelanggan';
      await ambilMenu();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    await db.auth.signOut();
    namaUser = '';
    roleUser = 'pelanggan';
    keranjang.clear();
    notifyListeners();
  }

  Future<void> ambilMenu() async {
    final data = await db.from('menu').select().order('id');
    menu = List<dynamic>.from(data);
    notifyListeners();
  }

  void tambahKeranjang(dynamic item) {
    keranjang.add({
      'id': item['id'],
      'nama': item['nama'],
      'harga': (item['harga'] ?? 0) as int,
    });
    notifyListeners();
  }

  void hapusKeranjang(int index) {
    keranjang.removeAt(index);
    notifyListeners();
  }

  Future<String?> kirimPesanan() async {
    if (keranjang.isEmpty) return 'Keranjang masih kosong';
    await db.from('pesanan').insert({
      'pelanggan_nama': namaUser.isEmpty ? 'Pelanggan' : namaUser,
      'total': totalKeranjang,
      'status': 'Menunggu',
    });
    keranjang.clear();
    await ambilPesanan();
    notifyListeners();
    return null;
  }

  Future<void> ambilPesanan() async {
    final data = await db
        .from('pesanan')
        .select()
        .order('id', ascending: false);
    pesanan = List<dynamic>.from(data);
    notifyListeners();
  }

  Future<void> ubahStatus(int id, String status) async {
    await db.from('pesanan').update({'status': status}).eq('id', id);
    await ambilPesanan();
  }

  Future<void> tambahMenu(String nama, int harga) async {
    await db.from('menu').insert({'nama': nama, 'harga': harga});
    await ambilMenu();
  }
}
