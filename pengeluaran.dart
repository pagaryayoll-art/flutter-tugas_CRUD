class Pengeluaran {
  final int? id;
  final String nama;
  final int nominal;
  final String kategori;
  final String tanggal;

  Pengeluaran({
    this.id,
    required this.nama,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
  });

  // Mengubah objek Pengeluaran menjadi Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'nominal': nominal,
        'kategori': kategori,
        'tanggal': tanggal,
      };

  // Mengubah Map hasil query SQLite menjadi objek Pengeluaran
  factory Pengeluaran.fromMap(Map<String, dynamic> map) => Pengeluaran(
        id: map['id'],
        nama: map['nama'],
        nominal: map['nominal'],
        kategori: map['kategori'],
        tanggal: map['tanggal'],
      );
}