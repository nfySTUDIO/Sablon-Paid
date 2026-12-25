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
  biruModern,
  unguGelap,
  unguModern,
  pinkSoft,
  hijauMint,
}

class TemaConfig {
  final String judul;
  final String deskripsi;
  final Brightness brightness;
  final Color primaryColor;
  final Color secondaryGradientColor;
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
    required this.scaffoldBgColor,
    required this.surfaceSoftColor,
    required this.cardBgColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
  });

  static TemaConfig dariPilihan(TemaBackground pilihan) {
    switch (pilihan) {
      case TemaBackground.biruModern:
        return const TemaConfig(
          judul: 'Biru Modern (Default)',
          deskripsi: 'Header biru royal, kartu putih bersih & aksen teal segar',
          brightness: Brightness.light,
          primaryColor: Color(0xFF0A4D92),
          secondaryGradientColor: Color(0xFF1F87C9),
          scaffoldBgColor: Color(0xFFF3F6FA),
          surfaceSoftColor: Color(0xFFE7EFF7),
          cardBgColor: Color(0xFFFFFFFF),
          textPrimaryColor: Color(0xFF142238),
          textSecondaryColor: Color(0xFF6B7B90),
          borderColor: Color(0xFFE1E8F0),
        );
      case TemaBackground.unguGelap:
        return const TemaConfig(
          judul: 'Ungu Gelap',
          deskripsi: 'Latar belakang gelap dengan aksen ungu modern',
          brightness: Brightness.dark,
          primaryColor: Color(0xFF8C6EFF),
          secondaryGradientColor: Color(0xFF5A3EC8),
          scaffoldBgColor: Color(0xFF120B1E),
          surfaceSoftColor: Color(0xFF211636),
          cardBgColor: Color(0xFF1C122E),
          textPrimaryColor: Color(0xFFF5F0FF),
          textSecondaryColor: Color(0xFFB4A4D4),
          borderColor: Color(0xFF342352),
        );
      case TemaBackground.unguModern:
        return const TemaConfig(
          judul: 'Ungu Modern',
          deskripsi: 'Latar putih bersih dengan aksen ungu violet modern',
          brightness: Brightness.light,
          primaryColor: Color(0xFF563EE8),
          secondaryGradientColor: Color(0xFF816BFF),
          scaffoldBgColor: Color(0xFFF7F6FC),
          surfaceSoftColor: Color(0xFFEDEAFE),
          cardBgColor: Color(0xFFFFFFFF),
          textPrimaryColor: Color(0xFF1A1C2E),
          textSecondaryColor: Color(0xFF7B7F98),
          borderColor: Color(0xFFE6E4F2),
        );
      case TemaBackground.pinkSoft:
        return const TemaConfig(
          judul: 'Pink Soft',
          deskripsi: 'Tampilan bersih dengan aksen pink lembut',
          brightness: Brightness.light,
          primaryColor: Color(0xFFD85C84),
          secondaryGradientColor: Color(0xFFF291B0),
          scaffoldBgColor: Color(0xFFFFF7FA),
          surfaceSoftColor: Color(0xFFFFEBF2),
          cardBgColor: Color(0xFFFFFFFF),
          textPrimaryColor: Color(0xFF2B2024),
          textSecondaryColor: Color(0xFF7E6A72),
          borderColor: Color(0xFFF3D5DF),
        );
      case TemaBackground.hijauMint:
        return const TemaConfig(
          judul: 'Hijau Mint',
          deskripsi: 'Nuansa hijau segar dan bersih',
          brightness: Brightness.light,
          primaryColor: Color(0xFF00796B),
          secondaryGradientColor: Color(0xFF26A69A),
          scaffoldBgColor: Color(0xFFF2F8F6),
          surfaceSoftColor: Color(0xFFE0F2F1),
          cardBgColor: Color(0xFFFFFFFF),
          textPrimaryColor: Color(0xFF102A27),
          textSecondaryColor: Color(0xFF4A6B66),
          borderColor: Color(0xFFCCE3DF),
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
  TemaBackground _temaAktif = TemaBackground.biruModern;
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

    TemaBackground temaDimuat = TemaBackground.biruModern;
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
      title: 'nfy STUDIO Gemini github - Kas & Sablon Order',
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
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cfg.primaryColor, cfg.secondaryGradientColor],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white30),
                ),
                child: const Icon(
                  Icons.print_rounded,
                  size: 46,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'nfy STUDIO',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kas & Sablon Order',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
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

  int _navIndex = 0; // 0: Dashboard, 1: Detail Kas & Bahan, 2: Order, 3: Pelunasan/HPP
  int totalUangMasuk = 0;
  int totalPiutang = 0;
  int totalPengeluaran = 0;
  int totalOmzet = 0;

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
    int omzet = 0;

    for (var item in pesanan) {
      int total = (item['total'] as int?) ?? 0;
      int dp = (item['dp'] as int?) ?? 0;
      omzet += total;
      masuk += dp;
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
        totalOmzet = omzet;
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                        color: widget.temaConfig.surfaceSoftColor,
                        borderRadius: BorderRadius.circular(16),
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
                    const SizedBox(height: 12),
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
                  color: PdfColors.blue50,
                  border: pw.Border.all(color: PdfColors.blue200, width: 1),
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
                            color: PdfColors.blue900,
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
                            color: PdfColors.blue800,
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

  void _openOrderDetailScreen(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => OrderDetailScreen(
          temaConfig: widget.temaConfig,
          item: item,
          currencyFormatter: currencyFormatter,
          onCetakPdf: () => _cetakNotaPdf(item),
          onLunasi: () async {
            await DatabaseHelper.instance.lunasiPesanan(
                item['id'] as int, (item['total'] as int?) ?? 0);
            await _refreshData();
            if (mounted) Navigator.pop(ctx);
          },
          onEdit: () {
            Navigator.pop(ctx);
            _openCreateOrderScreen(existingItem: item);
          },
          onDelete: () async {
            await DatabaseHelper.instance.deletePesanan(item['id'] as int);
            await _refreshData();
            if (mounted) Navigator.pop(ctx);
          },
        ),
      ),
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
      backgroundColor: widget.temaConfig.cardBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
              isEditing ? 'Edit Belanja Bahan' : 'Input Belanja Bahan',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ketCtrl,
              decoration: InputDecoration(
                labelText: 'Keterangan (Tinta, Plastik HD, Screen)',
                filled: true,
                fillColor: widget.temaConfig.surfaceSoftColor,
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
                fillColor: widget.temaConfig.surfaceSoftColor,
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
              child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan Belanja'),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, double> _hitungDistribusiPlastik() {
    final counts = <String, double>{
      'Plastik HD': 0,
      'Plastik PE': 0,
      'Plastik PP': 0,
      'Paper Bag': 0,
    };

    for (var item in _listPesanan) {
      final detail = (item['detail'] ?? '').toString().toLowerCase();
      final qty = ((item['qty'] as int?) ?? 0).toDouble();
      if (detail.contains('pe')) {
        counts['Plastik PE'] = counts['Plastik PE']! + qty;
      } else if (detail.contains('pp')) {
        counts['Plastik PP'] = counts['Plastik PP']! + qty;
      } else if (detail.contains('paper') || detail.contains('cup')) {
        counts['Paper Bag'] = counts['Paper Bag']! + qty;
      } else {
        counts['Plastik HD'] = counts['Plastik HD']! + qty;
      }
    }

    final total = counts.values.fold(0.0, (a, b) => a + b);
    if (total <= 0) {
      return {
        'Plastik HD': 42,
        'Plastik PE': 25,
        'Plastik PP': 18,
        'Paper Bag': 15,
      };
    }

    return counts.map((k, v) => MapEntry(k, (v / total) * 100));
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.temaConfig;
    final int kasBersih = totalUangMasuk - totalPengeluaran;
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
            child: _buildScreenBody(cfg, kasBersih, hasCustomBg),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cfg.cardBgColor,
          border: Border(top: BorderSide(color: cfg.borderColor, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (idx) => setState(() => _navIndex = idx),
          type: BottomNavigationBarType.fixed,
          backgroundColor: cfg.cardBgColor,
          selectedItemColor: cfg.primaryColor,
          unselectedItemColor: cfg.textSecondaryColor.withOpacity(0.7),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.credit_card_outlined),
              activeIcon: Icon(Icons.credit_card_rounded),
              label: 'Kas & Bahan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag_rounded),
              label: 'Order',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate_outlined),
              activeIcon: Icon(Icons.calculate_rounded),
              label: 'HPP',
            ),
          ],
        ),
      ),
      floatingActionButton: _navIndex == 0 || _navIndex == 2
          ? FloatingActionButton.extended(
              backgroundColor: cfg.primaryColor,
              foregroundColor: Colors.white,
              onPressed: () => _openCreateOrderScreen(),
              icon: const Icon(Icons.add),
              label: const Text('Order'),
            )
          : null,
    );
  }

  Widget _buildScreenBody(TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    switch (_navIndex) {
      case 1:
        return _buildDetailKasDanBahanScreen(cfg, kasBersih, hasCustomBg);
      case 2:
        return _buildOrderListScreen(cfg, hasCustomBg);
      case 3:
        return _KalkulatorHppView(
          temaConfig: cfg,
          currencyFormatter: currencyFormatter,
          hasCustomBg: hasCustomBg,
        );
      case 0:
      default:
        return _buildDashboardScreen1(cfg, kasBersih, hasCustomBg);
    }
  }

  // SCREEN 1: Header biru royal + Kartu Donut Chart & Area Line Chart + Order Terbaru
  Widget _buildDashboardScreen1(
      TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final distribusi = _hitungDistribusiPlastik();
    final donutColors = [
      const Color(0xFF28B5A0), // Teal - Plastik HD
      const Color(0xFFEA4C89), // Pink - Plastik PE
      const Color(0xFFFFA157), // Orange - Plastik PP
      const Color(0xFF3A82F6), // Blue - Paper Bag
    ];

    final recentOrders = _listPesanan.take(5).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Biru Gradient
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cfg.primaryColor, cfg.secondaryGradientColor],
              ),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'nfy STUDIO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Kas & Sablon Order',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Detail Kas & Bahan',
                      icon: const Icon(Icons.trending_up_rounded,
                          color: Colors.white),
                      onPressed: () => setState(() => _navIndex = 1),
                    ),
                    IconButton(
                      tooltip: 'Tema & Background',
                      icon:
                          const Icon(Icons.tune_rounded, color: Colors.white),
                      onPressed: _showSettingsSheet,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Kartu Utama Donut Chart & Grafik Tren
          Transform.translate(
            offset: const Offset(0, -18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.96 : 1),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'BULAN INI: ${currencyFormatter.format(totalOmzet)}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: cfg.textPrimaryColor,
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            color: cfg.textSecondaryColor),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        SizedBox(
                          width: 132,
                          height: 132,
                          child: CustomPaint(
                            painter: _DonutChartPainter(
                              values: distribusi.values.toList(),
                              colors: donutColors,
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jenis Plastik',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: cfg.textPrimaryColor,
                                ),
                              ),
                              Text(
                                'Top Categories',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cfg.textSecondaryColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...List.generate(distribusi.length, (i) {
                                final key = distribusi.keys.elementAt(i);
                                final pct = distribusi.values.elementAt(i);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: donutColors[i],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          key,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: cfg.textPrimaryColor,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${pct.round()}%',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: cfg.textSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 68,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _SmoothAreaChartPainter(
                          values: _extractChartSeries(),
                          lineColor: const Color(0xFF28B5A0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                          .map((d) => Text(
                                d,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: cfg.textSecondaryColor,
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Daftar Order Terbaru
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.96 : 1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cfg.borderColor),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order Terbaru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: cfg.textPrimaryColor,
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _navIndex = 2),
                        child: Text(
                          'SEE ALL',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cfg.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (recentOrders.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        'Belum ada order. Tekan + Order untuk mencatat.',
                        style: TextStyle(
                            fontSize: 12.5, color: cfg.textSecondaryColor),
                      ),
                    )
                  else
                    ...recentOrders.map((item) => _buildCompactOrderRow(item, cfg)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SCREEN 2: Detail Kas & Bahan (Kartu Saldo Carousel + Tabel Transaksi + Menu Aksi)
  Widget _buildDetailKasDanBahanScreen(
      TemaConfig cfg, int kasBersih, bool hasCustomBg) {
    final gabungan = <Map<String, dynamic>>[];

    for (var o in _listPesanan.take(4)) {
      gabungan.add({
        'tgl': (o['tanggal'] ?? '').toString(),
        'vendor': (o['pelanggan'] ?? '-').toString(),
        'qty': '${o['qty']} kg',
        'amount': currencyFormatter.format(o['total'] ?? 0),
        'isExpense': false,
      });
    }
    for (var e in _listPengeluaran.take(4)) {
      gabungan.add({
        'tgl': (e['tanggal'] ?? '').toString(),
        'vendor': (e['keterangan'] ?? '-').toString(),
        'qty': '-',
        'amount': currencyFormatter.format(e['nominal'] ?? 0),
        'isExpense': true,
      });
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: cfg.textPrimaryColor),
              onPressed: () => setState(() => _navIndex = 0),
            ),
            Text(
              'Detail Kas & Bahan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: cfg.textPrimaryColor,
              ),
            ),
            IconButton(
              icon: Icon(Icons.add_circle_outline_rounded,
                  color: cfg.primaryColor),
              onPressed: () => _showFormPengeluaranDialog(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 148,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildVirtualSaldoCard(
                title: 'nfy STUDIO - Saldo Kas',
                amount: currencyFormatter.format(kasBersih),
                subtitle: 'Masuk: ${currencyFormatter.format(totalUangMasuk)}',
                colors: const [Color(0xFF1F8AC0), Color(0xFF28B5A0)],
              ),
              const SizedBox(width: 12),
              _buildVirtualSaldoCard(
                title: 'Total Piutang Order',
                amount: currencyFormatter.format(totalPiutang),
                subtitle: 'Belum lunas dari pelanggan',
                colors: const [Color(0xFF6B5CE7), Color(0xFF9C72F5)],
              ),
              const SizedBox(width: 12),
              _buildVirtualSaldoCard(
                title: 'Belanja Bahan',
                amount: currencyFormatter.format(totalPengeluaran),
                subtitle: 'Tinta, plastik & screen',
                colors: const [Color(0xFFE0527E), Color(0xFFFF8A65)],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.96 : 1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cfg.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent Orders & Belanja',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: cfg.primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text('Date',
                        style: TextStyle(
                            fontSize: 11.5, color: cfg.textSecondaryColor)),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text('Vendor',
                        style: TextStyle(
                            fontSize: 11.5, color: cfg.textSecondaryColor)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('Qty',
                        style: TextStyle(
                            fontSize: 11.5, color: cfg.textSecondaryColor)),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text('Amount',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            fontSize: 11.5, color: cfg.textSecondaryColor)),
                  ),
                ],
              ),
              const Divider(height: 16),
              if (gabungan.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text('Belum ada transaksi.',
                        style: TextStyle(
                            fontSize: 12.5, color: cfg.textSecondaryColor)),
                  ),
                )
              else
                ...gabungan.take(5).map((row) {
                  final bool isExp = row['isExpense'] == true;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            row['tgl'].toString().split(',').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11.5, color: cfg.textSecondaryColor),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            row['vendor'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: cfg.textPrimaryColor),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            row['qty'].toString(),
                            style: TextStyle(
                                fontSize: 12, color: cfg.textSecondaryColor),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            row['amount'].toString(),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isExp
                                  ? Colors.red.shade600
                                  : cfg.textPrimaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _navIndex = 2),
                  child: Text('MORE >',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: cfg.primaryColor)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildActionTile(
          cfg: cfg,
          icon: Icons.shopping_basket_outlined,
          label: 'Input Belanja Bahan',
          onTap: () => _showFormPengeluaranDialog(),
        ),
        _buildActionTile(
          cfg: cfg,
          icon: Icons.calculate_outlined,
          label: 'Kalkulator HPP',
          onTap: () => setState(() => _navIndex = 3),
        ),
        _buildActionTile(
          cfg: cfg,
          icon: Icons.receipt_long_outlined,
          label: 'Lihat Semua Order & Nota',
          onTap: () => setState(() => _navIndex = 2),
        ),
        _buildActionTile(
          cfg: cfg,
          icon: Icons.palette_outlined,
          label: 'Tema & Background Galeri',
          onTap: _showSettingsSheet,
        ),
      ],
    );
  }

  Widget _buildVirtualSaldoCard({
    required String title,
    required String amount,
    required String subtitle,
    required List<Color> colors,
  }) {
    return Container(
      width: 248,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const Icon(Icons.contactless_rounded,
                  color: Colors.white70, size: 22),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required TemaConfig cfg,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cfg.cardBgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cfg.borderColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: cfg.primaryColor, size: 22),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: cfg.textPrimaryColor,
          ),
        ),
        trailing:
            Icon(Icons.chevron_right_rounded, color: cfg.textSecondaryColor),
        onTap: onTap,
      ),
    );
  }

  Widget _buildOrderListScreen(TemaConfig cfg, bool hasCustomBg) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: [
        Text(
          'Semua Order Sablon',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: cfg.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 12),
        if (_listPesanan.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cfg.cardBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: Text('Belum ada order tersimpan.')),
          )
        else
          ..._listPesanan.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cfg.cardBgColor.withOpacity(hasCustomBg ? 0.96 : 1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cfg.borderColor),
                ),
                child: _buildCompactOrderRow(item, cfg),
              )),
      ],
    );
  }

  Widget _buildCompactOrderRow(Map<String, dynamic> item, TemaConfig cfg) {
    final int total = (item['total'] as int?) ?? 0;
    final int dp = (item['dp'] as int?) ?? 0;
    final int sisa = total > dp ? total - dp : 0;
    final bool isLunas =
        sisa <= 0 || (item['status']?.toString().toLowerCase() == 'lunas');

    return InkWell(
      onTap: () => _openOrderDetailScreen(item),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: cfg.primaryColor.withOpacity(0.12),
              child: Icon(Icons.print_rounded,
                  size: 18, color: cfg.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['pelanggan']} • ${item['qty']} kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currencyFormatter.format(total),
                    style: TextStyle(
                      fontSize: 12,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isLunas)
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF28B5A0), size: 20)
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'DP',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<double> _extractChartSeries() {
    if (_listPesanan.isEmpty) {
      return [2, 5, 4, 3, 4.5, 3.8, 6];
    }
    final recent = _listPesanan.take(7).toList().reversed.toList();
    return recent
        .map((e) => ((e['total'] as int?) ?? 0).toDouble())
        .toList();
  }
}

