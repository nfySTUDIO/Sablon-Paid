import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SablonApp());
}

enum TemaBackground {
  pinkSoft,
  indigoTerang,
  unguGelap,
  gelapArang,
  hijauMint,
}

class TemaConfig {
  final String judul;
  final String deskripsi;
  final Brightness brightness;
  final Color seedColor;
  final Color appBarColor;
  final Color appBarTextColor;
  final Color scaffoldBgColor;
  final Color summaryBgColor;
  final Color cardBgColor;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  final Color dividerColor;

  const TemaConfig({
    required this.judul,
    required this.deskripsi,
    required this.brightness,
    required this.seedColor,
    required this.appBarColor,
    required this.appBarTextColor,
    required this.scaffoldBgColor,
    required this.summaryBgColor,
    required this.cardBgColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.dividerColor,
  });

  static TemaConfig dariPilihan(TemaBackground pilihan) {
    switch (pilihan) {
      case TemaBackground.pinkSoft:
        return const TemaConfig(
          judul: 'Pink Soft (POS Style)',
          deskripsi: 'Tampilan bersih putih dengan aksen pink lembut ala kasir/POS',
          brightness: Brightness.light,
          seedColor: Color(0xFFE5849E),
          appBarColor: Color(0xFFE5849E),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Colors.white,
          summaryBgColor: Color(0xFFFFF4F7),
          cardBgColor: Colors.white,
          textPrimaryColor: Color(0xFF2B2B2B),
          textSecondaryColor: Color(0xFF7A7A7A),
          dividerColor: Color(0xFFF2C6D2),
        );
      case TemaBackground.unguGelap:
        return const TemaConfig(
          judul: 'Ungu Gelap',
          deskripsi: 'Latar belakang gelap dengan aksen ungu modern',
          brightness: Brightness.dark,
          seedColor: Colors.deepPurple,
          appBarColor: Color(0xFF24143B),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFF120B1E),
          summaryBgColor: Color(0xFF1E1330),
          cardBgColor: Color(0xFF231638),
          textPrimaryColor: Color(0xFFF3ECFF),
          textSecondaryColor: Color(0xFFB9A8D9),
          dividerColor: Color(0xFF3A2759),
        );
      case TemaBackground.gelapArang:
        return const TemaConfig(
          judul: 'Gelap Arang',
          deskripsi: 'Latar belakang gelap netral untuk penggunaan malam hari',
          brightness: Brightness.dark,
          seedColor: Colors.indigo,
          appBarColor: Color(0xFF1B1E26),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFF101216),
          summaryBgColor: Color(0xFF181B22),
          cardBgColor: Color(0xFF1E222B),
          textPrimaryColor: Color(0xFFF1F3F5),
          textSecondaryColor: Color(0xFFADB5BD),
          dividerColor: Color(0xFF2C313C),
        );
      case TemaBackground.hijauMint:
        return const TemaConfig(
          judul: 'Hijau Mint',
          deskripsi: 'Latar belakang cerah bernuansa hijau segar',
          brightness: Brightness.light,
          seedColor: Colors.teal,
          appBarColor: Color(0xFF00695C),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFF1F8F6),
          summaryBgColor: Color(0xFFE0F2F1),
          cardBgColor: Colors.white,
          textPrimaryColor: Color(0xFF102A27),
          textSecondaryColor: Color(0xFF4A6B66),
          dividerColor: Color(0xFFB2DFDB),
        );
      case TemaBackground.indigoTerang:
        return TemaConfig(
          judul: 'Indigo Terang',
          deskripsi: 'Tema bawaan cerah dengan aksen indigo',
          brightness: Brightness.light,
          seedColor: Colors.indigo,
          appBarColor: Colors.indigo,
          appBarTextColor: Colors.white,
          scaffoldBgColor: const Color(0xFFF6F7FB),
          summaryBgColor: Colors.indigo.shade50,
          cardBgColor: Colors.white,
          textPrimaryColor: const Color(0xFF1A1C24),
          textSecondaryColor: const Color(0xFF5C6070),
          dividerColor: const Color(0xFFDDE1EE),
        );
    }
  }
}

class SablonApp extends StatefulWidget {
  const SablonApp({super.key});

  @override
  State<SablonApp> createState() => _SablonAppState();
}

