import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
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
  merahBerryModern,
  unguModern,
  pinkSoft,
  unguGelap,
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
      case TemaBackground.merahBerryModern:
        return const TemaConfig(
          judul: 'Merah Berry Modern',
          deskripsi: 'Latar putih bersih dengan aksen merah berry & chip pill tajam',
          brightness: Brightness.light,
          primaryColor: Color(0xFFE01E5A),
          secondaryGradientColor: Color(0xFFFF5A8A),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFFFFFFF),
          surfaceSoftColor: Color(0xFFF6F6F9),
          cardBgColor: Color(0xFFF6F6F9),
          textPrimaryColor: Color(0xFF141416),
          textSecondaryColor: Color(0xFF7A7C85),
          borderColor: Color(0xFFEAECEF),
        );
      case TemaBackground.unguModern:
        return const TemaConfig(
          judul: 'Ungu Modern',
          deskripsi: 'Latar putih bersih dengan aksen ungu violet modern',
          brightness: Brightness.light,
          primaryColor: Color(0xFF563EE8),
          secondaryGradientColor: Color(0xFF816BFF),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFFAFAFC),
          surfaceSoftColor: Color(0xFFF2F1F8),
          cardBgColor: Color(0xFFF4F3FA),
          textPrimaryColor: Color(0xFF141416),
          textSecondaryColor: Color(0xFF7A7C85),
          borderColor: Color(0xFFE8E6F2),
        );
      case TemaBackground.pinkSoft:
        return const TemaConfig(
          judul: 'Pink Soft',
          deskripsi: 'Tampilan bersih dengan aksen pink lembut',
          brightness: Brightness.light,
          primaryColor: Color(0xFFE5849E),
          secondaryGradientColor: Color(0xFFF2A4B9),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFFFFCFD),
          surfaceSoftColor: Color(0xFFFFF2F6),
          cardBgColor: Color(0xFFFFF5F8),
          textPrimaryColor: Color(0xFF1D1B1C),
          textSecondaryColor: Color(0xFF7A7275),
          borderColor: Color(0xFFF4DCE3),
        );
      case TemaBackground.unguGelap:
        return const TemaConfig(
          judul: 'Ungu Gelap',
          deskripsi: 'Latar belakang gelap dengan aksen ungu modern',
          brightness: Brightness.dark,
          primaryColor: Color(0xFF8C6EFF),
          secondaryGradientColor: Color(0xFFB39DFF),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFF120B1E),
          surfaceSoftColor: Color(0xFF211636),
          cardBgColor: Color(0xFF1C122E),
          textPrimaryColor: Color(0xFFF5F0FF),
          textSecondaryColor: Color(0xFFB4A4D4),
          borderColor: Color(0xFF342352),
        );
      case TemaBackground.hijauMint:
        return const TemaConfig(
          judul: 'Hijau Mint',
          deskripsi: 'Nuansa hijau segar dan bersih',
          brightness: Brightness.light,
          primaryColor: Color(0xFF00796B),
          secondaryGradientColor: Color(0xFF26A69A),
          appBarTextColor: Colors.white,
          scaffoldBgColor: Color(0xFFFAFCFB),
          surfaceSoftColor: Color(0xFFEDF6F4),
          cardBgColor: Color(0xFFF0F8F6),
          textPrimaryColor: Color(0xFF102A27),
          textSecondaryColor: Color(0xFF54706C),
          borderColor: Color(0xFFD5E8E4),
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
  TemaBackground _temaAktif = TemaBackground.merahBerryModern;
  String? _pathGambarBackground;
  bool _selesaiSplash = false;

  @override
  void initState() {
    super.initState();
    _muatPengaturanTersimpan();
  }

  Future<void> _muatPengaturanTersimpan() async {
    final namaTema =
        await DatabaseHelper.instance.getPengaturan('tema_background');
    final pathBg =
        await DatabaseHelper.instance.getPengaturan('gambar_background');

    TemaBackground temaDimuat = TemaBackground.merahBerryModern;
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
    await DatabaseHelper.instance
        .simpanPengaturan('tema_background', temaBaru.name);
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
              color: cfg.scaffoldBgColor.withOpacity(0.78),
            ),
          ],
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: cfg.primaryColor,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: cfg.primaryColor.withOpacity(0.28),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.print_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'nfy STUDIO Gemini github',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: cfg.textPrimaryColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kas, Order & Manajemen Sablon',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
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
    _database = await _initDB('sablon_book_v12.db');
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

  int _navIndex = 0;
  int _topSubTab = 0; // 0: Overview, 1: Order, 2: HPP, 3: Pelunasan
  int _chipFilterIndex = 0; // 0: Semua, 1: Belum Lunas, 2: Lunas, 3: Belanja
  bool _showSearchBar = false;
  final TextEditingController _searchCtrl = TextEditingController();

  int totalUangMasuk = 0;
  int totalPiutang = 0;
  int totalPengeluaran = 0;
  int totalKg = 0;

  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatSingkat(int nominal) {
    final absVal = nominal.abs();
    final sign = nominal < 0 ? '-' : '';
    if (absVal >= 1000000) {
      return '${sign}Rp ${(absVal / 1000000).toStringAsFixed(1)}jt';
    }
    if (absVal >= 1000) {
      return '${sign}Rp ${(absVal / 1000).toStringAsFixed(0)}rb';
    }
    return currencyFormatter.format(nominal);
  }

  Future<void> _refreshData() async {
    final pesanan = await DatabaseHelper.instance.getPesanan();
    final pengeluaran = await DatabaseHelper.instance.getPengeluaran();

    int masuk = 0;
    int piutang = 0;
    int keluar = 0;
    int sumKg = 0;

    for (var item in pesanan) {
      int total = (item['total'] as int?) ?? 0;
      int dp = (item['dp'] as int?) ?? 0;
      int qty = (item['qty'] as int?) ?? 0;
      masuk += dp;
      sumKg += qty;
      if (total > dp) {
        piutang += (total - dp);
      }
    }

    for (var item in pengeluaran) {
      keluar += ((item['nominal'] as int?) ?? 0);
    }

    if (mounted) {
      setState(() {
        _listPesanan = pesanan;
        _listPengeluaran = pengeluaran;
        totalUangMasuk = masuk;
        totalPiutang = piutang;
        totalPengeluaran = keluar;
        totalKg = sumKg;
      });
    }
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

  void _showSettingsSheet() {
    TemaBackground pilihanSementara = widget.temaAktif;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.temaConfig.cardBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasCustomBg = widget.pathGambarBackground != null &&
                File(widget.pathGambarBackground!).existsSync();

            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const Text(
                      'Pengaturan Tema & Background',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: widget.temaConfig.scaffoldBgColor,
                        border:
                            Border.all(color: widget.temaConfig.borderColor),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Gambar Background dari Galeri HP',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasCustomBg
                                ? 'Gambar galeri aktif & tersimpan otomatis'
                                : 'Memakai latar bersih sesuai tema',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.temaConfig.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pilihGambarDariGaleri(setModalState),
                                  icon: const Icon(Icons.photo_library_outlined,
                                      size: 18),
                                  label: const Text('Pilih Galeri'),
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
                                      color: Colors.red, size: 18),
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
                    ...TemaBackground.values.map((tema) {
                      final itemConfig = TemaConfig.dariPilihan(tema);
                      return RadioListTile<TemaBackground>(
                        value: tema,
                        groupValue: pilihanSementara,
                        activeColor: widget.temaConfig.primaryColor,
                        title: Text(itemConfig.judul,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text(itemConfig.deskripsi,
                            style: const TextStyle(fontSize: 11.5)),
                        secondary: CircleAvatar(
                          radius: 12,
                          backgroundColor: itemConfig.primaryColor,
                        ),
                        onChanged: (nilai) {
                          if (nilai != null) {
                            setModalState(() => pilihanSementara = nilai);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Hapus Order'),
        content: Text(
            'Hapus order atas nama "${item['pelanggan']}" (${item['qty']} plastik(kg))?'),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  border: pw.Border.all(color: PdfColors.grey300, width: 1),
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
                            color: PdfColors.grey900,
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
                            color: PdfColors.grey900,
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

  void _openCreateOrderScreen({Map<String, dynamic>? existingItem}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => CreateNewOrderScreen(
          temaConfig: widget.temaConfig,
          existingItem: existingItem,
          onSaved: _refreshData,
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
      backgroundColor: widget.temaConfig.scaffoldBgColor,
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
              isEditing ? 'Edit Belanja Bahan' : 'Catat Belanja Bahan',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ketCtrl,
              decoration: InputDecoration(
                labelText: 'Keterangan (Tinta, Plastik, Screen)',
                filled: true,
                fillColor: widget.temaConfig.cardBgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nominal (Rp)',
                filled: true,
                fillColor: widget.temaConfig.cardBgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.temaConfig.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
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
              child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Belanja'),
            ),
          ],
        ),
      ),
    );
  }

  void _syncTopTabFromNav(int idx) {
    setState(() {
      _navIndex = idx;
      _topSubTab = idx;
    });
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
            Container(color: cfg.scaffoldBgColor.withOpacity(0.84)),
          ],
          SafeArea(
            child: Column(
              children: [
                _buildHeaderAndTopTabs(cfg, hasCustomBg),
                Expanded(
                  child: _buildActiveBody(cfg, kasBersih, hasCustomBg),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cfg.scaffoldBgColor.withOpacity(hasCustomBg ? 0.94 : 1),
          border: Border(
            top: BorderSide(color: cfg.borderColor, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: _syncTopTabFromNav,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: cfg.primaryColor,
          unselectedItemColor: cfg.textSecondaryColor.withOpacity(0.65),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 24),
              activeIcon: Icon(Icons.home_rounded, size: 25),
              label: 'Overview',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined, size: 22),
              activeIcon: Icon(Icons.calendar_month_rounded, size: 23),
              label: 'Order',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.leaderboard_outlined, size: 24),
              activeIcon: Icon(Icons.leaderboard_rounded, size: 25),
              label: 'HPP',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded, size: 24),
              activeIcon: Icon(Icons.person_rounded, size: 25),
              label: 'Pelunasan',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderAndTopTabs(TemaConfig cfg, bool hasCustomBg) {
    final tabLabels = ['Overview', 'Orders', 'HPP', 'Pelunasan'];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      color: cfg.scaffoldBgColor.withOpacity(hasCustomBg ? 0.9 : 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (_topSubTab != 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => _syncTopTabFromNav(0),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: cfg.cardBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.chevron_left_rounded,
                              color: cfg.textPrimaryColor),
                        ),
                      ),
                    ),
                  Text(
                    'nfy STUDIO',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: cfg.textPrimaryColor,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Cari Data',
                    icon: Icon(
                      _showSearchBar ? Icons.close_rounded : Icons.search_rounded,
                      color: cfg.textPrimaryColor,
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() {
                        _showSearchBar = !_showSearchBar;
                        if (!_showSearchBar) _searchCtrl.clear();
                      });
                    },
                  ),
                  InkWell(
                    onTap: _showSettingsSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: cfg.cardBgColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: cfg.borderColor),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 19,
                        color: cfg.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_showSearchBar) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama pelanggan, sablon, atau bahan...',
                isDense: true,
                prefixIcon: Icon(Icons.search_rounded,
                    size: 19, color: cfg.textSecondaryColor),
                filled: true,
                fillColor: cfg.cardBgColor,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: List.generate(tabLabels.length, (idx) {
              final active = _topSubTab == idx;
              return Expanded(
                child: InkWell(
                  onTap: () => _syncTopTabFromNav(idx),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          tabLabels[idx],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active
                                ? cfg.textPrimaryColor
                                : cfg.textSecondaryColor,
                          ),
                        ),
                      ),
                      Container(
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: active ? cfg.primaryColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          Divider(height: 1, thickness: 1, color: cfg.borderColor),
        ],
      ),
    );
  }

  Widget _buildActiveBody(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    switch (_topSubTab) {
      case 1:
        return _buildOrdersAndExpensesView(cfg, hasCustomBg);
      case 2:
        return _KalkulatorHppView(
          temaConfig: cfg,
          currencyFormatter: currencyFormatter,
          hasCustomBg: hasCustomBg,
        );
      case 3:
        return _buildPelunasanView(cfg, kasBersih, hasCustomBg);
      case 0:
      default:
        return _buildOverviewScreen(cfg, kasBersih, hasCustomBg);
    }
  }

  Widget _buildOverviewScreen(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final chips = ['Semua', 'Belum Lunas', 'Lunas', 'Belanja'];
    final query = _searchCtrl.text.trim().toLowerCase();

    final filteredOrders = _listPesanan.where((item) {
      final nama = (item['pelanggan'] ?? '').toString().toLowerCase();
      final detail = (item['detail'] ?? '').toString().toLowerCase();
      final matchQuery =
          query.isEmpty || nama.contains(query) || detail.contains(query);
      if (!matchQuery) return false;

      int sisa = ((item['total'] as int?) ?? 0) - ((item['dp'] as int?) ?? 0);
      if (_chipFilterIndex == 1) return sisa > 0;
      if (_chipFilterIndex == 2) return sisa <= 0;
      return true;
    }).toList();

    final filteredExpenses = _listPengeluaran.where((item) {
      final ket = (item['keterangan'] ?? '').toString().toLowerCase();
      return query.isEmpty || ket.contains(query);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horizontal filter chips ala gambar referensi
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final selected = _chipFilterIndex == idx;
                return InkWell(
                  onTap: () => setState(() => _chipFilterIndex = idx),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? cfg.primaryColor : cfg.cardBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      chips[idx],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : cfg.textPrimaryColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Subheader + aksi cepat ala "This week ..."
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ringkasan Kas',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: cfg.textPrimaryColor,
                ),
              ),
              Row(
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _showFormPengeluaranDialog(),
                    child: Text(
                      '+ Belanja',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cfg.textSecondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cfg.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () => _openCreateOrderScreen(),
                    child: const Text(
                      '+ Order',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3 Kartu Metrik Berdampingan ala "Distance / Time / Elevation"
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  cfg: cfg,
                  label: 'Kas Bersih',
                  value: _formatSingkat(kasBersih),
                  onTap: () => _syncTopTabFromNav(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBox(
                  cfg: cfg,
                  label: 'Piutang',
                  value: _formatSingkat(totalPiutang),
                  onTap: () => _syncTopTabFromNav(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBox(
                  cfg: cfg,
                  label: 'Total Kg',
                  value: '$totalKg kg',
                  onTap: () => _syncTopTabFromNav(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Kartu Grafik Tren ala gambar tengah
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: BoxDecoration(
              color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cfg.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tren Nilai Order',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: cfg.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _formatSingkat(totalUangMasuk),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TrendLineChartPainter(
                      values: _extractChartSeries(),
                      lineColor: cfg.primaryColor,
                      pointFillColor: cfg.scaffoldBgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'AWAL',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: cfg.textSecondaryColor),
                    ),
                    Text(
                      'TERBARU',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: cfg.textSecondaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Header daftar bawah ala "Goals ... See all >"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _chipFilterIndex == 3 ? 'Belanja Bahan' : 'Order Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: cfg.textPrimaryColor,
                ),
              ),
              InkWell(
                onTap: () => _syncTopTabFromNav(1),
                child: Row(
                  children: [
                    Text(
                      'See all',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: cfg.textSecondaryColor,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 18, color: cfg.textSecondaryColor),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (_chipFilterIndex == 3)
            ..._buildExpenseRows(filteredExpenses, cfg, hasCustomBg)
          else
            ..._buildOrderRows(filteredOrders, cfg, hasCustomBg),
        ],
      ),
    );
  }

  List<double> _extractChartSeries() {
    if (_listPesanan.isEmpty) {
      return [1, 3, 2, 4, 3, 5];
    }
    final recent = _listPesanan.take(7).toList().reversed.toList();
    return recent
        .map((e) => ((e['total'] as int?) ?? 0).toDouble())
        .toList();
  }

  Widget _buildMetricBox({
    required TemaConfig cfg,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: cfg.cardBgColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: cfg.textSecondaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: cfg.textPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOrderRows(
      List<Map<String, dynamic>> orders, TemaConfig cfg, bool hasCustomBg) {
    if (orders.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cfg.cardBgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              'Belum ada data order. Tekan + Order untuk menambah.',
              style: TextStyle(fontSize: 12.5, color: cfg.textSecondaryColor),
            ),
          ),
        ),
      ];
    }

    return List.generate(orders.length, (i) {
      final item = orders[i];
      final int total = (item['total'] as int?) ?? 0;
      final int dp = (item['dp'] as int?) ?? 0;
      final int sisa = total > dp ? total - dp : 0;
      final bool isLunas =
          sisa <= 0 || (item['status']?.toString().toLowerCase() == 'lunas');

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Badge nomor / status ala ranking di gambar kanan
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isLunas ? cfg.primaryColor : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isLunas ? Colors.white : cfg.textPrimaryColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cfg.primaryColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.print_rounded,
                  size: 18, color: cfg.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['pelanggan']?.toString() ?? '-',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item['qty']} kg • ${item['tanggal'] ?? ''}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormatter.format(total),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                Text(
                  isLunas ? 'Lunas' : 'Kurang ${currencyFormatter.format(sisa)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isLunas ? Colors.green.shade700 : cfg.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded,
                  size: 18, color: cfg.textSecondaryColor),
              onSelected: (val) {
                if (val == 'pdf') _cetakNotaPdf(item);
                if (val == 'edit') _openCreateOrderScreen(existingItem: item);
                if (val == 'del') _konfirmasiHapusOrder(item);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'pdf', child: Text('Cetak Nota PDF')),
                PopupMenuItem(value: 'edit', child: Text('Edit Order')),
                PopupMenuItem(value: 'del', child: Text('Hapus Order')),
              ],
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _buildExpenseRows(
      List<Map<String, dynamic>> expenses, TemaConfig cfg, bool hasCustomBg) {
    if (expenses.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cfg.cardBgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              'Belum ada catatan belanja bahan.',
              style: TextStyle(fontSize: 12.5, color: cfg.textSecondaryColor),
            ),
          ),
        ),
      ];
    }

    return expenses.map((item) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: cfg.primaryColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_bag_rounded,
                  size: 18, color: cfg.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['keterangan']?.toString() ?? '-',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  Text(
                    item['tanggal']?.toString() ?? '',
                    style:
                        TextStyle(fontSize: 11.5, color: cfg.textSecondaryColor),
                  ),
                ],
              ),
            ),
            Text(
              currencyFormatter.format(item['nominal'] ?? 0),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: cfg.primaryColor,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () => _showFormPengeluaranDialog(existingItem: item),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 18, color: Colors.red),
              onPressed: () => _konfirmasiHapusPengeluaran(item),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildOrdersAndExpensesView(TemaConfig cfg, bool hasCustomBg) {
    final bool showExpenses = _chipFilterIndex == 3;
    final query = _searchCtrl.text.trim().toLowerCase();

    final visibleOrders = _listPesanan.where((item) {
      final nama = (item['pelanggan'] ?? '').toString().toLowerCase();
      final detail = (item['detail'] ?? '').toString().toLowerCase();
      return query.isEmpty || nama.contains(query) || detail.contains(query);
    }).toList();

    final visibleExpenses = _listPengeluaran.where((item) {
      final ket = (item['keterangan'] ?? '').toString().toLowerCase();
      return query.isEmpty || ket.contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Daftar Order'),
                  selected: !showExpenses,
                  selectedColor: cfg.primaryColor,
                  labelStyle: TextStyle(
                    color: !showExpenses ? Colors.white : cfg.textPrimaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _chipFilterIndex = 0),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Belanja Bahan'),
                  selected: showExpenses,
                  selectedColor: cfg.primaryColor,
                  labelStyle: TextStyle(
                    color: showExpenses ? Colors.white : cfg.textPrimaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _chipFilterIndex = 3),
                ),
              ],
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: cfg.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () => showExpenses
                  ? _showFormPengeluaranDialog()
                  : _openCreateOrderScreen(),
              icon: const Icon(Icons.add, size: 16),
              label: Text(
                showExpenses ? 'Belanja' : 'Order',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (showExpenses)
          ..._buildExpenseRows(visibleExpenses, cfg, hasCustomBg)
        else
          ..._buildOrderRows(visibleOrders, cfg, hasCustomBg),
      ],
    );
  }

  Widget _buildPelunasanView(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final belumLunas = _listPesanan
        .where(
            (item) => ((item['total'] as int?) ?? 0) > ((item['dp'] as int?) ?? 0))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cfg.cardBgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cfg.borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Piutang',
                      style: TextStyle(
                          fontSize: 12, color: cfg.textSecondaryColor)),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(totalPiutang),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: cfg.primaryColor,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Kas Bersih',
                      style: TextStyle(
                          fontSize: 12, color: cfg.textSecondaryColor)),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(kasBersih),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (belumLunas.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cfg.cardBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('Semua order sudah lunas.')),
          )
        else
          ...belumLunas.map((item) {
            final int total = (item['total'] as int?) ?? 0;
            final int dp = (item['dp'] as int?) ?? 0;
            final int sisa = total - dp;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.94 : 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['pelanggan']?.toString() ?? '-',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('Sisa: ${currencyFormatter.format(sisa)}',
                            style: TextStyle(
                                fontSize: 12, color: cfg.primaryColor)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cfg.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () async {
                      await DatabaseHelper.instance
                          .lunasiPesanan(item['id'] as int, total);
                      _refreshData();
                    },
                    child: const Text('Lunasi', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _TrendLineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color pointFillColor;

  _TrendLineChartPainter({
    required this.values,
    required this.lineColor,
    required this.pointFillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final maxVal = values.reduce(math.max);
    final minVal = values.reduce(math.min);
    final span = (maxVal - minVal) <= 0 ? 1.0 : (maxVal - minVal);

    const double padX = 12;
    const double padTop = 14;
    const double padBottom = 14;
    final drawW = math.max(1.0, size.width - padX * 2);
    final drawH = math.max(1.0, size.height - padTop - padBottom);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final dx = values.length == 1
          ? size.width / 2
          : padX + (i / (values.length - 1)) * drawW;
      final normalized = (values[i] - minVal) / span;
      final dy = padTop + (1.0 - normalized) * drawH;
      points.add(Offset(dx, dy));
    }

    // Area gradient di bawah garis
    final fillPath = Path()..moveTo(points.first.dx, size.height);
    for (final pt in points) {
      fillPath.lineTo(pt.dx, pt.dy);
    }
    fillPath
      ..lineTo(points.last.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.24),
          lineColor.withOpacity(0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, areaPaint);

    // Garis utama
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // Titik marker di setiap node
    for (final pt in points) {
      canvas.drawCircle(pt, 4.5, Paint()..color = pointFillColor);
      canvas.drawCircle(
        pt,
        4.5,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.pointFillColor != pointFillColor;
  }
}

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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kalkulator HPP Sablon',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: cfg.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cfg.cardBgColor.withOpacity(widget.hasCustomBg ? 0.94 : 1),
              borderRadius: BorderRadius.circular(18),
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
                          filled: true,
                          fillColor: cfg.scaffoldBgColor,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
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
                          filled: true,
                          fillColor: cfg.scaffoldBgColor,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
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
                          filled: true,
                          fillColor: cfg.scaffoldBgColor,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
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
                          filled: true,
                          fillColor: cfg.scaffoldBgColor,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none),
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
                    filled: true,
                    fillColor: cfg.scaffoldBgColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cfg.cardBgColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cfg.primaryColor.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HPP per plastik(kg): ${widget.currencyFormatter.format(hppPerKg)}',
                  style: TextStyle(
                    color: cfg.textPrimaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saran Harga Jual / plastik(kg): ${widget.currencyFormatter.format(saranHargaJual)}',
                  style: TextStyle(
                    color: cfg.primaryColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CreateNewOrderScreen extends StatefulWidget {
  final TemaConfig temaConfig;
  final Map<String, dynamic>? existingItem;
  final VoidCallback onSaved;

  const CreateNewOrderScreen({
    super.key,
    required this.temaConfig,
    this.existingItem,
    required this.onSaved,
  });

  @override
  State<CreateNewOrderScreen> createState() => _CreateNewOrderScreenState();
}

class _CreateNewOrderScreenState extends State<CreateNewOrderScreen> {
  late TextEditingController _pelangganCtrl;
  late TextEditingController _detailCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _hargaCtrl;
  late TextEditingController _dpCtrl;
  late String _tanggalOrder;

  final List<String> _kategoriChips = [
    'Plastik HD',
    'Plastik PE',
    'Plastik PP',
    'Plastik OPP',
    'Paper Bag',
    'Cup Sablon',
  ];
  String _selectedCategory = 'Plastik HD';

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
        DateFormat('EEEE, d MMM yyyy').format(DateTime.now());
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
        ? _selectedCategory
        : '${_detailCtrl.text.trim()} ($_selectedCategory)';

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
      backgroundColor: cfg.scaffoldBgColor,
      appBar: AppBar(
        backgroundColor: cfg.scaffoldBgColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.chevron_left_rounded, color: cfg.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Order' : 'New Order',
          style: TextStyle(
            color: cfg.textPrimaryColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.check_rounded, color: cfg.primaryColor),
            onPressed: _simpanOrder,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tanggal: $_tanggalOrder',
              style: TextStyle(fontSize: 12, color: cfg.textSecondaryColor),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _pelangganCtrl,
              decoration: InputDecoration(
                labelText: 'Nama Pelanggan / Toko',
                filled: true,
                fillColor: cfg.cardBgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'plastik(kg)',
                      filled: true,
                      fillColor: cfg.cardBgColor,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _hargaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Harga / plastik(kg)',
                      filled: true,
                      fillColor: cfg.cardBgColor,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dpCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'DP / Uang Muka (Rp)',
                filled: true,
                fillColor: cfg.cardBgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detailCtrl,
              decoration: InputDecoration(
                labelText: 'Deskripsi (Ukuran & Warna Tinta)',
                filled: true,
                fillColor: cfg.cardBgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Kategori Bahan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: cfg.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _kategoriChips.map((kat) {
                final selected = _selectedCategory == kat;
                return InkWell(
                  onTap: () => setState(() => _selectedCategory = kat),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? cfg.primaryColor : cfg.cardBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kat,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : cfg.textPrimaryColor,
                      ),
                    ),
                  ),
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
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
