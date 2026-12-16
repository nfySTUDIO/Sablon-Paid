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
  unguModern,
  pinkSoft,
  unguGelap,
  gelapArang,
  hijauMint,
}

class TemaConfig {
  final String judul;
  final String deskripsi;
  final Brightness brightness;
  final Color primaryColor;
  final Color secondaryGradientColor;
  final Color appBarTextColor;
  final Color scaffoldBgColor;
  final Color surfaceSoftColor;
  final Color cardBgColor;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  final Color borderColor;

  const TemaConfig({
    required this.judul,
    required this.deskripsi,
    required this.brightness,
    required this.primaryColor,
    required this.secondaryGradientColor,
    required this.appBarTextColor,
    required this.scaffoldBgColor,
    required this.surfaceSoftColor,
    required this.cardBgColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
  });

  static TemaConfig dariPilihan(TemaBackground pilihan) {
    switch (pilihan) {
      case TemaBackground.unguModern:
        return const TemaConfig(
          judul: 'Ungu Modern (Task UI Style)',
          deskripsi: 'Latar putih bersih dengan kartu gradien ungu violet & sudut membulat',
          brightness: Brightness.light,
          primaryColor: Color(0xFF5B43E9),
          secondaryGradientColor: Color(0xFF7D67FF),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFF7F8FC),
          surfaceSoftColor: Color(0xFFEDEAFE),
          cardBgColor: Colors.white,
          textPrimaryColor: Color(0xFF1F2133),
          textSecondaryColor: Color(0xFF7E8299),
          borderColor: Color(0xFFE7E8F2),
        );
      case TemaBackground.pinkSoft:
        return const TemaConfig(
          judul: 'Pink Soft',
          deskripsi: 'Tampilan bersih dengan aksen pink lembut',
          brightness: Brightness.light,
          primaryColor: Color(0xFFE5849E),
          secondaryGradientColor: Color(0xFFF2A4B9),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFFFF9FB),
          surfaceSoftColor: Color(0xFFFFEDF2),
          cardBgColor: Colors.white,
          textPrimaryColor: Color(0xFF2B2B2B),
          textSecondaryColor: Color(0xFF7A7A7A),
          borderColor: Color(0xFFF2C6D2),
        );
      case TemaBackground.unguGelap:
        return const TemaConfig(
          judul: 'Ungu Gelap',
          deskripsi: 'Latar belakang gelap dengan aksen ungu modern',
          brightness: Brightness.dark,
          primaryColor: Color(0xFF7B61FF),
          secondaryGradientColor: Color(0xFF5239D6),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFF120B1E),
          surfaceSoftColor: Color(0xFF24173B),
          cardBgColor: Color(0xFF1D1330),
          textPrimaryColor: Color(0xFFF3ECFF),
          textSecondaryColor: Color(0xFFB9A8D9),
          borderColor: Color(0xFF3A2759),
        );
      case TemaBackground.gelapArang:
        return const TemaConfig(
          judul: 'Gelap Arang',
          deskripsi: 'Latar belakang gelap netral untuk malam hari',
          brightness: Brightness.dark,
          primaryColor: Color(0xFF5B43E9),
          secondaryGradientColor: Color(0xFF4330B8),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFF101216),
          surfaceSoftColor: Color(0xFF1E222B),
          cardBgColor: Color(0xFF181B22),
          textPrimaryColor: Color(0xFFF1F3F5),
          textSecondaryColor: Color(0xFFADB5BD),
          borderColor: Color(0xFF2C313C),
        );
      case TemaBackground.hijauMint:
        return const TemaConfig(
          judul: 'Hijau Mint',
          deskripsi: 'Nuansa hijau segar dan bersih',
          brightness: Brightness.light,
          primaryColor: Color(0xFF00796B),
          secondaryGradientColor: Color(0xFF26A69A),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFF1F8F6),
          surfaceSoftColor: Color(0xFFE0F2F1),
          cardBgColor: Colors.white,
          textPrimaryColor: Color(0xFF102A27),
          textSecondaryColor: Color(0xFF4A6B66),
          borderColor: Color(0xFFB2DFDB),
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
  TemaBackground _temaAktif = TemaBackground.unguModern;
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

    TemaBackground temaDimuat = TemaBackground.unguModern;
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
      title: 'nfy STUDIO - Pembukuan Sablon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: config.brightness,
        colorScheme: ColorScheme.fromSeed(
          seedColor: config.primaryColor,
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
              color: cfg.scaffoldBgColor.withOpacity(0.76),
            ),
          ],
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cfg.primaryColor,
                          cfg.secondaryGradientColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: cfg.primaryColor.withOpacity(0.32),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.print_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                        SizedBox(height: 4),
                        Icon(
                          Icons.layers_rounded,
                          size: 20,
                          color: Colors.white70,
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
                      letterSpacing: 1.4,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kas & Manajemen Order Sablon',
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
                      color: cfg.primaryColor,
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
        await db.execute(
          'CREATE TABLE pesanan (id INTEGER PRIMARY KEY AUTOINCREMENT, pelanggan TEXT, detail TEXT, qty INTEGER, harga_satuan INTEGER, total INTEGER, dp INTEGER, status TEXT, tanggal TEXT)',
        );

        await db.execute(
          'CREATE TABLE pengeluaran (id INTEGER PRIMARY KEY AUTOINCREMENT, keterangan TEXT, nominal INTEGER, tanggal TEXT)',
        );

        await db.execute(
          'CREATE TABLE pengaturan (kunci TEXT PRIMARY KEY, nilai TEXT)',
        );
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

  Future<List<Map<String, dynamic>>> getPesanan() async {
    final db = await instance.database;
    return await db.query('pesanan', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getPengeluaran() async {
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
  List<Map<String, dynamic>> _listPesanan = [];
  List<Map<String, dynamic>> _listPengeluaran = [];

  // Bottom Nav Index: 0 = Beranda, 1 = Jadwal & Order, 2 = Kalkulator HPP, 3 = Pelunasan
  int _navIndex = 0;

  // Filter pill di Beranda: 0 = Semua Order, 1 = Belum Lunas, 2 = Lunas
  int _filterBeranda = 0;

  // Sub-tab di Layar 2 (Jadwal & Order): 0 = Order Sablon, 1 = Belanja Bahan
  int _subTabOrder = 0;

  // Index tanggal aktif di strip kalender horizontal Layar 2
  int _selectedDayOffset = 0;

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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasCustomBg = widget.pathGambarBackground != null &&
                File(widget.pathGambarBackground!).existsSync();

            return Padding(
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const Text(
                      'Pengaturan — Tema & Background',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: widget.temaConfig.borderColor),
                        borderRadius: BorderRadius.circular(16),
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
                                : 'Belum memakai gambar galeri (memakai latar bersih tema)',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pilihGambarDariGaleri(setModalState),
                                  icon: const Icon(Icons.photo_library_outlined),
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
                    const SizedBox(height: 16),
                    const Text(
                      'Tema Warna & Aksen:',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    ...TemaBackground.values.map((tema) {
                      final itemConfig = TemaConfig.dariPilihan(tema);
                      return RadioListTile<TemaBackground>(
                        value: tema,
                        groupValue: pilihanSementara,
                        activeColor: widget.temaConfig.primaryColor,
                        title: Text(itemConfig.judul,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(itemConfig.deskripsi,
                            style: const TextStyle(fontSize: 12)),
                        secondary: CircleAvatar(
                          radius: 14,
                          backgroundColor: itemConfig.primaryColor,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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

  // ==================== CETAK NOTA PDF DETAIL (A5) ====================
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
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.deepPurple50,
                  border:
                      pw.Border.all(color: PdfColors.deepPurple200, width: 1),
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
                            color: PdfColors.deepPurple800,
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
                            color: PdfColors.deepPurple700,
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
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                          color: isLunas
                              ? PdfColors.green400
                              : PdfColors.orange400,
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
              pw.Table(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.8),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.8),
                  1: const pw.FlexColumnWidth(1.1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.6),
                },
                children: [
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey100),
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
                      _pdfSummaryRow(
                          'Total Tagihan', currencyFormatter.format(total),
                          isBold: true),
                      pw.SizedBox(height: 4),
                      _pdfSummaryRow(
                          'Uang Muka / DP', currencyFormatter.format(dp)),
                      pw.Divider(color: PdfColors.grey400, height: 10),
                      _pdfSummaryRow(
                        'Sisa Kekurangan',
                        sisa > 0
                            ? currencyFormatter.format(sisa)
                            : 'Rp 0 (LUNAS)',
                        isBold: true,
                        valueColor:
                            sisa > 0 ? PdfColors.red800 : PdfColors.green800,
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Catatan: Simpan nota ini sebagai bukti transaksi & pengambilan order sablon.',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
              pw.Spacer(),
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
                  style: const pw.TextStyle(
                      fontSize: 9.5, color: PdfColors.grey700),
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

  pw.Widget _pdfCellHeader(String text,
      {pw.TextAlign align = pw.TextAlign.left}) {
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

  // ==================== LAYAR 3: FULLSCREEN CREATE / EDIT ORDER (GAYA REFERENSI KANAN) ====================
  void _openCreateOrderScreen({Map<String, dynamic>? existingItem}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => CreateOrderScreen(
          temaConfig: widget.temaConfig,
          existingItem: existingItem,
          onSaved: () {
            _refreshData();
          },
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          left: 22,
          right: 22,
          top: 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                isEditing
                    ? 'Edit Belanja / Biaya Sablon'
                    : 'Catat Belanja Bahan / Biaya',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            TextField(
              controller: ketCtrl,
              decoration: InputDecoration(
                labelText: 'Keterangan (Misal: Beli Tinta PVC, Plastik HD)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nominal (Rp)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.temaConfig.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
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
                isEditing ? 'Simpan Perubahan' : 'Simpan Pengeluaran',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    int kasBersih = totalUangMasuk - totalPengeluaran;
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
              color: cfg.scaffoldBgColor.withOpacity(0.78),
            ),
          ],
          SafeArea(
            child: _buildCurrentTab(cfg, kasBersih, hasCustomBg),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cfg.cardBgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (idx) => setState(() => _navIndex = idx),
          type: BottomNavigationBarType.fixed,
          backgroundColor: cfg.cardBgColor,
          selectedItemColor: cfg.primaryColor,
          unselectedItemColor: cfg.textSecondaryColor.withOpacity(0.65),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 26),
              activeIcon: Icon(Icons.home_rounded, size: 28),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined, size: 24),
              activeIcon: Icon(Icons.calendar_month_rounded, size: 26),
              label: 'Order',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate_outlined, size: 25),
              activeIcon: Icon(Icons.calculate_rounded, size: 27),
              label: 'HPP',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined, size: 25),
              activeIcon: Icon(Icons.account_balance_wallet_rounded, size: 27),
              label: 'Pelunasan',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    switch (_navIndex) {
      case 1:
        return _buildScheduleOrderScreen(cfg, hasCustomBg);
      case 2:
        return _buildKalkulatorHppTab(cfg, hasCustomBg);
      case 3:
        return _buildPelunasanTab(cfg, kasBersih, hasCustomBg);
      case 0:
      default:
        return _buildHomeDashboardScreen(cfg, kasBersih, hasCustomBg);
    }
  }

  // ==================== LAYAR 1: DASHBOARD MODERN (GAYA REFERENSI KIRI) ====================
  Widget _buildHomeDashboardScreen(
      TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final filteredOrders = _listPesanan.where((item) {
      int sisa = (item['total'] as int) - (item['dp'] as int);
      if (_filterBeranda == 1) return sisa > 0;
      if (_filterBeranda == 2) return sisa <= 0;
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar: Menu / Settings di kiri & Avatar Ungu Bulat di kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: _showSettingsDialog,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cfg.cardBgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cfg.borderColor),
                  ),
                  child: Icon(Icons.tune_rounded,
                      color: cfg.textPrimaryColor, size: 22),
                ),
              ),
              InkWell(
                onTap: _showSettingsDialog,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cfg.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: cfg.primaryColor.withOpacity(0.32),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: Colors.white, size: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Sapaan Besar ala "Hello, Daisy!"
          Text(
            'Halo, nfy STUDIO!',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: cfg.textPrimaryColor,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pantau kas & progres sablon plastik hari ini',
            style: TextStyle(
              fontSize: 13.5,
              color: cfg.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 20),

          // Filter Pills ("Semua Order", "Belum Lunas", "Lunas")
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterPill(cfg, 'Semua Order', 0),
                const SizedBox(width: 10),
                _buildFilterPill(cfg, 'Belum Lunas', 1),
                const SizedBox(width: 10),
                _buildFilterPill(cfg, 'Lunas', 2),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Kartu Gradien Ungu Horizontal (Carousel seperti Project 1 / Project 2)
          SizedBox(
            height: 185,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                _buildGradientHighlightCard(
                  cfg: cfg,
                  badgeText: 'Kas Studio',
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Kas Bersih\n${currencyFormatter.format(kasBersih)}',
                  footer:
                      'Masuk: ${currencyFormatter.format(totalUangMasuk)}',
                  isPrimary: true,
                  onTap: () => setState(() => _navIndex = 1),
                ),
                const SizedBox(width: 14),
                _buildGradientHighlightCard(
                  cfg: cfg,
                  badgeText: 'Tagihan',
                  icon: Icons.pending_actions_rounded,
                  title:
                      'Piutang Order\n${currencyFormatter.format(totalPiutang)}',
                  footer: 'Ketuk untuk pelunasan',
                  isPrimary: false,
                  onTap: () => setState(() => _navIndex = 3),
                ),
                const SizedBox(width: 14),
                _buildGradientHighlightCard(
                  cfg: cfg,
                  badgeText: 'Belanja',
                  icon: Icons.shopping_bag_rounded,
                  title:
                      'Biaya Bahan\n${currencyFormatter.format(totalPengeluaran)}',
                  footer: 'Catat tinta & plastik',
                  isPrimary: true,
                  onTap: () {
                    setState(() {
                      _subTabOrder = 1;
                      _navIndex = 1;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Header Bagian Bawah ("Progres Order" + Tombol + Order)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progres Order',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: cfg.textPrimaryColor,
                ),
              ),
              TextButton.icon(
                onPressed: () => _openCreateOrderScreen(),
                icon: Icon(Icons.add_circle_rounded,
                    color: cfg.primaryColor, size: 20),
                label: Text(
                  'Order Baru',
                  style: TextStyle(
                    color: cfg.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (filteredOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cfg.borderColor),
              ),
              child: Center(
                child: Text(
                  'Belum ada data order pada filter ini.',
                  style: TextStyle(color: cfg.textSecondaryColor),
                ),
              ),
            )
          else
            ...filteredOrders.take(6).map((item) => _buildModernOrderTile(
                  cfg: cfg,
                  item: item,
                  hasCustomBg: hasCustomBg,
                )),
        ],
      ),
    );
  }

  Widget _buildFilterPill(TemaConfig cfg, String label, int index) {
    final active = _filterBeranda == index;
    return InkWell(
      onTap: () => setState(() => _filterBeranda = index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? cfg.cardBgColor : cfg.surfaceSoftColor.withOpacity(0.55),
          borderRadius: BorderRadius.circular(20),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? cfg.textPrimaryColor : cfg.textSecondaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildGradientHighlightCard({
    required TemaConfig cfg,
    required String badgeText,
    required IconData icon,
    required String title,
    required String footer,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 195,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPrimary
                ? [cfg.primaryColor, cfg.secondaryGradientColor]
                : [
                    cfg.primaryColor.withOpacity(0.75),
                    cfg.secondaryGradientColor.withOpacity(0.68),
                  ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: cfg.primaryColor.withOpacity(0.24),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            Text(
              footer,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== LAYAR 2: JADWAL & DAFTAR ORDER (GAYA REFERENSI TENGAH) ====================
  Widget _buildScheduleOrderScreen(TemaConfig cfg, bool hasCustomBg) {
    final now = DateTime.now();
    final monthTitle = DateFormat('MMM, yyyy').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header putih atas dengan Bulan/Tahun & Tombol Pill "+ Order Baru"
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          decoration: BoxDecoration(
            color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    monthTitle,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cfg.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    onPressed: () => _subTabOrder == 0
                        ? _openCreateOrderScreen()
                        : _showFormPengeluaranDialog(),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      _subTabOrder == 0 ? 'Order Baru' : 'Belanja Baru',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Strip Pemilih Tanggal Horizontal seperti di gambar tengah
              SizedBox(
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final date = now.add(Duration(days: idx - 1));
                    final isSelected = _selectedDayOffset == idx;
                    return InkWell(
                      onTap: () => setState(() => _selectedDayOffset = idx),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: 52,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? cfg.primaryColor
                              : cfg.scaffoldBgColor,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('dd').format(date),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : cfg.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              DateFormat('EEE').format(date),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isSelected
                                    ? Colors.white70
                                    : cfg.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Sub-Tab Switcher: Order Sablon vs Belanja Bahan
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _subTabOrder == 0 ? 'Daftar Order' : 'Belanja & Biaya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: cfg.textPrimaryColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cfg.surfaceSoftColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _miniSwitchChip(cfg, 'Order', 0),
                    _miniSwitchChip(cfg, 'Belanja', 1),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Daftar Kartu Item Putih Membulat
        Expanded(
          child: _subTabOrder == 0
              ? ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: _listPesanan.length,
                  itemBuilder: (context, index) {
                    return _buildModernOrderTile(
                      cfg: cfg,
                      item: _listPesanan[index],
                      hasCustomBg: hasCustomBg,
                    );
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: _listPengeluaran.length,
                  itemBuilder: (context, index) {
                    final item = _listPengeluaran[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: cfg.cardBgColor
                            .withOpacity(hasCustomBg ? 0.94 : 1.0),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cfg.borderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.shopping_bag_rounded,
                                color: Colors.red, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['keterangan'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: cfg.textPrimaryColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item['tanggal']} • - ${currencyFormatter.format(item['nominal'])}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cfg.textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 20, color: Colors.amber),
                            onPressed: () =>
                                _showFormPengeluaranDialog(existingItem: item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 20, color: Colors.red),
                            onPressed: () => _konfirmasiHapusPengeluaran(item),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _miniSwitchChip(TemaConfig cfg, String label, int idx) {
    final selected = _subTabOrder == idx;
    return InkWell(
      onTap: () => setState(() => _subTabOrder = idx),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cfg.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : cfg.textSecondaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildModernOrderTile({
    required TemaConfig cfg,
    required Map<String, dynamic> item,
    required bool hasCustomBg,
  }) {
    int sisa = (item['total'] as int) - (item['dp'] as int);
    bool isLunas = sisa <= 0 || item['status'] == 'Lunas';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cfg.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: cfg.primaryColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${item['qty']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  'kg',
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['pelanggan'],
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isLunas
                      ? '${currencyFormatter.format(item['total'])} • LUNAS'
                      : '${currencyFormatter.format(item['total'])} • Kurang ${currencyFormatter.format(sisa)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isLunas
                        ? cfg.textSecondaryColor
                        : Colors.red.shade600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cetak Nota PDF',
            icon: Icon(Icons.print_rounded, size: 20, color: cfg.primaryColor),
            onPressed: () => _cetakNotaPdf(item),
          ),
          IconButton(
            tooltip: 'Edit Order',
            icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.amber),
            onPressed: () => _openCreateOrderScreen(existingItem: item),
          ),
          IconButton(
            tooltip: 'Hapus Order',
            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
            onPressed: () => _konfirmasiHapusOrder(item),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 3: KALKULATOR HPP ====================
  Widget _buildKalkulatorHppTab(TemaConfig cfg, bool hasCustomBg) {
    return _KalkulatorHppView(
      temaConfig: cfg,
      currencyFormatter: currencyFormatter,
      hasCustomBg: hasCustomBg,
    );
  }

  // ==================== TAB 4: PELUNASAN PIUTANG ====================
  Widget _buildPelunasanTab(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final belumLunas = _listPesanan
        .where((item) => (item['total'] as int) > (item['dp'] as int))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Pelunasan Tagihan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: cfg.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cfg.primaryColor, cfg.secondaryGradientColor],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Piutang Belum Lunas',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                currencyFormatter.format(totalPiutang),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kas Bersih Saat Ini: ${currencyFormatter.format(kasBersih)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Menunggu Pelunasan (${belumLunas.length})',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: cfg.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 10),
        if (belumLunas.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cfg.cardBgColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cfg.borderColor),
            ),
            child: const Center(child: Text('Semua order sudah lunas.')),
          )
        else
          ...belumLunas.map((item) {
            int sisa = (item['total'] as int) - (item['dp'] as int);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1.0),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cfg.borderColor),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item['pelanggan'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle:
                    Text('Sisa tagihan: ${currencyFormatter.format(sisa)}'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cfg.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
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

// ==================== WIDGET KALKULATOR HPP ====================
class _KalkulatorHppView extends StatefulWidget {
  final TemaConfig temaConfig;
  final NumberFormat currencyFormatter;
  final bool hasCustomBg;

  const _KalkulatorHppView({
    required this.temaConfig,
    required this.currencyFormatter,
    required this.hasCustomBg,
  });

  @override
  State<_KalkulatorHppView> createState() => _KalkulatorHppViewState();
}

class _KalkulatorHppViewState extends State<_KalkulatorHppView> {
  final plastikCtrl = TextEditingController();
  final tintaCtrl = TextEditingController();
  final screenCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '10');
  final marginCtrl = TextEditingController(text: '30');

  int hppPerKg = 0;
  int saranHargaJual = 0;

  void _hitung() {
    int plastik = int.tryParse(plastikCtrl.text) ?? 0;
    int tinta = int.tryParse(tintaCtrl.text) ?? 0;
    int screen = int.tryParse(screenCtrl.text) ?? 0;
    int qty = int.tryParse(qtyCtrl.text) ?? 0;
    int margin = int.tryParse(marginCtrl.text) ?? 0;

    setState(() {
      if (qty > 0) {
        int totalBiaya = (plastik * qty) + tinta + screen;
        hppPerKg = (totalBiaya / qty).round();
        saranHargaJual = (hppPerKg * (1 + (margin / 100))).round();
      } else {
        hppPerKg = 0;
        saranHargaJual = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kalkulator HPP Sablon',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: cfg.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cfg.cardBgColor.withOpacity(widget.hasCustomBg ? 0.94 : 1),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cfg.borderColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _hitung(),
                        decoration: InputDecoration(
                          labelText: 'plastik(kg)',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: plastikCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _hitung(),
                        decoration: InputDecoration(
                          labelText: 'Harga plastik(kg)',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tintaCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _hitung(),
                        decoration: InputDecoration(
                          labelText: 'Total Biaya Tinta',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: screenCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _hitung(),
                        decoration: InputDecoration(
                          labelText: 'Biaya Afdruk/Screen',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: marginCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _hitung(),
                  decoration: InputDecoration(
                    labelText: 'Target Laba / Margin (%)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cfg.primaryColor, cfg.secondaryGradientColor],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HPP per plastik(kg): ${widget.currencyFormatter.format(hppPerKg)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saran Harga Jual / plastik(kg): ${widget.currencyFormatter.format(saranHargaJual)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== LAYAR 3: FORM CREATE / EDIT ORDER (GAYA REFERENSI KANAN) ====================
class CreateOrderScreen extends StatefulWidget {
  final TemaConfig temaConfig;
  final Map<String, dynamic>? existingItem;
  final VoidCallback onSaved;

  const CreateOrderScreen({
    super.key,
    required this.temaConfig,
    this.existingItem,
    required this.onSaved,
  });

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  late TextEditingController _pelangganCtrl;
  late TextEditingController _detailCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _hargaCtrl;
  late TextEditingController _dpCtrl;
  late String _tanggalOrder;

  final List<String> _kategoriPlastik = [
    'Plastik HD',
    'Plastik PE',
    'Plastik PP',
    'Plastik OPP',
    'Paper Bag',
    'Cup Sablon',
  ];
  String _kategoriDipilih = 'Plastik HD';

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _pelangganCtrl =
        TextEditingController(text: item?['pelanggan']?.toString() ?? '');
    _detailCtrl =
        TextEditingController(text: item?['detail']?.toString() ?? '');
    _qtyCtrl = TextEditingController(text: item?['qty']?.toString() ?? '');
    _hargaCtrl =
        TextEditingController(text: item?['harga_satuan']?.toString() ?? '');
    _dpCtrl = TextEditingController(text: item?['dp']?.toString() ?? '');
    _tanggalOrder = item?['tanggal']?.toString() ??
        DateFormat('dd MMM yyyy').format(DateTime.now());
  }

  Future<void> _simpanOrder() async {
    int qty = int.tryParse(_qtyCtrl.text) ?? 0;
    int harga = int.tryParse(_hargaCtrl.text) ?? 0;
    int dp = int.tryParse(_dpCtrl.text) ?? 0;
    int total = qty * harga;

    if (_pelangganCtrl.text.trim().isEmpty || total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Isi nama pelanggan, plastik(kg), dan harga/kg.')),
      );
      return;
    }

    String detailFinal = _detailCtrl.text.trim().isEmpty
        ? _kategoriDipilih
        : '${_detailCtrl.text.trim()} ($_kategoriDipilih)';

    final rowData = {
      'pelanggan': _pelangganCtrl.text.trim(),
      'detail': detailFinal,
      'qty': qty,
      'harga_satuan': harga,
      'total': total,
      'dp': dp,
      'status': dp >= total ? 'Lunas' : 'Belum Lunas',
      'tanggal': _tanggalOrder,
    };

    if (widget.existingItem != null) {
      await DatabaseHelper.instance
          .updatePesanan(widget.existingItem!['id'] as int, rowData);
    } else {
      await DatabaseHelper.instance.insertPesanan(rowData);
    }

    widget.onSaved();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    final isEditing = widget.existingItem != null;

    return Scaffold(
      backgroundColor: cfg.primaryColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header Ungu Atas + Input Garis Bawah (Name & Date)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        isEditing ? 'Edit Order Sablon' : 'Catat Order Baru',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nama Pelanggan / Toko',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        TextField(
                          controller: _pelangganCtrl,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Contoh: Toko Roti Berkah',
                            hintStyle: TextStyle(color: Colors.white38),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white38),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.white, width: 1.8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Tanggal Order',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _tanggalOrder,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Divider(color: Colors.white38, height: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Panel Putih Melengkung Bawah
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                decoration: BoxDecoration(
                  color: cfg.cardBgColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _qtyCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'plastik(kg)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: _hargaCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Harga / plastik(kg)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _dpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Uang Muka / DP (Isi 0 jika belum bayar)',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _detailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi (Ukuran & Warna Tinta)',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Kategori Kemasan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: cfg.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _kategoriPlastik.map((kat) {
                          final selected = _kategoriDipilih == kat;
                          return ChoiceChip(
                            label: Text(kat),
                            selected: selected,
                            selectedColor: cfg.primaryColor,
                            backgroundColor: cfg.surfaceSoftColor,
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : cfg.textSecondaryColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide.none,
                            ),
                            onSelected: (_) {
                              setState(() => _kategoriDipilih = kat);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 26),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cfg.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: _simpanOrder,
                        child: Text(
                          isEditing ? 'Simpan Perubahan' : 'Simpan Order',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