class _SablonAppState extends State<SablonApp> {
  TemaBackground _temaAktif = TemaBackground.pinkSoft;
  String? _pathGambarBackground;
  bool _selesaiSplash = false;

  @override
  void initState() {
    super.initState();
    _muatPengaturanTersimpan();
  }

  Future<void> _muatPengaturanTersimpan() async {
    final namaTema = await DatabaseHelper.instance.getPengaturan('tema_background');
    final pathBg = await DatabaseHelper.instance.getPengaturan('gambar_background');

    TemaBackground temaDimuat = TemaBackground.pinkSoft;
    if (namaTema != null) {
      for (var item in TemaBackground.values) {
        if (item.name == namaTema) {
          temaDimuat = item;
          break;
        }
      }
    }

    String? pathValid;
    if (pathBg != null && pathBg.isNotEmpty && File(pathBg).existsSync()) {
      pathValid = pathBg;
    }

    if (mounted) {
      setState(() {
        _temaAktif = temaDimuat;
        _pathGambarBackground = pathValid;
      });
    }
  }

  Future<void> _gantiTema(TemaBackground temaBaru) async {
    setState(() {
      _temaAktif = temaBaru;
    });
    await DatabaseHelper.instance.simpanPengaturan('tema_background', temaBaru.name);
  }

  void _gantiGambarBackground(String? pathBaru) {
    setState(() {
      _pathGambarBackground = pathBaru;
    });
    DatabaseHelper.instance
        .simpanPengaturan('gambar_background', pathBaru ?? '');
  }