// SCREEN 3: Detail Nota Order (ikon besar di tengah, nominal besar, tabel info, tombol Cetak PDF & Pelunasan)
class OrderDetailScreen extends StatelessWidget {
  final TemaConfig temaConfig;
  final Map<String, dynamic> item;
  final NumberFormat currencyFormatter;
  final VoidCallback onCetakPdf;
  final VoidCallback onLunasi;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const OrderDetailScreen({
    super.key,
    required this.temaConfig,
    required this.item,
    required this.currencyFormatter,
    required this.onCetakPdf,
    required this.onLunasi,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cfg = temaConfig;
    final int total = (item['total'] as int?) ?? 0;
    final int dp = (item['dp'] as int?) ?? 0;
    final int sisa = total > dp ? total - dp : 0;
    final bool isLunas =
        sisa <= 0 || (item['status']?.toString().toLowerCase() == 'lunas');

    return Scaffold(
      backgroundColor: cfg.scaffoldBgColor,
      appBar: AppBar(
        backgroundColor: cfg.scaffoldBgColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: cfg.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Nota Order',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: cfg.textPrimaryColor,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit_outlined, color: cfg.textPrimaryColor),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cfg.cardBgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cfg.borderColor),
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: cfg.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.shopping_cart_checkout_rounded,
                        size: 34, color: cfg.primaryColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    currencyFormatter.format(total),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: cfg.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['pelanggan']?.toString() ?? '-',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item['qty']} kg • ${item['detail'] ?? '-'}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _detailRow(cfg, 'Tanggal', item['tanggal']?.toString() ?? '-'),
                  const Divider(height: 20),
                  _detailRow(
                    cfg,
                    'Status',
                    isLunas
                        ? 'Lunas'
                        : 'Belum Lunas (DP ${currencyFormatter.format(dp)})',
                    valueColor: isLunas ? Colors.green.shade700 : Colors.orange.shade800,
                  ),
                  const Divider(height: 20),
                  _detailRow(
                    cfg,
                    'Sisa Tagihan',
                    currencyFormatter.format(sisa),
                    valueColor: sisa > 0 ? Colors.red.shade700 : Colors.green.shade700,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: cfg.cardBgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cfg.borderColor),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined,
                        color: cfg.primaryColor),
                    title: const Text('Cetak Nota PDF',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: onCetakPdf,
                  ),
                  if (!isLunas) ...[
                    Divider(height: 1, color: cfg.borderColor),
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline_rounded,
                          color: Color(0xFF28B5A0)),
                      title: const Text('Lunasi Tagihan Sekarang',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onLunasi,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(TemaConfig cfg, String label, String value,
      {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: cfg.textSecondaryColor),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor ?? cfg.textPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 22.0;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.04,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.values != values;
}

class _SmoothAreaChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;

  _SmoothAreaChartPainter({required this.values, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxVal = values.reduce(math.max);
    final minVal = values.reduce(math.min);
    final span = (maxVal - minVal) <= 0 ? 1.0 : (maxVal - minVal);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final dx = values.length == 1
          ? size.width / 2
          : (i / (values.length - 1)) * size.width;
      final normalized = (values[i] - minVal) / span;
      final dy = 8 + (1.0 - normalized) * (size.height - 16);
      points.add(Offset(dx, dy));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withOpacity(0.28),
            lineColor.withOpacity(0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SmoothAreaChartPainter oldDelegate) =>
      oldDelegate.values != values;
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
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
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
              color: cfg.cardBgColor.withOpacity(widget.hasCustomBg ? 0.96 : 1),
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
                          fillColor: cfg.surfaceSoftColor,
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
                          fillColor: cfg.surfaceSoftColor,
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
                          fillColor: cfg.surfaceSoftColor,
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
                          fillColor: cfg.surfaceSoftColor,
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
                    fillColor: cfg.surfaceSoftColor,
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
              gradient: LinearGradient(
                colors: [cfg.primaryColor, cfg.secondaryGradientColor],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HPP per plastik(kg): ${widget.currencyFormatter.format(hppPerKg)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saran Harga Jual / plastik(kg): ${widget.currencyFormatter.format(saranHargaJual)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16.5,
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
    'Paper Bag',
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
        backgroundColor: cfg.primaryColor,
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Order' : 'Order Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _simpanOrder,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              'Jenis Plastik',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: cfg.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _kategoriChips.map((kat) {
                final selected = _selectedCategory == kat;
                return ChoiceChip(
                  label: Text(kat),
                  selected: selected,
                  selectedColor: cfg.primaryColor,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : cfg.textPrimaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = kat),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cfg.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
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
