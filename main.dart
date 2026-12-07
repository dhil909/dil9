import 'package:flutter/material.dart';
void main() => runApp(const DompetKuApp());
class DompetKuApp extends StatelessWidget {
  const DompetKuApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DompetKu',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      home: const HomePage(),
    );
  }
}
class Trx {
  final String title; final String cat; final double amount; final bool isIn; final DateTime date;
  Trx(this.title, this.cat, this.amount, this.isIn, this.date);
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  List<Trx> list = [
    Trx('Gaji', 'Pemasukan', 3000000, true, DateTime.now()),
    Trx('Jajan', 'Makan', 25000, false, DateTime.now()),
  ];
  int tab = 0;
  double get saldo => list.fold(0, (s, e) => s + (e.isIn ? e.amount : -e.amount));
  double get masuk => list.where((e) => e.isIn).fold(0, (s, e) => s + e.amount);
  double get keluar => list.where((e) => !e.isIn).fold(0, (s, e) => s + e.amount);
  String rp(double v) => 'Rp ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';
  void addTrx() {
    final titleC = TextEditingController();
    final amountC = TextEditingController();
    bool isIn = true;
    String cat = 'Umum';
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setS) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Tambah Transaksi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: titleC, decoration: const InputDecoration(labelText: 'Judul, contoh: Gaji / Jajan', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: amountC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(value: cat, decoration: const InputDecoration(border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 'Umum', child: Text('Umum')), DropdownMenuItem(value: 'Makan', child: Text('Makan')), DropdownMenuItem(value: 'Transport', child: Text('Transport')), DropdownMenuItem(value: 'Pemasukan', child: Text('Pemasukan')), DropdownMenuItem(value: 'Belanja', child: Text('Belanja'))], onChanged: (v) => setS(() => cat = v!)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: ChoiceChip(label: const Text('Masuk'), selected: isIn, onSelected: (_) => setS(() => isIn = true))), const SizedBox(width: 8), Expanded(child: ChoiceChip(label: const Text('Keluar'), selected: !isIn, onSelected: (_) => setS(() => isIn = false)))]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () {
              if (titleC.text.isEmpty || amountC.text.isEmpty) return;
              setState(() => list.insert(0, Trx(titleC.text, cat, double.tryParse(amountC.text) ?? 0, isIn, DateTime.now())));
              Navigator.pop(ctx);
            }, child: const Text('Simpan'))),
            const SizedBox(height: 16),
          ]),
        );
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    final shown = tab == 0 ? list : tab == 1 ? list.where((e) => e.isIn).toList() : list.where((e) => !e.isIn).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('DompetKu'), actions: [IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifPage())))]),
      body: Column(children: [
        Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20), width: double.infinity, decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Saldo', style: TextStyle(color: Colors.white70)), Text(rp(saldo), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Row(children: [Expanded(child: Text('Masuk\n${rp(masuk)}', style: const TextStyle(color: Colors.white))), Expanded(child: Text('Keluar\n${rp(keluar)}', style: const TextStyle(color: Colors.white)))] )])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('Semua')), ButtonSegment(value: 1, label: Text('Masuk')), ButtonSegment(value: 2, label: Text('Keluar'))], selected: {tab}, onSelectionChanged: (s) => setState(() => tab = s.first))),
        Expanded(child: shown.isEmpty ? const Center(child: Text('Belum ada transaksi')) : ListView.builder(itemCount: shown.length, itemBuilder: (ctx, i) {
          final e = shown[i];
          return Dismissible(key: ValueKey(e.title + e.date.toString() + i.toString()), background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)), direction: DismissDirection.endToStart, onDismissed: (_) => setState(() => list.remove(e)), child: ListTile(leading: CircleAvatar(backgroundColor: e.isIn ? Colors.green.shade100 : Colors.red.shade100, child: Icon(e.isIn ? Icons.arrow_downward : Icons.arrow_upward, color: e.isIn ? Colors.green : Colors.red)), title: Text(e.title), subtitle: Text(e.cat), trailing: Text('${e.isIn ? '+' : '-'} ${rp(e.amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: e.isIn ? Colors.green : Colors.red))));
        })),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: addTrx, icon: const Icon(Icons.add), label: const Text('Tambah')),
    );
  }
}
class NotifPage extends StatelessWidget {
  const NotifPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Notifikasi')), body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.notifications_active_outlined, size: 64, color: Colors.teal), const SizedBox(height: 12), const Text('Notifikasi aktif'), const SizedBox(height: 12), FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Buka Pengaturan HP > Aplikasi > DompetKu > Notifikasi'))), child: const Text('Buka Pengaturan Notifikasi'))])));
  }
}
