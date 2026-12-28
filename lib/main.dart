import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';

const String kAppVersion = 'v1.2.0 (12)';
const String kDeveloperName = 'nfy STUDIO';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SablonApp());
}

enum TemaBackground {
  micaDark,
  micaLight,
  acrylicCobalt,
  acrylicTeal,
  acrylicPlum,
}

class TemaConfig {
  final String judul;
  final String deskripsi;
  final Brightness brightness;
  final Color scaffoldBgColor;
  final Color gradientTop;
  final Color gradientBottom;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  final Color accentColor;
  final Color surfaceColor;
  final Color surfaceSubtle;
  final Color borderColor;
  final double blurSigma;

  const TemaConfig({
    required this.judul,
    required this.deskripsi,
    required this.brightness,
    required this.scaffoldBgColor,
    required this.gradientTop,
    required this.gradientBottom,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.accentColor,
    required this.surfaceColor,
    required this.surfaceSubtle,
    required this.borderColor,
    required this.blurSigma,
  });

  static TemaConfig dariPilihan(TemaBackground pilihan) {
    switch (pilihan) {
      case TemaBackground.micaDark:
        return TemaConfig(
          judul: 'Mica Dark (Windows 11 Default)',
          deskripsi: 'Lapisan Mica gelap halus dengan aksen biru Fluent',
          brightness: Brightness.dark,
          scaffoldBgColor: const Color(0xFF1C1C1C),
          gradientTop: const Color(0xFF20252E),
          gradientBottom: const Color(0xFF17181B),
          textPrimaryColor: const Color(0xFFF3F3F3),
          textSecondaryColor: const Color(0xFFABABAB),
          accentColor: const Color(0xFF60CDFF),
          surfaceColor: Colors.white.withOpacity(0.065),
          surfaceSubtle: Colors.white.withOpacity(0.04),
          borderColor: Colors.white.withOpacity(0.095),
          blurSigma: 22,
        );
      case TemaBackground.micaLight:
        return TemaConfig(
          judul: 'Mica Light',
          deskripsi: 'Latar terang bersih ala Windows 11 Light Mode',
          brightness: Brightness.light,
          scaffoldBgColor: const Color(0xFFF3F3F3),
          gradientTop: const Color(0xFFECF2FA),
          gradientBottom: const Color(0xFFF6F6F6),
          textPrimaryColor: const Color(0xFF1A1A1A),
          textSecondaryColor: const Color(0xFF5F6368),
          accentColor: const Color(0xFF0067C0),
          surfaceColor: Colors.white.withOpacity(0.76),
          surfaceSubtle: Colors.black.withOpacity(0.03),
          borderColor: Colors.black.withOpacity(0.075),
          blurSigma: 20,
        );
      case TemaBackground.acrylicCobalt:
        return TemaConfig(
          judul: 'Acrylic Cobalt',
          deskripsi: 'Nuansa kaca biru lembut dengan kontras nyaman',
          brightness: Brightness.dark,
          scaffoldBgColor: const Color(0xFF0F1724),
          gradientTop: const Color(0xFF162742),
          gradientBottom: const Color(0xFF0E141E),
          textPrimaryColor: const Color(0xFFF2F6FC),
          textSecondaryColor: const Color(0xFF9EB0C8),
          accentColor: const Color(0xFF4CC2FF),
          surfaceColor: const Color(0xFF1E3250).withOpacity(0.45),
          surfaceSubtle: Colors.white.withOpacity(0.04),
          borderColor: const Color(0xFF7BB8FF).withOpacity(0.18),
          blurSigma: 24,
        );
      case TemaBackground.acrylicTeal:
        return TemaConfig(
          judul: 'Acrylic Teal',
          deskripsi: 'Sentuhan kaca hijau tosca elegan khas Fluent',
          brightness: Brightness.dark,
          scaffoldBgColor: const Color(0xFF101C1B),
          gradientTop: const Color(0xFF17312E),
          gradientBottom: const Color(0xFF0E1615),
          textPrimaryColor: const Color(0xFFF0F9F8),
          textSecondaryColor: const Color(0xFF9ABCB8),
          accentColor: const Color(0xFF47D1C2),
          surfaceColor: const Color(0xFF1C3A36).withOpacity(0.45),
          surfaceSubtle: Colors.white.withOpacity(0.04),
          borderColor: const Color(0xFF6FE3D5).withOpacity(0.18),
          blurSigma: 24,
        );
      case TemaBackground.acrylicPlum:
        return TemaConfig(
          judul: 'Acrylic Plum',
          deskripsi: 'Mica ungu gelap modern yang lembut di mata',
          brightness: Brightness.dark,
          scaffoldBgColor: const Color(0xFF1A1421),
          gradientTop: const Color(0xFF2E203D),
          gradientBottom: const Color(0xFF15111A),
          textPrimaryColor: const Color(0xFFF7F2FA),
          textSecondaryColor: const Color(0xFFBBAAC8),
          accentColor: const Color(0xFFC29CFF),
          surfaceColor: const Color(0xFF342444).withOpacity(0.45),
          surfaceSubtle: Colors.white.withOpacity(0.04),
          borderColor: const Color(0xFFD5B8FF).withOpacity(0.18),
          blurSigma: 24,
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
  TemaBackground _temaAktif = TemaBackground.micaDark;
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

    TemaBackground temaDimuat = TemaBackground.micaDark;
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
      title: 'nfy STUDIO - Sablon Paid',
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

class FluentCard extends StatelessWidget {
  final Widget child;
  final TemaConfig config;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? tintColor;
  final bool useBlur;

  const FluentCard({
    super.key,
    required this.child,
    required this.config,
    this.padding = const EdgeInsets.all(14),
    this.radius = 12,
    this.onTap,
    this.tintColor,
    this.useBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tintColor ??
            (useBlur
                ? config.surfaceColor
                : config.scaffoldBgColor.withOpacity(0.86)),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: config.borderColor, width: 1),
      ),
      child: child,
    );

    final content = useBlur
        ? ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: (config.blurSigma * 0.5).clamp(4, 12),
                sigmaY: (config.blurSigma * 0.5).clamp(4, 12),
              ),
              child: box,
            ),
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: box,
          );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cfg.gradientTop, cfg.gradientBottom],
          ),
        ),
        child: Center(
          child: FluentCard(
            config: cfg,
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: cfg.accentColor.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: cfg.accentColor.withOpacity(0.45),
                    ),
                  ),
                  child: Icon(
                    Icons.print_rounded,
                    size: 36,
                    color: cfg.accentColor,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'nfy STUIDO - Gemini - github' ,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sablon Paid - Kas & Pembukuan Sablon',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: cfg.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      color: cfg.accentColor,
                      backgroundColor: cfg.borderColor,
                      minHeight: 3.5,
                    ),
                  ),
                ),
              ],
            ),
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
    _database = await _initDB('sablon_paid_v1.4.1.db');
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

  void _showAboutDialog() {
    final cfg = widget.temaConfig;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cfg.scaffoldBgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cfg.borderColor),
        ),
        title: Row(
          children: [
            Icon(Icons.info_outline_rounded, color: cfg.accentColor),
            const SizedBox(width: 8),
            Text(
              'Tentang Aplikasi',
              style: TextStyle(color: cfg.textPrimaryColor, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Developer: $kDeveloperName',
                style: TextStyle(
                    color: cfg.textPrimaryColor, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('App Version: $kAppVersion',
                style: TextStyle(color: cfg.textSecondaryColor)),
            const SizedBox(height: 6),
            Text('Database: sablon_book_v12.db',
                style: TextStyle(color: cfg.textSecondaryColor, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup', style: TextStyle(color: cfg.accentColor)),
          ),
        ],
      ),
    );
  }

  void _showSettingsSheet() {
    TemaBackground pilihanSementara = widget.temaAktif;
    final cfg = widget.temaConfig;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasCustomBg = widget.pathGambarBackground != null &&
                File(widget.pathGambarBackground!).existsSync();

            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  decoration: BoxDecoration(
                    color: cfg.scaffoldBgColor.withOpacity(0.88),
                    border: Border(
                      top: BorderSide(color: cfg.borderColor, width: 1),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            decoration: BoxDecoration(
                              color: cfg.textSecondaryColor.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Pengaturan Tampilan',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: cfg.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FluentCard(
                          config: cfg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Latar Gambar Galeri HP',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  color: cfg.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasCustomBg
                                    ? 'Wallpaper galeri aktif di balik lapisan Mica/Acrylic'
                                    : 'Saat ini memakai gradasi Mica bawaan Windows 11',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cfg.textSecondaryColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        side:
                                            BorderSide(color: cfg.accentColor),
                                      ),
                                      onPressed: () =>
                                          _pilihGambarDariGaleri(setModalState),
                                      icon: Icon(Icons.photo_library_outlined,
                                          size: 18, color: cfg.accentColor),
                                      label: Text('Pilih Galeri',
                                          style: TextStyle(
                                              color: cfg.textPrimaryColor)),
                                    ),
                                  ),
                                  if (hasCustomBg) ...[
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        side: const BorderSide(
                                            color: Colors.redAccent),
                                      ),
                                      onPressed: () {
                                        widget.onGambarBackgroundChanged(null);
                                        setModalState(() {});
                                      },
                                      child: const Text('Hapus',
                                          style: TextStyle(
                                              color: Colors.redAccent)),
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
                          final isSelected = pilihanSementara == tema;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? cfg.accentColor.withOpacity(0.14)
                                  : cfg.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? cfg.accentColor.withOpacity(0.6)
                                    : cfg.borderColor,
                              ),
                            ),
                            child: RadioListTile<TemaBackground>(
                              value: tema,
                              groupValue: pilihanSementara,
                              activeColor: cfg.accentColor,
                              title: Text(
                                itemConfig.judul,
                                style: TextStyle(
                                  color: cfg.textPrimaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13.5,
                                ),
                              ),
                              subtitle: Text(
                                itemConfig.deskripsi,
                                style: TextStyle(
                                  color: cfg.textSecondaryColor,
                                  fontSize: 11.5,
                                ),
                              ),
                              secondary: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: itemConfig.accentColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onChanged: (nilai) {
                                if (nilai != null) {
                                  setModalState(() => pilihanSementara = nilai);
                                  widget.onTemaChanged(nilai);
                                }
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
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
                decoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey900,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(kDeveloperName,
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
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.blueGrey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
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
                border: pw.TableBorder.all(
                    color: PdfColors.blueGrey300, width: 0.8),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2.8),
                  1: const pw.FlexColumnWidth(1.1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.6),
                },
                children: [
                  pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.blueGrey50),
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
                    border: pw.Border.all(color: PdfColors.blueGrey400),
                    borderRadius:
                        const pw.BorderRadius.all(pw.Radius.circular(6)),
                  ),
                  child: pw.Column(
                    children: [
                      _pdfSummaryRow(
                          'Total Tagihan', currencyFormatter.format(total),
                          isBold: true),
                      pw.SizedBox(height: 4),
                      _pdfSummaryRow(
                          'DP / Uang Muka', currencyFormatter.format(dp)),
                      pw.Divider(color: PdfColors.blueGrey300, height: 10),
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
                  pw.Text('Hormat Kami: $kDeveloperName',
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
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            decoration: BoxDecoration(
              color: cfg.scaffoldBgColor.withOpacity(0.9),
              border: Border(top: BorderSide(color: cfg.borderColor)),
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
                  isEditing ? 'Edit Belanja Bahan' : 'Input Belanja Bahan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: ketCtrl,
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: _fluentInputDeco(
                    cfg,
                    'Keterangan (Tinta, Plastik, Screen)',
                    Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nominalCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: cfg.textPrimaryColor),
                  decoration: _fluentInputDeco(
                    cfg,
                    'Nominal (Rp)',
                    Icons.payments_outlined,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cfg.accentColor,
                    foregroundColor: cfg.brightness == Brightness.dark
                        ? const Color(0xFF0A141D)
                        : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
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
                      await DatabaseHelper.instance.updatePengeluaran(
                          existingItem['id'] as int, rowData);
                    } else {
                      await DatabaseHelper.instance.insertPengeluaran(rowData);
                    }

                    if (mounted) Navigator.pop(ctx);
                    _refreshData();
                  },
                  child: Text(
                    isEditing ? 'Simpan Perubahan' : 'Simpan Belanja',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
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
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cfg.gradientTop, cfg.gradientBottom],
              ),
            ),
          ),
          if (hasCustomBg) ...[
            Image.file(
              File(widget.pathGambarBackground!),
              fit: BoxFit.cover,
            ),
            Container(
              color: cfg.scaffoldBgColor.withOpacity(0.72),
            ),
          ],
          SafeArea(
            child: Column(
              children: [
                // Top App Bar + Info App Version & Developer di kanan atas
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cfg.accentColor.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: cfg.accentColor.withOpacity(0.35),
                          ),
                        ),
                        child: Icon(
                          Icons.print_rounded,
                          color: cfg.accentColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _navTitle(_navIndex),
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                color: cfg.textPrimaryColor,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              'Pembukuan Sablon',
                              style: TextStyle(
                                fontSize: 11,
                                color: cfg.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _showAboutDialog,
                        child: FluentCard(
                          config: cfg,
                          radius: 10,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                kDeveloperName,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: cfg.accentColor,
                                ),
                              ),
                              Text(
                                kAppVersion,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: cfg.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FluentCard(
                        config: cfg,
                        radius: 10,
                        padding: EdgeInsets.zero,
                        child: IconButton(
                          tooltip: 'Pengaturan Tema',
                          icon: Icon(Icons.tune_rounded,
                              color: cfg.textPrimaryColor, size: 20),
                          onPressed: _showSettingsSheet,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildBody(cfg, kasBersih),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: FluentCard(
          config: cfg,
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDockItem(cfg, 0, Icons.dashboard_rounded, 'Beranda'),
              _buildDockItem(cfg, 1, Icons.receipt_long_rounded, 'Order'),
              _buildDockItem(cfg, 2, Icons.shopping_bag_rounded, 'Belanja'),
              _buildDockItem(cfg, 3, Icons.calculate_rounded, 'HPP'),
            ],
          ),
        ),
      ),
    );
  }

  String _navTitle(int idx) {
    switch (idx) {
      case 1:
        return 'Daftar Order';
      case 2:
        return 'Belanja Bahan';
      case 3:
        return 'Kalkulator HPP';
      case 0:
      default:
        return 'Dashboard';
    }
  }

  Widget _buildDockItem(
      TemaConfig cfg, int idx, IconData icon, String label) {
    final active = _navIndex == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _navIndex = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? cfg.accentColor.withOpacity(0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 21,
                color: active ? cfg.accentColor : cfg.textSecondaryColor,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? cfg.textPrimaryColor : cfg.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: active ? 16 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: cfg.accentColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(TemaConfig cfg, int kasBersih) {
    switch (_navIndex) {
      case 1:
        return _buildOrdersView(cfg);
      case 2:
        return _buildBelanjaView(cfg);
      case 3:
        return _KalkulatorHppFluent(
          temaConfig: cfg,
          currencyFormatter: currencyFormatter,
        );
      case 0:
      default:
        return _buildDashboardView(cfg, kasBersih);
    }
  }

  Widget _buildDashboardView(TemaConfig cfg, int kasBersih) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      children: [
        FluentCard(
          config: cfg,
          radius: 16,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Saldo Kas Bersih',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cfg.textSecondaryColor,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cfg.accentColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '$totalKg plastik(kg)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cfg.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                currencyFormatter.format(kasBersih),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.6,
                  color: cfg.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _miniStatPill(
                      cfg,
                      'Uang Masuk',
                      _formatSingkat(totalUangMasuk),
                      const Color(0xFF4CCB7E),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatPill(
                      cfg,
                      'Total Omzet',
                      _formatSingkat(totalOmzet),
                      cfg.accentColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FluentCard(
                config: cfg,
                onTap: () => setState(() => _navIndex = 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.hourglass_top_rounded,
                        color: Color(0xFFFFB900), size: 22),
                    const SizedBox(height: 10),
                    Text(
                      'Piutang Order',
                      style: TextStyle(
                          fontSize: 12, color: cfg.textSecondaryColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatSingkat(totalPiutang),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FluentCard(
                config: cfg,
                onTap: () => setState(() => _navIndex = 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shopping_cart_outlined,
                        color: Color(0xFFFF6B6B), size: 22),
                    const SizedBox(height: 10),
                    Text(
                      'Belanja Bahan',
                      style: TextStyle(
                          fontSize: 12, color: cfg.textSecondaryColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatSingkat(totalPengeluaran),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Aksi Cepat',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: cfg.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cfg.accentColor,
                  foregroundColor: cfg.brightness == Brightness.dark
                      ? const Color(0xFF0A141D)
                      : Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openCreateOrderScreen(),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'Order Baru',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FluentCard(
                config: cfg,
                radius: 10,
                padding: const EdgeInsets.symmetric(vertical: 13),
                onTap: () => _showFormPengeluaranDialog(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_shopping_cart_rounded,
                        size: 18, color: cfg.textPrimaryColor),
                    const SizedBox(width: 6),
                    Text(
                      'Catat Belanja',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Order Terbaru',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: cfg.textPrimaryColor,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _navIndex = 1),
              child: Text(
                'Lihat semua',
                style: TextStyle(color: cfg.accentColor, fontSize: 12.5),
              ),
            ),
          ],
        ),
        if (_listPesanan.isEmpty)
          FluentCard(
            config: cfg,
            child: Text(
              'Belum ada order sablon tercatat.',
              style: TextStyle(color: cfg.textSecondaryColor),
            ),
          )
        else
          ..._listPesanan.take(3).map((item) => _buildOrderCard(cfg, item)),
      ],
    );
  }

  Widget _miniStatPill(
      TemaConfig cfg, String label, String value, Color dotColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cfg.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cfg.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 10.5, color: cfg.textSecondaryColor)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cfg.textPrimaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersView(TemaConfig cfg) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: cfg.accentColor,
            foregroundColor: cfg.brightness == Brightness.dark
                ? const Color(0xFF0A141D)
                : Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => _openCreateOrderScreen(),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Tambah Order Sablon Baru',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        if (_listPesanan.isEmpty)
          FluentCard(
            config: cfg,
            child: Text(
              'Belum ada order sablon.',
              style: TextStyle(color: cfg.textSecondaryColor),
            ),
          )
        else
          ..._listPesanan.map((item) => _buildOrderCard(cfg, item)),
      ],
    );
  }

  Widget _buildOrderCard(TemaConfig cfg, Map<String, dynamic> item) {
    final int total = (item['total'] as int?) ?? 0;
    final int dp = (item['dp'] as int?) ?? 0;
    final int sisa = total > dp ? total - dp : 0;
    final bool isLunas =
        sisa <= 0 || (item['status']?.toString().toLowerCase() == 'lunas');
    final statusColor =
        isLunas ? const Color(0xFF4CCB7E) : const Color(0xFFFFB900);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FluentCard(
        config: cfg,
        radius: 12,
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
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: cfg.textPrimaryColor,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    isLunas ? 'Lunas' : 'Belum Lunas',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item['qty']} plastik(kg) • ${item['detail'] ?? '-'} • ${item['tanggal'] ?? ''}',
              style: TextStyle(fontSize: 12, color: cfg.textSecondaryColor),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currencyFormatter.format(total),
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                    color: cfg.textPrimaryColor,
                  ),
                ),
                if (!isLunas)
                  Text(
                    'Kurang: ${currencyFormatter.format(sisa)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFFFB900),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _fluentActionChip(
                  cfg,
                  label: 'Cetak PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  color: cfg.accentColor,
                  onTap: () => _cetakNotaPdf(item),
                ),
                if (!isLunas)
                  _fluentActionChip(
                    cfg,
                    label: 'Lunasi',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF4CCB7E),
                    onTap: () async {
                      await DatabaseHelper.instance
                          .lunasiPesanan(item['id'] as int, total);
                      _refreshData();
                    },
                  ),
                _fluentActionChip(
                  cfg,
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  color: cfg.textSecondaryColor,
                  onTap: () => _openCreateOrderScreen(existingItem: item),
                ),
                _fluentActionChip(
                  cfg,
                  label: 'Hapus',
                  icon: Icons.delete_outline_rounded,
                  color: const Color(0xFFFF6B6B),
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
  }

  Widget _fluentActionChip(
    TemaConfig cfg, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.32)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBelanjaView(TemaConfig cfg) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: cfg.accentColor,
            foregroundColor: cfg.brightness == Brightness.dark
                ? const Color(0xFF0A141D)
                : Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => _showFormPengeluaranDialog(),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Catat Belanja Bahan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        if (_listPengeluaran.isEmpty)
          FluentCard(
            config: cfg,
            child: Text(
              'Belum ada catatan belanja bahan.',
              style: TextStyle(color: cfg.textSecondaryColor),
            ),
          )
        else
          ..._listPengeluaran.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FluentCard(
                config: cfg,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined,
                        color: Color(0xFFFF6B6B), size: 20),
                  ),
                  title: Text(
                    item['keterangan']?.toString() ?? '-',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: cfg.textPrimaryColor,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    item['tanggal']?.toString() ?? '',
                    style:
                        TextStyle(color: cfg.textSecondaryColor, fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currencyFormatter.format(item['nominal'] ?? 0),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: cfg.textPrimaryColor,
                          fontSize: 13.5,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit_outlined,
                            size: 18, color: cfg.textSecondaryColor),
                        onPressed: () =>
                            _showFormPengeluaranDialog(existingItem: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 18, color: Color(0xFFFF6B6B)),
                        onPressed: () async {
                          await DatabaseHelper.instance
                              .deletePengeluaran(item['id'] as int);
                          _refreshData();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

InputDecoration _fluentInputDeco(
    TemaConfig cfg, String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 19, color: cfg.textSecondaryColor),
    filled: true,
    fillColor: cfg.surfaceSubtle,
    labelStyle: TextStyle(color: cfg.textSecondaryColor, fontSize: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cfg.borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cfg.accentColor, width: 1.5),
    ),
  );
}

class _KalkulatorHppFluent extends StatefulWidget {
  final TemaConfig temaConfig;
  final NumberFormat currencyFormatter;

  const _KalkulatorHppFluent({
    required this.temaConfig,
    required this.currencyFormatter,
  });

  @override
  State<_KalkulatorHppFluent> createState() => _KalkulatorHppFluentState();
}

class _KalkulatorHppFluentState extends State<_KalkulatorHppFluent> {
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      children: [
        FluentCard(
          config: cfg,
          radius: 14,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _hitung(),
                      style: TextStyle(color: cfg.textPrimaryColor),
                      decoration: _fluentInputDeco(
                        cfg,
                        'plastik(kg)',
                        Icons.scale_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: plastikCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _hitung(),
                      style: TextStyle(color: cfg.textPrimaryColor),
                      decoration: _fluentInputDeco(
                        cfg,
                        'Harga/kg',
                        Icons.sell_outlined,
                      ),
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
                      onChanged: (_) => _hitung(),
                      style: TextStyle(color: cfg.textPrimaryColor),
                      decoration: _fluentInputDeco(
                        cfg,
                        'Biaya Tinta',
                        Icons.color_lens_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: screenCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _hitung(),
                      style: TextStyle(color: cfg.textPrimaryColor),
                      decoration: _fluentInputDeco(
                        cfg,
                        'Biaya Screen',
                        Icons.layers_outlined,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: marginCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => _hitung(),
                style: TextStyle(color: cfg.textPrimaryColor),
                decoration: _fluentInputDeco(
                  cfg,
                  'Target Laba / Margin (%)',
                  Icons.trending_up_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FluentCard(
          config: cfg,
          radius: 14,
          tintColor: cfg.accentColor.withOpacity(0.14),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hasil Perhitungan HPP',
                style: TextStyle(
                  color: cfg.accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Modal / plastik(kg): ${widget.currencyFormatter.format(hppPerKg)}',
                style: TextStyle(
                  color: cfg.textPrimaryColor,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saran Jual: ${widget.currencyFormatter.format(saranHargaJual)} / kg',
                style: TextStyle(
                  color: cfg.textPrimaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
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
  late DateTime _selectedDate;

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

    _selectedDate = DateTime.now();
    final rawDate = item?['tanggal']?.toString();
    if (rawDate != null && rawDate.isNotEmpty) {
      try {
        _selectedDate = DateFormat('dd MMM yyyy').parse(rawDate);
      } catch (_) {}
    }
  }

  Future<void> _pilihTanggalOrder() async {
    final cfg = widget.temaConfig;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: cfg.accentColor,
              brightness: cfg.brightness,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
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

    final tanggalFormatted = DateFormat('dd MMM yyyy').format(_selectedDate);

    final rowData = {
      'pelanggan': _pelangganCtrl.text.trim(),
      'detail': detailFinal,
      'qty': qty,
      'harga_satuan': harga,
      'total': total,
      'dp': dp,
      'status': dp >= total ? 'Lunas' : 'Belum Lunas',
      'tanggal': tanggalFormatted,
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
    final tanggalLabel = DateFormat('dd MMM yyyy').format(_selectedDate);

    return Scaffold(
      backgroundColor: cfg.scaffoldBgColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cfg.gradientTop, cfg.gradientBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_rounded,
                          color: cfg.textPrimaryColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit Order' : 'Catat Order Baru',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: cfg.textPrimaryColor,
                        ),
                      ),
                    ),
                    FluentCard(
                      config: cfg,
                      radius: 10,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            kDeveloperName,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: cfg.accentColor,
                            ),
                          ),
                          Text(
                            kAppVersion,
                            style: TextStyle(
                              fontSize: 9.5,
                              color: cfg.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    FluentCard(
                      config: cfg,
                      radius: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _pelangganCtrl,
                            style: TextStyle(color: cfg.textPrimaryColor),
                            decoration: _fluentInputDeco(
                              cfg,
                              'Nama Pelanggan / Toko',
                              Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Tanggal Order bisa diubah via DatePicker
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: _pilihTanggalOrder,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 13),
                              decoration: BoxDecoration(
                                color: cfg.surfaceSubtle,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: cfg.accentColor.withOpacity(0.45)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded,
                                      size: 19, color: cfg.accentColor),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tanggal Order (tap untuk ubah)',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: cfg.textSecondaryColor,
                                          ),
                                        ),
                                        Text(
                                          tanggalLabel,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600,
                                            color: cfg.textPrimaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.edit_calendar_rounded,
                                      size: 18, color: cfg.accentColor),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _qtyCtrl,
                                  keyboardType: TextInputType.number,
                                  style:
                                      TextStyle(color: cfg.textPrimaryColor),
                                  decoration: _fluentInputDeco(
                                    cfg,
                                    'plastik(kg)',
                                    Icons.scale_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _hargaCtrl,
                                  keyboardType: TextInputType.number,
                                  style:
                                      TextStyle(color: cfg.textPrimaryColor),
                                  decoration: _fluentInputDeco(
                                    cfg,
                                    'Harga / plastik(kg)',
                                    Icons.payments_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _dpCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: cfg.textPrimaryColor),
                            decoration: _fluentInputDeco(
                              cfg,
                              'Uang Muka / DP (Isi 0 jika belum bayar)',
                              Icons.account_balance_wallet_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _detailCtrl,
                            style: TextStyle(color: cfg.textPrimaryColor),
                            decoration: _fluentInputDeco(
                              cfg,
                              'Deskripsi (Ukuran & Warna Tinta)',
                              Icons.notes_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Kategori Kemasan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cfg.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _kategoriChips.map((kat) {
                        final selected = _selectedCategory == kat;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () =>
                              setState(() => _selectedCategory = kat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? cfg.accentColor.withOpacity(0.22)
                                  : cfg.surfaceColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? cfg.accentColor
                                    : cfg.borderColor,
                              ),
                            ),
                            child: Text(
                              kat,
                              style: TextStyle(
                                color: selected
                                    ? cfg.accentColor
                                    : cfg.textPrimaryColor,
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
                        foregroundColor: cfg.brightness == Brightness.dark
                            ? const Color(0xFF0A141D)
                            : Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _simpanOrder,
                      child: Text(
                        isEditing ? 'Simpan Perubahan' : 'Simpan Order',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
