import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'pengeluaran.dart';

class CrudPengeluaran extends StatefulWidget {
  const CrudPengeluaran({super.key});

  @override
  State<CrudPengeluaran> createState() => _CrudPengeluaranState();
}

class _CrudPengeluaranState extends State<CrudPengeluaran> {
  final namaController = TextEditingController();
  final nominalController = TextEditingController();
  final tanggalController = TextEditingController(text: '19/12/2026');

  final List<String> listKategori = [
    'Makan',
    'Transport',
    'Jajan',
    'Tagihan',
    'Minuman',
    'Lainnya',
  ];
  String kategoriTerpilih = 'Makan';

  List<Pengeluaran> items = [];
  Pengeluaran? editing;

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  @override
  void dispose() {
    namaController.dispose();
    nominalController.dispose();
    tanggalController.dispose();
    super.dispose();
  }

  // READ
  Future<void> loadItems() async {
    final data = await DatabaseHelper.instance.readAll();
    setState(() => items = data);
  }

  // CREATE / UPDATE
  Future<void> save() async {
    final nama = namaController.text.trim();
    final nominal = int.tryParse(nominalController.text.trim()) ?? 0;
    final tanggal = tanggalController.text.trim();

    if (nama.isEmpty || nominal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan nominal harus diisi dengan benar!')),
      );
      return;
    }

    final item = Pengeluaran(
      id: editing?.id,
      nama: nama,
      nominal: nominal,
      kategori: kategoriTerpilih,
      tanggal: tanggal.isEmpty ? '19/12/2026' : tanggal,
    );

    if (editing == null) {
      await DatabaseHelper.instance.create(item);
    } else {
      await DatabaseHelper.instance.update(item);
    }

    resetForm();
    await loadItems();
  }

  void resetForm() {
    setState(() {
      editing = null;
      namaController.clear();
      nominalController.clear();
      tanggalController.text = '19/12/2026';
      kategoriTerpilih = listKategori.first;
    });
  }

  void startEdit(Pengeluaran item) {
    setState(() {
      editing = item;
      namaController.text = item.nama;
      nominalController.text = item.nominal.toString();
      kategoriTerpilih = item.kategori;
      tanggalController.text = item.tanggal;
    });
  }

  // DELETE
  Future<void> confirmDelete(Pengeluaran item) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text('Yakin mau menghapus "${item.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await DatabaseHelper.instance.delete(item.id!);
              await loadItems();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  int get totalPengeluaran => items.fold(0, (sum, item) => sum + item.nominal);

  String formatRupiah(int angka) {
    String str = angka.toString();
    String hasil = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      hasil = str[i] + hasil;
      count++;
      if (count % 3 == 0 && i != 0) hasil = '.$hasil';
    }
    return 'Rp $hasil';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Pengeluaran'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Ringkasan Total
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Pengeluaran:', style: TextStyle(fontSize: 15)),
                  Text(
                    formatRupiah(totalPengeluaran),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),

            // Form Input
            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Pengeluaran',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: kategoriTerpilih,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: listKategori
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => kategoriTerpilih = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: tanggalController,
              decoration: const InputDecoration(
                labelText: 'Tanggal (DD/MM/YYYY)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: save,
                    icon: Icon(editing == null ? Icons.add : Icons.save),
                    label: Text(editing == null ? 'Tambah' : 'Update'),
                  ),
                ),
                if (editing != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: resetForm,
                    child: const Text('Batal'),
                  ),
                ],
              ],
            ),
            const Divider(height: 24),

            // Daftar Data (READ)
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Belum ada data pengeluaran.'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              item.nama,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${formatRupiah(item.nominal)} • ${item.kategori} • ${item.tanggal}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => startEdit(item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => confirmDelete(item),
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
    );
  }
}