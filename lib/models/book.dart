class Book {
  int? id;
  String judul;
  int harga;
  int jumlah;
  String tanggalMasuk; // YYYY-MM-DD
  int? volume;
  String? penulis;
  String? penerbit;

  Book({
    this.id,
    required this.judul,
    required this.harga,
    required this.jumlah,
    required this.tanggalMasuk,
    this.volume,
    this.penulis,
    this.penerbit,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      judul: json['judul'] ?? '',
      harga: json['harga'] ?? 0,
      jumlah: json['jumlah'] ?? 0,
      tanggalMasuk: json['tanggal_masuk'] ?? '',
      volume: json['volume'],
      penulis: json['penulis'],
      penerbit: json['penerbit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'harga': harga,
      'jumlah': jumlah,
      'tanggal_masuk': tanggalMasuk,
      'volume': volume,
      'penulis': penulis,
      'penerbit': penerbit,
    };
  }
}
