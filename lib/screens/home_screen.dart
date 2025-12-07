import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../models/book.dart';
import 'add_edit_book_screen.dart';

class HomeScreen extends StatefulWidget {
  final String appBarName;
  const HomeScreen({Key? key, required this.appBarName}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final books = Provider.of<BookProvider>(context, listen: false);
      if (auth.token != null) books.loadBooks(auth.token!);
      _init = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final booksProv = Provider.of<BookProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7EFE7),

      drawer: Drawer(
        child: Container(
          color: const Color(0xFF543326),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: const Color(0xFF6B4033),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Menu",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              ListTile(
                leading: Icon(Icons.home_rounded, color: Colors.white),
                title: Text("Dashboard",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                onTap: () => Navigator.pop(context),
              ),

              Divider(color: Colors.white24),

              /// LOGOUT FIXED
              ListTile(
                leading: Icon(Icons.logout_rounded, color: Colors.white),
                title: Text("Logout",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                onTap: () async {
                  await auth.logout(); // hapus token & reset state

                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',       // pastikan ada di routes
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),

      appBar: AppBar(
        backgroundColor: Color(0xFF8B4513),
        elevation: 3,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          widget.appBarName,
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),

      body: booksProv.loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                if (auth.token != null) await booksProv.loadBooks(auth.token!);
              },
              child: booksProv.books.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: 180),
                        Icon(Icons.menu_book_rounded,
                            size: 90, color: Colors.brown.shade400),
                        SizedBox(height: 20),
                        Center(
                          child: Text(
                            'Belum ada buku. Tekan + untuk tambah.',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(14),
                      itemCount: booksProv.books.length,
                      itemBuilder: (ctx, i) {
                        final Book b = booksProv.books[i];

                        return Container(
                          margin: EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.brown.withOpacity(0.12),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.all(14),
                            leading: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.brown.shade300,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.menu_book_rounded,
                                  color: Colors.white),
                            ),
                            title: Text(
                              b.judul,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.brown.shade800,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 4),
                                Text(
                                  b.penulis?.isNotEmpty == true
                                      ? b.penulis!
                                      : "Tanpa Penulis",
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Harga: Rp ${b.harga}",
                                  style: TextStyle(
                                    color: Colors.brown.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.teal),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddEditBookScreen(
                                          appBarName: widget.appBarName,
                                          book: b,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: Text("Hapus Buku?"),
                                        content: Text(
                                            'Yakin ingin menghapus "${b.judul}"?'),
                                        actions: [
                                          TextButton(
                                            child: Text("Batal"),
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                          ),
                                          TextButton(
                                            child: Text("Hapus"),
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (ok == true && auth.token != null) {
                                      try {
                                        await booksProv.deleteBook(
                                            auth.token!, b.id!);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                                SnackBar(content: Text("Buku dihapus")));
                                      } catch (_) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                                SnackBar(content: Text("Gagal menghapus")));
                                      }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF8B4513),
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  AddEditBookScreen(appBarName: widget.appBarName),
            ),
          );
        },
      ),
    );
  }
}
