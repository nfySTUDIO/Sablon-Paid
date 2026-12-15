import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SablonApp());
}

class SablonApp extends StatelessWidget {
  const SablonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pembukuan Sablon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sablon_book_v2.db');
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
      },
    );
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
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> _listPesanan = [];
  List<Map<String, dynamic>> _listPengeluaran = [];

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

  // --- CETAK NOTA PDF ---
  Future<void> _cetakNotaPdf(Map<String, dynamic> item) async {
    final pdf = pw.Document();
    int total = item['total'] as int;
    int dp = item['dp'] as int;
    int sisa = total - dp;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('NOTA ORDER SABLON',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('Tanggal: ${item['tanggal']}'),
                pw.Divider(),
                pw.Text('Pelanggan : ${item['pelanggan']}'),
                pw.Text('Detail    : ${item['detail']}'),
                pw.Text('Jumlah    : ${item['qty']} pcs'),
                pw.Text('Harga/Pcs : ${currencyFormatter.format(item['harga_satuan'])}'),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total Tagihan',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(currencyFormatter.format(total),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Sudah Dibayar (DP)'),
                    pw.Text(currencyFormatter.format(dp)),
                  ],
                ),
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Sisa Kekurangan',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                      sisa > 0 ? currencyFormatter.format(sisa) : 'LUNAS',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),
                pw.Text('Status: ${item['status']}'),
                pw.Spacer(),
                pw.Center(
                  child: pw.Text('Terima kasih atas kepercayaan order Anda!',
                      style: const pw.TextStyle(fontSize: 11)),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // --- KALKULATOR HPP SABLON ---
  void _showKalkulatorHppDialog() {
    final kaosCtrl = TextEditingController();
    final tintaCtrl = TextEditingController();
    final screenCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '24');
    final marginCtrl = TextEditingController(text: '30');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        int hppPerPcs = 0;
        int saranHargaJual = 0;

        return StatefulBuilder(
          builder: (context, setModalState) {
            void hitung() {
              int plastik = int.tryParse(kaosCtrl.text) ?? 0;
              int tinta = int.tryParse(tintaCtrl.text) ?? 0;
              int screen = int.tryParse(screenCtrl.text) ?? 0;
              int qty = int.tryParse(qtyCtrl.text) ?? 0;
              int margin = int.tryParse(marginCtrl.text) ?? 0;

              if (qty > 0) {
                int totalBiaya = (plastik * qty) + tinta + screen;
                hppPerPcs = (totalBiaya / qty).round();
                saranHargaJual = (hppPerPcs * (1 + (margin / 100))).round();
              } else {
                hppPerPcs = 0;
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
                                labelText: 'Jumlah Order (Pcs)',
                                border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: kaosCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => hitung(),
                            decoration: const InputDecoration(
                                labelText: 'Harga Kaos / Pcs',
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
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'HPP per Pcs: ${currencyFormatter.format(hppPerPcs)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                              'Saran Harga Jual / Pcs: ${currencyFormatter.format(saranHargaJual)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.green.shade800)),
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

  void _showTambahOrderDialog() {
    final pelangganCtrl = TextEditingController();
    final detailCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final dpCtrl = TextEditingController();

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
              const Text('Catat Order Sablon Baru',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    labelText: 'Detail (Misal: Combed 30s Plastisol 3 Warna)',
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
                          labelText: 'Jumlah (Pcs)',
                          border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Harga / Pcs',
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
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () async {
                  int qty = int.tryParse(qtyCtrl.text) ?? 0;
                  int harga = int.tryParse(hargaCtrl.text) ?? 0;
                  int dp = int.tryParse(dpCtrl.text) ?? 0;
                  int total = qty * harga;

                  if (pelangganCtrl.text.isEmpty || total == 0) return;

                  await DatabaseHelper.instance.insertPesanan({
                    'pelanggan': pelangganCtrl.text,
                    'detail': detailCtrl.text,
                    'qty': qty,
                    'harga_satuan': harga,
                    'total': total,
                    'dp': dp,
                    'status': dp >= total ? 'Lunas' : 'Belum Lunas',
                    'tanggal': DateFormat('dd MMM yyyy').format(DateTime.now()),
                  });

                  if (mounted) Navigator.pop(ctx);
                  _refreshData();
                },
                child: const Text('SIMPAN ORDER'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTambahPengeluaranDialog() {
    final ketCtrl = TextEditingController();
    final nominalCtrl = TextEditingController();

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
            const Text('Catat Pengeluaran / Belanja Bahan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: ketCtrl,
              decoration: const InputDecoration(
                  labelText: 'Keterangan (Misal: Beli Tinta Putih, Kaos Polos)',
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
                if (ketCtrl.text.isEmpty || nominal == 0) return;

                await DatabaseHelper.instance.insertPengeluaran({
                  'keterangan': ketCtrl.text,
                  'nominal': nominal,
                  'tanggal': DateFormat('dd MMM yyyy').format(DateTime.now()),
                });

                if (mounted) Navigator.pop(ctx);
                _refreshData();
              },
              child: const Text('SIMPAN PENGELUARAN'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int kasBersih = totalUangMasuk - totalPengeluaran;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kas & Order Sablon',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'Kalkulator HPP',
              icon: const Icon(Icons.calculate),
              onPressed: _showKalkulatorHppDialog,
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(text: 'ORDER SABLON'),
              Tab(text: 'BELANJA / BIAYA'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.indigo.shade50,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _summaryTile('Kas Bersih (Tunai)', kasBersih, Colors.indigo),
                      _summaryTile('Piutang (Belum Lunas)', totalPiutang,
                          Colors.orange.shade800),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _summaryTile('Uang Masuk (DP/Lunas)', totalUangMasuk,
                          Colors.green.shade700),
                      _summaryTile('Total Belanja Bahan', totalPengeluaran,
                          Colors.red.shade700),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView.builder(
                    itemCount: _listPesanan.length,
                    itemBuilder: (context, index) {
                      final item = _listPesanan[index];
                      int sisa = (item['total'] as int) - (item['dp'] as int);
                      bool isLunas = item['status'] == 'Lunas';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text('${item['pelanggan']} (${item['qty']} pcs)',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${item['detail']} • ${item['tanggal']}'),
                              Text(
                                'Total: ${currencyFormatter.format(item['total'])} | DP: ${currencyFormatter.format(item['dp'])}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (!isLunas)
                                Text(
                                  'Kurang: ${currencyFormatter.format(sisa)}',
                                  style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Cetak Nota PDF',
                                icon: const Icon(Icons.print,
                                    color: Colors.indigo),
                                onPressed: () => _cetakNotaPdf(item),
                              ),
                              if (isLunas)
                                const Chip(
                                  label: Text('LUNAS',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 11)),
                                  backgroundColor: Colors.green,
                                )
                              else
                                ElevatedButton(
                                  onPressed: () async {
                                    await DatabaseHelper.instance.lunasiPesanan(
                                        item['id'], item['total']);
                                    _refreshData();
                                  },
                                  child: const Text('Lunasi'),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  ListView.builder(
                    itemCount: _listPengeluaran.length,
                    itemBuilder: (context, index) {
                      final item = _listPengeluaran[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading:
                              const Icon(Icons.shopping_bag, color: Colors.red),
                          title: Text(item['keterangan'],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(item['tanggal']),
                          trailing: Text(
                            '- ${currencyFormatter.format(item['nominal'])}',
                            style: const TextStyle(
                                color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton.extended(
              heroTag: 'btnOut',
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              onPressed: _showTambahPengeluaranDialog,
              icon: const Icon(Icons.remove),
              label: const Text('Belanja'),
            ),
            const SizedBox(width: 12),
            FloatingActionButton.extended(
              heroTag: 'btnIn',
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              onPressed: _showTambahOrderDialog,
              icon: const Icon(Icons.add),
              label: const Text('Order Sablon'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String title, int amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
        Text(
          currencyFormatter.format(amount),
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
