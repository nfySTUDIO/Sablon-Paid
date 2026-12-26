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
  metroDark,
  metroLight,
  metroCobalt,
  metroCrimson,
  metroEmerald,
}

class TemaConfig {
  final String judul;
  final String deskripsi;
  final Brightness brightness;
  final Color scaffoldBgColor;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  final Color accentColor;
  final Color tileBgNeutral;
  final Color borderColor;

  const TemaConfig({
    required this.judul,
    required this.deskripsi,
    required this.brightness,
    required this.scaffoldBgColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.accentColor,
    required this.tileBgNeutral,
    required this.borderColor,
  });

  static TemaConfig dariPilihan(TemaBackground pilihan) {
    switch (pilihan) {
      case TemaBackground.metroDark:
        return const TemaConfig(
          judul: 'Metro Dark (Default)',
          deskripsi: 'Latar hitam legam khas Windows Phone dengan tile kontras',
          brightness: Brightness.dark,
          scaffoldBgColor: Color(0xFF000000),
          textPrimaryColor: Color(0xFFFFFFFF),
          textSecondaryColor: Color(0xFFA0A0A0),
          accentColor: Color(0xFF0078D7), // Metro Blue
          tileBgNeutral: Color(0xFF1F1F1F),
          borderColor: Color(0xFF333333),
        );
      case TemaBackground.metroLight:
        return const TemaConfig(
          judul: 'Metro Light',
          deskripsi: 'Latar putih datar dengan tile warna-warni tajam',
          brightness: Brightness.light,
          scaffoldBgColor: Color(0xFFFFFFFF),
          textPrimaryColor: Color(0xFF000000),
          textSecondaryColor: Color(0xFF666666),
          accentColor: Color(0xFF0078D7),
          tileBgNeutral: Color(0xFFF0F0F0),
          borderColor: Color(0xFFD0D0D0),
        );
      case TemaBackground.metroCobalt:
        return const TemaConfig(
          judul: 'Metro Cobalt',
          deskripsi: 'Dominasi biru cobalt tegas di atas latar gelap',
          brightness: Brightness.dark,
          scaffoldBgColor: Color(0xFF060E1A),
          textPrimaryColor: Color(0xFFFFFFFF),
          textSecondaryColor: Color(0xFF8AA8C7),
          accentColor: Color(0xFF0050EF),
          tileBgNeutral: Color(0xFF102038),
          borderColor: Color(0xFF1E3A5F),
        );
      case TemaBackground.metroCrimson:
        return const TemaConfig(
          judul: 'Metro Crimson',
          deskripsi: 'Aksen merah crimson bold khas Metro UI',
          brightness: Brightness.dark,
          scaffoldBgColor: Color(0xFF0F0507),
          textPrimaryColor: Color(0xFFFFFFFF),
          textSecondaryColor: Color(0xFFC49BA2),
          accentColor: Color(0xFFA20025),
          tileBgNeutral: Color(0xFF211014),
          borderColor: Color(0xFF421E26),
        );
      case TemaBackground.metroEmerald:
        return const TemaConfig(
          judul: 'Metro Emerald',
          deskripsi: 'Aksen hijau emerald flat dan modern',
          brightness: Brightness.dark,
          scaffoldBgColor: Color(0xFF050F0B),
          textPrimaryColor: Color(0xFFFFFFFF),
          textSecondaryColor: Color(0xFF8BB8A6),
          accentColor: Color(0xFF008A00),
          tileBgNeutral: Color(0xFF11261E),
          borderColor: Color(0xFF1F4536),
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
  TemaBackground _temaAktif = TemaBackground.metroDark;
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

    TemaBackground temaDimuat = TemaBackground.metroDark;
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
      title: 'nfy STUDIO - Metro Pembukuan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: config.brightness,
        scaffoldBackgroundColor: config.scaffoldBgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: config.accentColor,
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
              onSelesai: _lanjutKeBeranda,
            ),
    );
  }
}

class SplashScreenPage extends StatefulWidget {
  final TemaConfig temaConfig;
  final VoidCallback onSelesai;