  void _lanjutKeBeranda() {
    if (mounted) {
      setState(() {
        _selesaiSplash = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = TemaConfig.dariPilihan(_temaAktif);

    return MaterialApp(
      title: 'Pembukuan Sablon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: config.brightness,
        colorScheme: ColorScheme.fromSeed(
          seedColor: config.seedColor,
          brightness: config.brightness,
        ),
        useMaterial3: true,
      ),
      home: _selesaiSplash
          ? HomePage(
              temaAktif: _temaAktif,
              temaConfig: config,
              pathGambarBackground: _pathGambarBackground,
              onTemaChanged: _gantiTema,
              onGambarBackgroundChanged: _gantiGambarBackground,
            )
          : SplashScreenPage(
              temaConfig: config,
              pathGambarBackground: _pathGambarBackground,
              onSelesai: _lanjutKeBeranda,
            ),
    );
  }
}

class SplashScreenPage extends StatefulWidget {
  final TemaConfig temaConfig;
  final String? pathGambarBackground;
  final VoidCallback onSelesai;

  const SplashScreenPage({
    super.key,
    required this.temaConfig,
    required this.pathGambarBackground,
    required this.onSelesai,
  });

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      widget.onSelesai();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    final hasCustomBg = widget.pathGambarBackground != null &&
        File(widget.pathGambarBackground!).existsSync();

    return Scaffold(
      backgroundColor: cfg.scaffoldBgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (hasCustomBg) ...[
            Image.file(
              File(widget.pathGambarBackground!),
              fit: BoxFit.cover,
            ),
            Container(
              color: cfg.scaffoldBgColor.withOpacity(0.72),
            ),
          ],
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      color: cfg.summaryBgColor.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: cfg.appBarColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: cfg.appBarColor.withOpacity(0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.print_rounded,
                          size: 56,
                          color: cfg.appBarColor,
                        ),
                        const SizedBox(height: 6),
                        Icon(
                          Icons.layers_rounded,
                          size: 24,
                          color: cfg.appBarColor.withOpacity(0.75),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'nfy STUDIO - Gemini - github',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kas & Order Sablon Plastik',
                    style: TextStyle(
                      fontSize: 14,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.8,
                      color: cfg.appBarColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sablon_book_v11.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pesanan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pelanggan TEXT,
            detail TEXT,
            qty INTEGER,
            harga_satuan INTEGER,
            total INTEGER,
            dp INTEGER,
            status TEXT,
            tanggal TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE pengeluaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            keterangan TEXT,
            nominal INTEGER,
            tanggal TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE pengaturan (
            kunci TEXT PRIMARY KEY,
            nilai TEXT
          )
        ''');
      },
    );
  }

  Future<void> simpanPengaturan(String kunci, String nilai) async {
    final db = await instance.database;
    await db.insert(
      'pengaturan',
      {'kunci': kunci, 'nilai': nilai},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getPengaturan(String kunci) async {
    final db = await instance.database;
    final rows = await db.query(
      'pengaturan',
      columns: ['nilai'],
      where: 'kunci = ?',
      whereArgs: [kunci],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['nilai']?.toString();
  }

  Future<int> insertPesanan(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('pesanan', row);
  }

  Future<int> insertPengeluaran(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('pengeluaran', row);
  }

  Future<List>> getPesanan() async {
    final db = await instance.database;
    return await db.query('pesanan', orderBy: 'id DESC');
  }

  Future<List>> getPengeluaran() async {
    final db = await instance.database;
    return await db.query('pengeluaran', orderBy: 'id DESC');
  }

  Future<int> updatePesanan(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('pesanan', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updatePengeluaran(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db
        .update('pengeluaran', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> lunasiPesanan(int id, int total) async {
    final db = await instance.database;
    return await db.update(
      'pesanan',
      {'dp': total, 'status': 'Lunas'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePesanan(int id) async {
    final db = await instance.database;
    return await db.delete('pesanan', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePengeluaran(int id) async {
    final db = await instance.database;
    return await db.delete('pengeluaran', where: 'id = ?', whereArgs: [id]);
  }
}

class HomePage extends StatefulWidget {
  final TemaBackground temaAktif;
  final TemaConfig temaConfig;
  final String? pathGambarBackground;
  final ValueChanged<TemaBackground> onTemaChanged;
  final ValueChanged<String?> onGambarBackgroundChanged;

  const HomePage({
    super.key,
    required this.temaAktif,
    required this.temaConfig,
    required this.pathGambarBackground,
    required this.onTemaChanged,
    required this.onGambarBackgroundChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List> _listPesanan = [];
  List> _listPengeluaran = [];

  int _halamanAktif = 0; // 0 = Dashboard Menu, 1 = Kelola Order, 2 = Pembayaran/Bayar DP
  int _tabKelola = 0; // 0 = Order Sablon, 1 = Belanja/Biaya

  int totalUangMasuk = 0;
  int totalPiutang = 0;
  int totalPengeluaran = 0;

  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final pesanan = await DatabaseHelper.instance.getPesanan();
    final pengeluaran = await DatabaseHelper.instance.getPengeluaran();

    int masuk = 0;
    int piutang = 0;
    int keluar = 0;

    for (var item in pesanan) {
      int total = item['total'] as int;
      int dp = item['dp'] as int;
      masuk += dp;
      if (total > dp) {
        piutang += (total - dp);
      }
    }

    for (var item in pengeluaran) {
      keluar += (item['nominal'] as int);
    }

    setState(() {
      _listPesanan = pesanan;
      _listPengeluaran = pengeluaran;
      totalUangMasuk = masuk;
      totalPiutang = piutang;
      totalPengeluaran = keluar;
    });
  }

  Future<void> _pilihGambarDariGaleri(StateSetter setModalState) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        final appDir = await getDatabasesPath();
        final fileName =
            'bg_${DateTime.now().millisecondsSinceEpoch}${p.extension(pickedFile.path)}';
        final savedPath = p.join(appDir, fileName);
        await File(pickedFile.path).copy(savedPath);

        widget.onGambarBackgroundChanged(savedPath);
        setModalState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil gambar dari galeri: $e')),
        );
      }
    }
  }

  void _showSettingsDialog() {
    TemaBackground pilihanSementara = widget.temaAktif;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasCustomBg = widget.pathGambarBackground != null &&
                File(widget.pathGambarBackground!).existsSync();

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Pengaturan — Tema & Background',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: widget.temaConfig.dividerColor),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Gambar Background dari Galeri HP',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasCustomBg
                                ? 'Gambar galeri aktif & tersimpan otomatis'
                                : 'Belum memakai gambar galeri (memakai warna tema)',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pilihGambarDariGaleri(setModalState),
                                  icon: const Icon(Icons.photo_library),
                                  label: const Text('Pilih dari Galeri'),
                                ),
                              ),
                              if (hasCustomBg) ...[
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () {
                                    widget.onGambarBackgroundChanged(null);
                                    setModalState(() {});
                                  },
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  label: const Text('Hapus',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Tema Warna & Aksen:',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    ...TemaBackground.values.map((tema) {
                      final itemConfig = TemaConfig.dariPilihan(tema);
                      return RadioListTile<TemaBackground>(
                        value: tema,
                        groupValue: pilihanSementara,
                        title: Text(itemConfig.judul,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(itemConfig.deskripsi,
                            style: const TextStyle(fontSize: 12)),
                        secondary: CircleAvatar(
                          radius: 14,
                          backgroundColor: itemConfig.appBarColor,
                        ),
                        onChanged: (nilai) {
                          if (nilai != null) {
                            setModalState(() {
                              pilihanSementara = nilai;
                            });
                            widget.onTemaChanged(nilai);
                          }
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _konfirmasiHapusOrder(Map<String, dynamic> item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Order'),
        content: Text(
            'Hapus order atas nama "${item['pelanggan']}" (${item['qty']} plastik(kg))? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await DatabaseHelper.instance.deletePesanan(item['id'] as int);
      _refreshData();
    }
  }

  Future<void> _konfirmasiHapusPengeluaran(Map<String, dynamic> item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengeluaran'),
        content: Text(
            'Hapus pengeluaran "${item['keterangan']}" sebesar ${currencyFormatter.format(item['nominal'])}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await DatabaseHelper.instance.deletePengeluaran(item['id'] as int);
      _refreshData();
    }
  }

  Future<void> _cetakNotaPdf(Map<String, dynamic> item) async {
    final pdf = pw.Document();
    final int idOrder = (item['id'] as int?) ?? 0;
    final String noNota = 'INV-${idOrder.toString().padLeft(4, '0')}';
    final String pelanggan = (item['pelanggan'] ?? '-').toString();
    final String detail = (item['detail'] ?? '-').toString();
    final String tanggal = (item['tanggal'] ?? '-').toString();
    final String status = (item['status'] ?? 'Belum Lunas').toString();
    final int qty = (item['qty'] as int?) ?? 0;
    final int hargaSatuan = (item['harga_satuan'] as int?) ?? 0;
    final int total = (item['total'] as int?) ?? (qty * hargaSatuan);
    final int dp = (item['dp'] as int?) ?? 0;
    final int sisa = total > dp ? (total - dp) : 0;
    final bool isLunas = sisa == 0 || status.toLowerCase() == 'lunas';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(18),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header Kop Usaha
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.pink50,
                  border: pw.Border.all(color: PdfColors.pink200, width: 1),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'nfy STUDIO',
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.pink800,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Jasa Sablon Plastik & Kemasan',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'NOTA ORDER',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey800,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          noNota,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.pink700,
                          ),
                        ),
                        pw.Text(
                          'Tgl: $tanggal',
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),

              // Info Pelanggan & Status Pembayaran
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Pelanggan / Pemesan:',
                            style: const pw.TextStyle(
                                fontSize: 9, color: PdfColors.grey600)),
                        pw.SizedBox(height: 2),
                        pw.Text(pelanggan,
                            style: pw.TextStyle(
                                fontSize: 11.5,
                                fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: isLunas ? PdfColors.green50 : PdfColors.orange50,
                        border: pw.Border.all(
                          color:
                              isLunas ? PdfColors.green400 : PdfColors.orange400,
                        ),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        isLunas ? 'LUNAS' : 'BELUM LUNAS',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: isLunas
                              ? PdfColors.green800
                              : PdfColors.orange800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),

              // Tabel Rincian Item Order
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.8),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.8),
                  1: const pw.FlexColumnWidth(1.1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.6),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      _pdfCellHeader('Deskripsi Sablon'),
                      _pdfCellHeader('Jumlah', align: pw.TextAlign.right),
                      _pdfCellHeader('Harga/kg', align: pw.TextAlign.right),
                      _pdfCellHeader('Subtotal', align: pw.TextAlign.right),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _pdfCellBody(detail),
                      _pdfCellBody('$qty kg', align: pw.TextAlign.right),
                      _pdfCellBody(currencyFormatter.format(hargaSatuan),
                          align: pw.TextAlign.right),
                      _pdfCellBody(currencyFormatter.format(total),
                          align: pw.TextAlign.right, isBold: true),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // Ringkasan Tagihan, DP & Sisa
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 210,
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey50,
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    children: [
                      _pdfSummaryRow('Total Tagihan',
                          currencyFormatter.format(total),
                          isBold: true),
                      pw.SizedBox(height: 4),
                      _pdfSummaryRow(
                          'Uang Muka / DP', currencyFormatter.format(dp)),
                      pw.Divider(color: PdfColors.grey400, height: 10),
                      _pdfSummaryRow(
                        'Sisa Kekurangan',
                        sisa > 0 ? currencyFormatter.format(sisa) : 'Rp 0 (LUNAS)',
                        isBold: true,
                        valueColor:
                            sisa > 0 ? PdfColors.red800 : PdfColors.green800,
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 10),

              // Catatan Transaksi
              pw.Text(
                'Catatan: Simpan nota ini sebagai bukti transaksi & pengambilan order sablon.',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
              pw.Spacer(),

              // Area Tanda Tangan
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Text('Penerima / Pemesan',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 36),
                      pw.Text('( ___________________ )',
                          style: const pw.TextStyle(
                              fontSize: 9.5, color: PdfColors.grey700)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text('Hormat Kami,',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 36),
                      pw.Text('(     nfy STUDIO     )',
                          style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey800)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Terima kasih telah mempercayakan order sablon Anda kepada nfy STUDIO.',
                  style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pw.Widget _pdfCellHeader(String text, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.grey800,
        ),
      ),
    );
  }

  pw.Widget _pdfCellBody(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    bool isBold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: PdfColors.grey900,
        ),
      ),
    );
  }

  pw.Widget _pdfSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? valueColor,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: valueColor ?? PdfColors.grey900,
          ),
        ),
      ],
    );
  }

  void _showKalkulatorHppDialog() {
    final plastikCtrl = TextEditingController();
    final tintaCtrl = TextEditingController();
    final screenCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '10');
    final marginCtrl = TextEditingController(text: '30');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        int hppPerKg = 0;
        int saranHargaJual = 0;

        return StatefulBuilder(
          builder: (context, setModalState) {
            void hitung() {
              int plastik = int.tryParse(plastikCtrl.text) ?? 0;
              int tinta = int.tryParse(tintaCtrl.text) ?? 0;
              int screen = int.tryParse(screenCtrl.text) ?? 0;
              int qty = int.tryParse(qtyCtrl.text) ?? 0;
              int margin = int.tryParse(marginCtrl.text) ?? 0;

              if (qty > 0) {
                int totalBiaya = (plastik * qty) + tinta + screen;
                hppPerKg = (totalBiaya / qty).round();
                saranHargaJual = (hppPerKg * (1 + (margin / 100))).round();
              } else {
                hppPerKg = 0;
                saranHargaJual = 0;
              }
              setModalState(() {});
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Kalkulator HPP & Harga Jual Sablon',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => hitung(),
                            decoration: const InputDecoration(
                                labelText: 'plastik(kg)',
                                border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: plastikCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => hitung(),
                            decoration: const InputDecoration(
                                labelText: 'Harga plastik(kg)',
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: tintaCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => hitung(),
                            decoration: const InputDecoration(
                                labelText: 'Total Biaya Tinta',
                                border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: screenCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => hitung(),
                            decoration: const InputDecoration(
                                labelText: 'Biaya Afdruk/Screen',
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: marginCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => hitung(),
                      decoration: const InputDecoration(
                          labelText: 'Target Laba / Margin (%)',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.temaConfig.summaryBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'HPP per plastik(kg): ${currencyFormatter.format(hppPerKg)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                              'Saran Harga Jual / plastik(kg): ${currencyFormatter.format(saranHargaJual)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.green.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFormOrderDialog({Map<String, dynamic>? existingItem}) {
    final isEditing = existingItem != null;
    final pelangganCtrl =
        TextEditingController(text: existingItem?['pelanggan']?.toString() ?? '');
    final detailCtrl =
        TextEditingController(text: existingItem?['detail']?.toString() ?? '');
    final qtyCtrl =
        TextEditingController(text: existingItem?['qty']?.toString() ?? '');
    final hargaCtrl = TextEditingController(
        text: existingItem?['harga_satuan']?.toString() ?? '');
    final dpCtrl =
        TextEditingController(text: existingItem?['dp']?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  isEditing ? 'Edit Order Sablon' : 'Catat Order Sablon Baru',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: pelangganCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama Pelanggan / Komunitas',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailCtrl,
                decoration: const InputDecoration(
                    labelText: 'Detail (Misal: Plastik HD 24cm Sablon 2 Warna)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'plastik(kg)',
                          border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Harga / plastik(kg)',
                          border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Uang Muka / DP (Isi 0 jika belum bayar)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: widget.temaConfig.appBarColor,
                    foregroundColor: widget.temaConfig.appBarTextColor,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () async {
                  int qty = int.tryParse(qtyCtrl.text) ?? 0;
                  int harga = int.tryParse(hargaCtrl.text) ?? 0;
                  int dp = int.tryParse(dpCtrl.text) ?? 0;
                  int total = qty * harga;

                  if (pelangganCtrl.text.trim().isEmpty || total == 0) return;

                  final rowData = {
                    'pelanggan': pelangganCtrl.text.trim(),
                    'detail': detailCtrl.text.trim(),
                    'qty': qty,
                    'harga_satuan': harga,
                    'total': total,
                    'dp': dp,
                    'status': dp >= total ? 'Lunas' : 'Belum Lunas',
                    'tanggal': isEditing
                        ? existingItem['tanggal']
                        : DateFormat('dd MMM yyyy').format(DateTime.now()),
                  };

                  if (isEditing) {
                    await DatabaseHelper.instance
                        .updatePesanan(existingItem['id'] as int, rowData);
                  } else {
                    await DatabaseHelper.instance.insertPesanan(rowData);
                  }

                  if (mounted) Navigator.pop(ctx);
                  _refreshData();
                },
                child:
                    Text(isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN ORDER'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFormPengeluaranDialog({Map<String, dynamic>? existingItem}) {
    final isEditing = existingItem != null;
    final ketCtrl = TextEditingController(
        text: existingItem?['keterangan']?.toString() ?? '');
    final nominalCtrl = TextEditingController(
        text: existingItem?['nominal']?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                isEditing
                    ? 'Edit Pengeluaran / Belanja Bahan'
                    : 'Catat Pengeluaran / Belanja Bahan',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: ketCtrl,
              decoration: const InputDecoration(
                  labelText: 'Keterangan (Misal: Beli Tinta, Plastik Polos)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () async {
                int nominal = int.tryParse(nominalCtrl.text) ?? 0;
                if (ketCtrl.text.trim().isEmpty || nominal == 0) return;

                final rowData = {
                  'keterangan': ketCtrl.text.trim(),
                  'nominal': nominal,
                  'tanggal': isEditing
                      ? existingItem['tanggal']
                      : DateFormat('dd MMM yyyy').format(DateTime.now()),
                };

                if (isEditing) {
                  await DatabaseHelper.instance
                      .updatePengeluaran(existingItem['id'] as int, rowData);
                } else {
                  await DatabaseHelper.instance.insertPengeluaran(rowData);
                }

                if (mounted) Navigator.pop(ctx);
                _refreshData();
              },
              child: Text(
                  isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN PENGELUARAN'),
            ),
          ],
        ),
      ),
    );
  }

  String _judulAppBar() {
    if (_halamanAktif == 1) return 'Kelola Order Sablon';
    if (_halamanAktif == 2) return 'Pembayaran / Pelunasan';
    return 'Kas & Order Sablon';
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    int kasBersih = totalUangMasuk - totalPengeluaran;
    final hasCustomBg = widget.pathGambarBackground != null &&
        File(widget.pathGambarBackground!).existsSync();

    return Scaffold(
      backgroundColor: cfg.scaffoldBgColor,
      appBar: AppBar(
        leading: _halamanAktif != 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _halamanAktif = 0),
              )
            : null,
        title: Text(
          _judulAppBar(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: cfg.appBarColor,
        foregroundColor: cfg.appBarTextColor,
        elevation: 0,
        actions: [
          if (_halamanAktif == 0)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text(
                  'nfy STUDIO',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (hasCustomBg) ...[
            Image.file(
              File(widget.pathGambarBackground!),
              fit: BoxFit.cover,
            ),
            Container(
              color: cfg.scaffoldBgColor.withOpacity(0.75),
            ),
          ],
          _buildBodyContent(cfg, kasBersih, hasCustomBg),
        ],
      ),
      floatingActionButton: _halamanAktif == 1
          ? FloatingActionButton(
              backgroundColor: cfg.appBarColor,
              foregroundColor: cfg.appBarTextColor,
              onPressed: () => _tabKelola == 0
                  ? _showFormOrderDialog()
                  : _showFormPengeluaranDialog(),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }

  Widget _buildBodyContent(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    if (_halamanAktif == 1) {
      return _buildKelolaOrderPage(cfg, hasCustomBg);
    }
    if (_halamanAktif == 2) {
      return _buildPembayaranPage(cfg, kasBersih, totalPiutang, hasCustomBg);
    }
    return _buildDashboardPosPage(cfg, kasBersih, hasCustomBg);
  }

  Widget _buildDashboardPosPage(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris Ringkasan Kas ala total penjualan di gambar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.92 : 1.0),
              border: Border(bottom: BorderSide(color: cfg.dividerColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kas Bersih (Tunai)',
                      style: TextStyle(
                        fontSize: 12,
                        color: cfg.textSecondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Piutang: ${currencyFormatter.format(totalPiutang)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: cfg.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      currencyFormatter.format(kasBersih),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, color: cfg.textSecondaryColor),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Grid 3 kolom x 2 baris seperti gambar referensi
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.95,
            children: [
              _posMenuTile(
                cfg: cfg,
                icon: Icons.inventory_2_outlined,
                label: 'Kelola Order',
                onTap: () => setState(() {
                  _tabKelola = 0;
                  _halamanAktif = 1;
                }),
              ),
              _posMenuTile(
                cfg: cfg,
                icon: Icons.shopping_bag_outlined,
                label: 'Belanja Bahan',
                onTap: () => setState(() {
                  _tabKelola = 1;
                  _halamanAktif = 1;
                }),
              ),
              _posMenuTile(
                cfg: cfg,
                icon: Icons.calculate_outlined,
                label: 'Kalkulator HPP',
                onTap: _showKalkulatorHppDialog,
              ),
              _posMenuTile(
                cfg: cfg,
                icon: Icons.payments_outlined,
                label: 'Pelunasan',
                onTap: () => setState(() => _halamanAktif = 2),
              ),
              _posMenuTile(
                cfg: cfg,
                icon: Icons.receipt_long_outlined,
                label: 'Cetak Nota',
                onTap: () {
                  if (_listPesanan.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Belum ada order sablon untuk dicetak.')),
                    );
                  } else {
                    _cetakNotaPdf(_listPesanan.first);
                  }
                },
              ),
              _posMenuTile(
                cfg: cfg,
                icon: Icons.settings_outlined,
                label: 'Pengaturan',
                onTap: _showSettingsDialog,
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Tombol lebar abu-abu & pink seperti bagian bawah gambar
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFF9EA0A5),
              foregroundColor: Colors.white,
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => setState(() {
              _tabKelola = 0;
              _halamanAktif = 1;
            }),
            child: const Text(
              'Riwayat Order Sablon',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: cfg.appBarColor,
              foregroundColor: cfg.appBarTextColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => _showFormOrderDialog(),
            child: const Text(
              'Catat Order Baru',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _posMenuTile({
    required TemaConfig cfg,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: cfg.cardBgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cfg.dividerColor, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: cfg.appBarColor),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cfg.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKelolaOrderPage(TemaConfig cfg, bool hasCustomBg) {
    return Column(
      children: [
        // Dua tombol tab berdampingan seperti gambar tengah ("Produk" | "Kategori")
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _tabKelola == 0 ? cfg.appBarColor : cfg.cardBgColor,
                    foregroundColor: _tabKelola == 0
                        ? cfg.appBarTextColor
                        : cfg.textSecondaryColor,
                    elevation: 0,
                    side: BorderSide(color: cfg.dividerColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => setState(() => _tabKelola = 0),
                  child: const Text('Order Sablon'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _tabKelola == 1 ? cfg.appBarColor : cfg.cardBgColor,
                    foregroundColor: _tabKelola == 1
                        ? cfg.appBarTextColor
                        : cfg.textSecondaryColor,
                    elevation: 0,
                    side: BorderSide(color: cfg.dividerColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => setState(() => _tabKelola = 1),
                  child: const Text('Belanja / Biaya'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _tabKelola == 0
              ? ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: _listPesanan.length,
                  itemBuilder: (context, index) {
                    final item = _listPesanan[index];
                    int sisa = (item['total'] as int) - (item['dp'] as int);
                    bool isLunas = item['status'] == 'Lunas';

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: cfg.cardBgColor
                            .withOpacity(hasCustomBg ? 0.94 : 1.0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: cfg.dividerColor),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cfg.appBarColor.withOpacity(0.18),
                          child: Text(
                            '${item['qty']}',
                            style: TextStyle(
                                color: cfg.appBarColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                          ),
                        ),
                        title: Text(
                          '${item['pelanggan']} • ${currencyFormatter.format(item['total'])}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: cfg.textPrimaryColor),
                        ),
                        subtitle: Text(
                          isLunas
                              ? '${item['detail']} • LUNAS'
                              : '${item['detail']} • Kurang ${currencyFormatter.format(sisa)}',
                          style: TextStyle(
                              fontSize: 12,
                              color: isLunas
                                  ? cfg.textSecondaryColor
                                  : Colors.red.shade600),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Cetak Nota PDF',
                              icon: Icon(Icons.print,
                                  size: 20, color: cfg.appBarColor),
                              onPressed: () => _cetakNotaPdf(item),
                            ),
                            IconButton(
                              tooltip: 'Edit Order',
                              icon: const Icon(Icons.edit_outlined,
                                  size: 20, color: Colors.amber),
                              onPressed: () =>
                                  _showFormOrderDialog(existingItem: item),
                            ),
                            IconButton(
                              tooltip: 'Hapus Order',
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () => _konfirmasiHapusOrder(item),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: _listPengeluaran.length,
                  itemBuilder: (context, index) {
                    final item = _listPengeluaran[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: cfg.cardBgColor
                            .withOpacity(hasCustomBg ? 0.94 : 1.0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: cfg.dividerColor),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red.withOpacity(0.12),
                          child: const Icon(Icons.shopping_bag_outlined,
                              color: Colors.red, size: 20),
                        ),
                        title: Text(
                          item['keterangan'],
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: cfg.textPrimaryColor),
                        ),
                        subtitle: Text(
                          '${item['tanggal']} • - ${currencyFormatter.format(item['nominal'])}',
                          style: TextStyle(
                              fontSize: 12, color: cfg.textSecondaryColor),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit Pengeluaran',
                              icon: const Icon(Icons.edit_outlined,
                                  size: 20, color: Colors.amber),
                              onPressed: () => _showFormPengeluaranDialog(
                                  existingItem: item),
                            ),
                            IconButton(
                              tooltip: 'Hapus Pengeluaran',
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () =>
                                  _konfirmasiHapusPengeluaran(item),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPembayaranPage(
      TemaConfig cfg, int kasBersih, int piutang, bool hasCustomBg) {
    final belumLunas = _listPesanan
        .where((item) => (item['total'] as int) > (item['dp'] as int))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cfg.dividerColor, width: 1.5),
          ),
          child: Column(
            children: [
              Text('Total Piutang Belum Lunas',
                  style: TextStyle(color: cfg.textSecondaryColor, fontSize: 13)),
              const SizedBox(height: 4),
              Text(
                currencyFormatter.format(piutang),
                style: TextStyle(
                  color: cfg.appBarColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kas Masuk: ${currencyFormatter.format(totalUangMasuk)} • Kas Bersih: ${currencyFormatter.format(kasBersih)}',
                style: TextStyle(color: cfg.textSecondaryColor, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Daftar Order Menunggu Pelunasan (${belumLunas.length})',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: cfg.textPrimaryColor),
        ),
        const SizedBox(height: 8),
        if (belumLunas.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cfg.cardBgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cfg.dividerColor),
            ),
            child: const Center(child: Text('Semua order sudah lunas.')),
          )
        else
          ...belumLunas.map((item) {
            int sisa = (item['total'] as int) - (item['dp'] as int);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: cfg.dividerColor),
              ),
              child: ListTile(
                title: Text(item['pelanggan'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Sisa tagihan: ${currencyFormatter.format(sisa)}'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cfg.appBarColor,
                    foregroundColor: cfg.appBarTextColor,
                  ),
                  onPressed: () async {
                    await DatabaseHelper.instance
                        .lunasiPesanan(item['id'] as int, item['total'] as int);
                    _refreshData();
                  },
                  child: const Text('Lunasi'),
                ),
              ),
            );
          }),
      ],
    );
  }
}
