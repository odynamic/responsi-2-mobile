import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import 'package:intl/intl.dart';

class AddEditBookScreen extends StatefulWidget {
  final String appBarName;
  final Book? book;
  const AddEditBookScreen({Key? key, required this.appBarName, this.book})
      : super(key: key);

  @override
  _AddEditBookScreenState createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _form = GlobalKey<FormState>();
  late String judul, penulis, penerbit, tanggal;
  late int harga, jumlah, volume;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      judul = widget.book!.judul;
      harga = widget.book!.harga;
      jumlah = widget.book!.jumlah;
      tanggal = widget.book!.tanggalMasuk;
      volume = widget.book!.volume ?? 1;
      penulis = widget.book!.penulis ?? '';
      penerbit = widget.book!.penerbit ?? '';
    } else {
      judul = '';
      harga = 0;
      jumlah = 1;
      tanggal = DateFormat('yyyy-MM-dd').format(DateTime.now());
      volume = 1;
      penulis = '';
      penerbit = '';
    }
  }

  Widget _inputField({
    required String label,
    required String initial,
    required Function(String?) onSaved,
    String? Function(String?)? validator,
    TextInputType? type,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      child: TextFormField(
        initialValue: initial,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.brown.shade900),
          filled: true,
          fillColor: Colors.white,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.brown.shade700, width: 2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final booksProv = Provider.of<BookProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF2E5D5),

      appBar: AppBar(
        backgroundColor: const Color(0xFF8B4513),
        elevation: 4,
        centerTitle: true,
        title: Text(
          widget.book == null ? "Tambah Buku DyahMart" : "Edit Buku DyahMart",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            /// HEADER CARD
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF8B4513),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  )
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, size: 42, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.book == null
                          ? "Form Tambah Inventaris Buku"
                          : "Form Edit Inventaris Buku",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                ],
              ),
            ),

            SizedBox(height: 22),

            Form(
              key: _form,
              child: Column(
                children: [
                  _inputField(
                    label: "Judul",
                    initial: judul,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Judul wajib" : null,
                    onSaved: (v) => judul = v!.trim(),
                  ),
                  _inputField(
                    label: "Harga",
                    type: TextInputType.number,
                    initial: harga == 0 ? "" : harga.toString(),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Harga wajib" : null,
                    onSaved: (v) => harga = int.tryParse(v ?? "0") ?? 0,
                  ),
                  _inputField(
                    label: "Jumlah",
                    type: TextInputType.number,
                    initial: jumlah.toString(),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Jumlah wajib" : null,
                    onSaved: (v) => jumlah = int.tryParse(v ?? "1") ?? 1,
                  ),
                  _inputField(
                    label: "Tanggal Masuk (YYYY-MM-DD)",
                    initial: tanggal,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Tanggal wajib" : null,
                    onSaved: (v) => tanggal = v!.trim(),
                  ),
                  _inputField(
                    label: "Volume",
                    type: TextInputType.number,
                    initial: volume.toString(),
                    onSaved: (v) => volume = int.tryParse(v ?? "1") ?? 1,
                  ),
                  _inputField(
                    label: "Penulis",
                    initial: penulis,
                    onSaved: (v) => penulis = v ?? "",
                  ),
                  _inputField(
                    label: "Penerbit",
                    initial: penerbit,
                    onSaved: (v) => penerbit = v ?? "",
                  ),

                  SizedBox(height: 14),

                  _busy
                      ? Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B4513),
                              padding: EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () async {
                              if (!_form.currentState!.validate()) return;
                              _form.currentState!.save();

                              if (auth.token == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text("Token tidak ditemukan")),
                                );
                                return;
                              }

                              setState(() => _busy = true);

                              try {
                                final book = Book(
                                  judul: judul,
                                  harga: harga,
                                  jumlah: jumlah,
                                  tanggalMasuk: tanggal,
                                  volume: volume,
                                  penulis: penulis,
                                  penerbit: penerbit,
                                );

                                if (widget.book == null) {
                                  await booksProv.addBook(auth.token!, book);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text("Berhasil dibuat")),
                                  );
                                } else {
                                  await booksProv.updateBook(
                                      auth.token!, widget.book!.id!, book);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text("Berhasil diupdate")),
                                  );
                                }

                                Navigator.of(context).pop();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text("Gagal menyimpan data buku"),
                                  ),
                                );
                              } finally {
                                setState(() => _busy = false);
                              }
                            },
                            child: Text(
                              widget.book == null
                                  ? "Buat Buku"
                                  : "Simpan Perubahan",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