  const SplashScreenPage({
    super.key,
    required this.temaConfig,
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
      backgroundColor: cfg.accentColor,
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.print_sharp, size: 72, color: Colors.white),
            const SizedBox(height: 16),
            const Text(
              'nfy STUDIO Gemini github',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w200,
                color: Colors.white,
                letterSpacing: -1.2,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'kas & sablon order',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w300,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 48),
            const LinearProgressIndicator(
              color: Colors.white,
              backgroundColor: Colors.white24,
              minHeight: 3,
            ),
            const SizedBox(height: 18),
          ],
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

  int _pivotIndex = 0; // 0: start (tiles), 1: orders, 2: belanja, 3: hpp

  int totalUangMasuk = 0;
  int totalPiutang = 0;
  int totalPengeluaran = 0;
  int totalKg = 0;
  int totalOmzet = 0;

  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _refreshData();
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
    int omzet = 0;

    for (var item in pesanan) {
      int total = (item['total'] as int?) ?? 0;
      int dp = (item['dp'] as int?) ?? 0;
      int qty = (item['qty'] as int?) ?? 0;
      omzet += total;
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
          SnackBar(content: Text('Gagal mengambil gambar: $e')),
        );
      }
    }
  }

  void _showSettingsSheet() {
    TemaBackground pilihanSementara = widget.temaAktif;
    final cfg = widget.temaConfig;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cfg.scaffoldBgColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasCustomBg = widget.pathGambarBackground != null &&
                File(widget.pathGambarBackground!).existsSync();

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cfg.accentColor, width: 3)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'pengaturan tema',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w200,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cfg.tileBgNeutral,
                        border: Border.all(color: cfg.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'background galeri hp',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: cfg.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasCustomBg
                                ? 'Gambar galeri aktif & tersimpan permanen'
                                : 'Memakai latar warna solid Metro UI',
                            style: TextStyle(
                              fontSize: 12,
                              color: cfg.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.zero),
                                    side: BorderSide(color: cfg.accentColor),
                                  ),
                                  onPressed: () =>
                                      _pilihGambarDariGaleri(setModalState),
                                  child: Text('PILIH GALERI',
                                      style: TextStyle(
                                          color: cfg.textPrimaryColor)),
                                ),
                              ),
                              if (hasCustomBg) ...[
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.zero),
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                  onPressed: () {
                                    widget.onGambarBackgroundChanged(null);
                                    setModalState(() {});
                                  },
                                  child: const Text('HAPUS',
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
                        activeColor: itemConfig.accentColor,
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero),
                        title: Text(itemConfig.judul,
                            style: TextStyle(
                                color: cfg.textPrimaryColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 14)),
                        subtitle: Text(itemConfig.deskripsi,
                            style: TextStyle(
                                color: cfg.textSecondaryColor, fontSize: 11.5)),
                        secondary: Container(
                          width: 24,
                          height: 24,
                          color: itemConfig.accentColor,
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
                decoration: const pw.BoxDecoration(color: PdfColors.black),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('nfy STUDIO',
                            style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                        pw.Text('Jasa Sablon Plastik & Kemasan',
                            style: const pw.TextStyle(
                                fontSize: 9.5, color: PdfColors.grey300)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(noNota,
                            style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                        pw.Text('Tgl: $tanggal',
                            style: const pw.TextStyle(
                                fontSize: 9, color: PdfColors.grey300)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration:
                    pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black)),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Pelanggan:',
                            style: const pw.TextStyle(
                                fontSize: 9, color: PdfColors.grey700)),
                        pw.Text(pelanggan,
                            style: pw.TextStyle(
                                fontSize: 11.5, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.Text(
                      isLunas ? 'LUNAS' : 'BELUM LUNAS',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color:
                            isLunas ? PdfColors.green800 : PdfColors.orange800,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.black, width: 0.8),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.8),
                  1: const pw.FlexColumnWidth(1.1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.6),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _pdfCell('Deskripsi Sablon', isBold: true),
                      _pdfCell('Qty', align: pw.TextAlign.right, isBold: true),
                      _pdfCell('Harga/kg',
                          align: pw.TextAlign.right, isBold: true),
                      _pdfCell('Subtotal',
                          align: pw.TextAlign.right, isBold: true),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _pdfCell(detail),
                      _pdfCell('$qty kg', align: pw.TextAlign.right),
                      _pdfCell(currencyFormatter.format(hargaSatuan),
                          align: pw.TextAlign.right),
                      _pdfCell(currencyFormatter.format(total),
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
                    border: pw.Border.all(color: PdfColors.black),
                  ),
                  child: pw.Column(
                    children: [
                      _pdfSummaryRow(
                          'Total Tagihan', currencyFormatter.format(total),
                          isBold: true),
                      pw.SizedBox(height: 4),
                      _pdfSummaryRow(
                          'DP / Uang Muka', currencyFormatter.format(dp)),
                      pw.Divider(color: PdfColors.black, height: 10),
                      _pdfSummaryRow(
                        'Sisa Kekurangan',
                        sisa > 0
                            ? currencyFormatter.format(sisa)
                            : 'Rp 0 (LUNAS)',
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Penerima: ( _____________ )',
                      style: const pw.TextStyle(fontSize: 9.5)),
                  pw.Text('Hormat Kami: nfy STUDIO',
                      style: pw.TextStyle(
                          fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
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

  pw.Widget _pdfCell(String text,
      {pw.TextAlign align = pw.TextAlign.left, bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _pdfSummaryRow(String label, String value, {bool isBold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight:
                    isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight:
                    isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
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
    final cfg = widget.temaConfig;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cfg.scaffoldBgColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cfg.accentColor, width: 3)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? 'edit belanja bahan' : 'input belanja bahan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w200,
                color: cfg.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ketCtrl,
              style: TextStyle(color: cfg.textPrimaryColor),
              decoration: InputDecoration(
                labelText: 'Keterangan (Tinta, Plastik, Screen)',
                filled: true,
                fillColor: cfg.tileBgNeutral,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: cfg.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nominalCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: cfg.textPrimaryColor),
              decoration: InputDecoration(
                labelText: 'Nominal (Rp)',
                filled: true,
                fillColor: cfg.tileBgNeutral,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: cfg.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cfg.accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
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
              child: Text(isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN BELANJA'),
            ),
          ],
        ),
      ),
    );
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
            Container(
              color: cfg.scaffoldBgColor.withOpacity(0.76),
            ),
          ],
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header tipografi besar khas Metro / Windows Phone Pivot
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NFY STUDIO',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                              color: cfg.accentColor,
                            ),
                          ),
                          Text(
                            _pivotTitle(_pivotIndex),
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w200,
                              color: cfg.textPrimaryColor,
                              height: 1.05,
                              letterSpacing: -1.0,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Tambah Order',
                            icon: Icon(Icons.add_box_outlined,
                                color: cfg.textPrimaryColor, size: 26),
                            onPressed: () => _openCreateOrderScreen(),
                          ),
                          IconButton(
                            tooltip: 'Pengaturan Tema',
                            icon: Icon(Icons.settings_outlined,
                                color: cfg.textPrimaryColor, size: 24),
                            onPressed: _showSettingsSheet,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Metro Pivot Horizontal Text Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _buildPivotTab(cfg, 0, 'start'),
                      _buildPivotTab(cfg, 1, 'orders'),
                      _buildPivotTab(cfg, 2, 'belanja'),
                      _buildPivotTab(cfg, 3, 'hpp'),
                    ],
                  ),
                ),

                // Konten sesuai tab Pivot
                Expanded(
                  child: _buildPivotBody(cfg, kasBersih),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _pivotTitle(int idx) {
    switch (idx) {
      case 1:
        return 'orders';
      case 2:
        return 'belanja';
      case 3:
        return 'hpp';
      case 0:
      default:
        return 'dashboard';
    }
  }

  Widget _buildPivotTab(TemaConfig cfg, int idx, String label) {
    final active = _pivotIndex == idx;
    return GestureDetector(
      onTap: () => setState(() => _pivotIndex = idx),
      child: Padding(
        padding: const EdgeInsets.only(right: 22),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 21,
            fontWeight: active ? FontWeight.w400 : FontWeight.w200,
            color: active
                ? cfg.textPrimaryColor
                : cfg.textSecondaryColor.withOpacity(0.55),
          ),
        ),
      ),
    );
  }

  Widget _buildPivotBody(TemaConfig cfg, int kasBersih) {
    switch (_pivotIndex) {
      case 1:
        return _buildOrdersListMetro(cfg);
      case 2:
        return _buildBelanjaListMetro(cfg);
      case 3:
        return _KalkulatorHppMetro(
          temaConfig: cfg,
          currencyFormatter: currencyFormatter,
        );
      case 0:
      default:
        return _buildMetroStartTiles(cfg, kasBersih);
    }
  }

  // GRID LIVE TILES KHAS METRO UI (sudut tajam 0px, warna flat kontras)
  Widget _buildMetroStartTiles(TemaConfig cfg, int kasBersih) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Column(
        children: [
          // Wide Tile: Kas Bersih (Full Width)
          _MetroLiveTile(
            height: 118,
            color: const Color(0xFF0078D7), // Metro Blue
            icon: Icons.account_balance_wallet_outlined,
            title: 'KAS BERSIH',
            bigValue: currencyFormatter.format(kasBersih),
            subtitle: 'Uang masuk: ${_formatSingkat(totalUangMasuk)}',
            onTap: () => setState(() => _pivotIndex = 1),
          ),
          const SizedBox(height: 8),

          // Row 2: Piutang (Teal/Orange) + Total Kg (Emerald)
          Row(
            children: [
              Expanded(
                child: _MetroLiveTile(
                  height: 122,
                  color: const Color(0xFFD83B01), // Metro Orange/Rust
                  icon: Icons.hourglass_bottom_sharp,
                  title: 'PIUTANG ORDER',
                  bigValue: _formatSingkat(totalPiutang),
                  subtitle: 'Belum lunas',
                  onTap: () => setState(() => _pivotIndex = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetroLiveTile(
                  height: 122,
                  color: const Color(0xFF008A00), // Metro Emerald
                  icon: Icons.scale_sharp,
                  title: 'TOTAL PRODUKSI',
                  bigValue: '$totalKg kg',
                  subtitle: 'plastik(kg)',
                  onTap: () => setState(() => _pivotIndex = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 3: Belanja Bahan (Crimson) + Kalkulator HPP (Purple)
          Row(
            children: [
              Expanded(
                child: _MetroLiveTile(
                  height: 122,
                  color: const Color(0xFFA20025), // Metro Crimson
                  icon: Icons.shopping_cart_outlined,
                  title: 'BELANJA BAHAN',
                  bigValue: _formatSingkat(totalPengeluaran),
                  subtitle: '${_listPengeluaran.length} catatan',
                  onTap: () => setState(() => _pivotIndex = 2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetroLiveTile(
                  height: 122,
                  color: const Color(0xFF6A00FF), // Metro Indigo/Purple
                  icon: Icons.calculate_outlined,
                  title: 'KALKULATOR HPP',
                  bigValue: 'HPP',
                  subtitle: 'Hitung modal/kg',
                  onTap: () => setState(() => _pivotIndex = 3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 4: Action Tiles (Order Baru & Belanja Baru & Tema)
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _MetroLiveTile(
                  height: 92,
                  color: const Color(0xFF00ABA9), // Metro Teal
                  icon: Icons.add_sharp,
                  title: 'ORDER BARU',
                  bigValue: '+ Catat',
                  subtitle: 'Input nota sablon',
                  onTap: () => _openCreateOrderScreen(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetroLiveTile(
                  height: 92,
                  color: cfg.tileBgNeutral,
                  textColor: cfg.textPrimaryColor,
                  icon: Icons.palette_outlined,
                  title: 'TEMA',
                  bigValue: '',
                  subtitle: 'Ganti warna',
                  onTap: _showSettingsSheet,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Wide Summary Tile: Omzet
          _MetroLiveTile(
            height: 88,
            color: const Color(0xFF1BA1E2), // Metro Cyan
            icon: Icons.trending_up_sharp,
            title: 'TOTAL OMZET ORDER',
            bigValue: currencyFormatter.format(totalOmzet),
            subtitle: '${_listPesanan.length} total order tersimpan',
            onTap: () => setState(() => _pivotIndex = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersListMetro(TemaConfig cfg) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cfg.accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero),
                ),
                onPressed: () => _openCreateOrderScreen(),
                icon: const Icon(Icons.add_sharp),
                label: const Text('TAMBAH ORDER BARU'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_listPesanan.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            color: cfg.tileBgNeutral,
            child: Text(
              'Belum ada order sablon.',
              style: TextStyle(color: cfg.textSecondaryColor),
            ),
          )
        else
          ..._listPesanan.map((item) {
            final int total = (item['total'] as int?) ?? 0;
            final int dp = (item['dp'] as int?) ?? 0;
            final int sisa = total > dp ? total - dp : 0;
            final bool isLunas = sisa <= 0 ||
                (item['status']?.toString().toLowerCase() == 'lunas');

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: cfg.tileBgNeutral,
                border: Border(
                  left: BorderSide(
                    color: isLunas
                        ? const Color(0xFF008A00)
                        : const Color(0xFFD83B01),
                    width: 6,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item['pelanggan']?.toString() ?? '-',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: cfg.textPrimaryColor,
                            ),
                          ),
                        ),
                        Text(
                          isLunas ? 'LUNAS' : 'BELUM LUNAS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: isLunas
                                ? const Color(0xFF00A800)
                                : const Color(0xFFFF6D3F),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item['qty']} plastik(kg) • ${item['detail'] ?? '-'} • ${item['tanggal'] ?? ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: cfg.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          currencyFormatter.format(total),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w300,
                            color: cfg.textPrimaryColor,
                          ),
                        ),
                        if (!isLunas)
                          Text(
                            'Kurang: ${currencyFormatter.format(sisa)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFF6D3F),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _metroMiniAction(
                          label: 'PDF',
                          color: cfg.accentColor,
                          onTap: () => _cetakNotaPdf(item),
                        ),
                        if (!isLunas)
                          _metroMiniAction(
                            label: 'LUNASI',
                            color: const Color(0xFF008A00),
                            onTap: () async {
                              await DatabaseHelper.instance
                                  .lunasiPesanan(item['id'] as int, total);
                              _refreshData();
                            },
                          ),
                        _metroMiniAction(
                          label: 'EDIT',
                          color: const Color(0xFF555555),
                          onTap: () =>
                              _openCreateOrderScreen(existingItem: item),
                        ),
                        _metroMiniAction(
                          label: 'HAPUS',
                          color: const Color(0xFFA20025),
                          onTap: () async {
                            await DatabaseHelper.instance
                                .deletePesanan(item['id'] as int);
                            _refreshData();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _metroMiniAction({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: color,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }

  Widget _buildBelanjaListMetro(TemaConfig cfg) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA20025),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          onPressed: () => _showFormPengeluaranDialog(),
          icon: const Icon(Icons.add_sharp),
          label: const Text('CATAT BELANJA BAHAN'),
        ),
        const SizedBox(height: 12),
        if (_listPengeluaran.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            color: cfg.tileBgNeutral,
            child: Text(
              'Belum ada catatan belanja bahan.',
              style: TextStyle(color: cfg.textSecondaryColor),
            ),
          )
        else
          ..._listPengeluaran.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: cfg.tileBgNeutral,
                border: const Border(
                  left: BorderSide(color: Color(0xFFA20025), width: 6),
                ),
              ),
              child: ListTile(
                title: Text(
                  item['keterangan']?.toString() ?? '-',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                subtitle: Text(
                  item['tanggal']?.toString() ?? '',
                  style: TextStyle(color: cfg.textSecondaryColor, fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currencyFormatter.format(item['nominal'] ?? 0),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_outlined,
                          size: 18, color: cfg.textSecondaryColor),
                      onPressed: () =>
                          _showFormPengeluaranDialog(existingItem: item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Color(0xFFA20025)),
                      onPressed: () async {
                        await DatabaseHelper.instance
                            .deletePengeluaran(item['id'] as int);
                        _refreshData();
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MetroLiveTile extends StatelessWidget {
  final double height;
  final Color color;
  final Color textColor;
  final IconData icon;
  final String title;
  final String bigValue;
  final String subtitle;
  final VoidCallback onTap;

  const _MetroLiveTile({
    required this.height,
    required this.color,
    this.textColor = Colors.white,
    required this.icon,
    required this.title,
    required this.bigValue,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.zero,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor.withOpacity(0.85),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  Icon(icon, color: textColor.withOpacity(0.85), size: 20),
                ],
              ),
              if (bigValue.isNotEmpty)
                Text(
                  bigValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                    height: 1.05,
                  ),
                ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor.withOpacity(0.78),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KalkulatorHppMetro extends StatefulWidget {
  final TemaConfig temaConfig;
  final NumberFormat currencyFormatter;

  const _KalkulatorHppMetro({
    required this.temaConfig,
    required this.currencyFormatter,
  });

  @override
  State<_KalkulatorHppMetro> createState() => _KalkulatorHppMetroState();
}

class _KalkulatorHppMetroState extends State<_KalkulatorHppMetro> {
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _hitung(),
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: InputDecoration(
                    labelText: 'plastik(kg)',
                    filled: true,
                    fillColor: cfg.tileBgNeutral,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: cfg.borderColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: plastikCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _hitung(),
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: InputDecoration(
                    labelText: 'Harga plastik(kg)',
                    filled: true,
                    fillColor: cfg.tileBgNeutral,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: cfg.borderColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: tintaCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _hitung(),
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: InputDecoration(
                    labelText: 'Total Biaya Tinta',
                    filled: true,
                    fillColor: cfg.tileBgNeutral,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: cfg.borderColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: screenCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _hitung(),
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: InputDecoration(
                    labelText: 'Biaya Afdruk/Screen',
                    filled: true,
                    fillColor: cfg.tileBgNeutral,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: cfg.borderColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: marginCtrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => _hitung(),
            style: TextStyle(color: cfg.textPrimaryColor),
            decoration: InputDecoration(
              labelText: 'Target Laba / Margin (%)',
              filled: true,
              fillColor: cfg.tileBgNeutral,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: cfg.borderColor),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            color: const Color(0xFF6A00FF),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HASIL PERHITUNGAN HPP',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'HPP / plastik(kg): ${widget.currencyFormatter.format(hppPerKg)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Saran Jual: ${widget.currencyFormatter.format(saranHargaJual)} / kg',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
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
        backgroundColor: cfg.scaffoldBgColor,
        foregroundColor: cfg.textPrimaryColor,
        elevation: 0,
        title: Text(
          isEditing ? 'edit order' : 'order baru',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w200),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _pelangganCtrl,
              style: TextStyle(color: cfg.textPrimaryColor),
              decoration: InputDecoration(
                labelText: 'Nama Pelanggan / Toko',
                filled: true,
                fillColor: cfg.tileBgNeutral,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: cfg.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: cfg.textPrimaryColor),
                    decoration: InputDecoration(
                      labelText: 'plastik(kg)',
                      filled: true,
                      fillColor: cfg.tileBgNeutral,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: cfg.borderColor),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _hargaCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: cfg.textPrimaryColor),
                    decoration: InputDecoration(
                      labelText: 'Harga / plastik(kg)',
                      filled: true,
                      fillColor: cfg.tileBgNeutral,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: cfg.borderColor),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _dpCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: cfg.textPrimaryColor),
              decoration: InputDecoration(
                labelText: 'DP / Uang Muka (Rp)',
                filled: true,
                fillColor: cfg.tileBgNeutral,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: cfg.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _detailCtrl,
              style: TextStyle(color: cfg.textPrimaryColor),
              decoration: InputDecoration(
                labelText: 'Deskripsi (Ukuran & Warna Tinta)',
                filled: true,
                fillColor: cfg.tileBgNeutral,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: cfg.borderColor),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'JENIS PLASTIK',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: cfg.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _kategoriChips.map((kat) {
                final selected = _selectedCategory == kat;
                return InkWell(
                  onTap: () => setState(() => _selectedCategory = kat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    color: selected ? cfg.accentColor : cfg.tileBgNeutral,
                    child: Text(
                      kat,
                      style: TextStyle(
                        color: selected ? Colors.white : cfg.textPrimaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cfg.accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
              onPressed: _simpanOrder,
              child: Text(
                isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN ORDER',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
