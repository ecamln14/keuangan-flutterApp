import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:keuangan/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:keuangan/screens/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> transactions = [];
  List<Transaction> filteredTransactions = [];
  String currentFilter = 'all';
  double balance = 0.0;
  File? _profileImage;
  Uint8List? _webImage; // Tambahan untuk web support

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
    filteredTransactions = List.from(transactions);
  }

  // Tambahkan didUpdatedDependencies untuk memastikan reload saat kembali ke halaman
  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadProfileImage();
  }

  void _loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (kIsWeb) {
        // Untuk web, load dari base64 string
        final fotoBase64 = prefs.getString('fotoBase64');
        if (fotoBase64 != null && fotoBase64.isNotEmpty) {
          final imageBytes = base64Decode(fotoBase64);
          if (mounted) {
            setState(() {
              _webImage = imageBytes;
              _profileImage = null;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _webImage = null;
              _profileImage = null;
            });
          }
        }
      } else {
        // Untuk mobile, load file path
        final fotoPath = prefs.getString('fotoPath');
        if (fotoPath != null && fotoPath.isNotEmpty) {
          final file = File(fotoPath);
          if (await file.exists()) {
            if (mounted) {
              setState(() {
                _profileImage = file;
                _webImage = null;
              });
            }
          } else {
            // File tidak ada, hapus dari preferences
            await prefs.remove('fotoPath');
            if (mounted) {
              setState(() {
                _profileImage = null;
                _webImage = null;
              });
            }
          }
        } else {
          if (mounted) {
            setState(() {
              _profileImage = null;
              _webImage = null;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Error loading profile image: $e");
      if (mounted) {
        setState(() {
          _webImage = null;
          _profileImage = null;
        });
      }
    }
  }

  // Fungsi untuk mendapatkan ImageProvider yang tepat
  ImageProvider _getProfileImageProvider() {
    if (kIsWeb) {
      if (_webImage != null) {
        return MemoryImage(_webImage!);
      }
    } else {
      if (_profileImage != null) {
        return FileImage(_profileImage!);
      }
    }
    return const AssetImage("images/default_profile.png");
  }

  // Helper function untuk mengkonversi input dengan titik sebagai pemisah ribuan
  double _parseAmount(String input) {
    // Hapus semua karakter non-digit kecuali koma (untuk desimal)
    String cleanInput = input.replaceAll(RegExp(r'[^\d,]'), '');

    // Jika ada koma, gunakan sebagai pemisah desimal
    if (cleanInput.contains(',')) {
      cleanInput = cleanInput.replaceAll(',', '.');
    }

    return double.tryParse(cleanInput) ?? 0.0;
  }

  // Helper function untuk format tampilan uang
  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFDA79FA), Color(0xFF7F1994)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Dompet',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 24,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: 'Q',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            // Navigasi ke Profile dan reload setelah kembali
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ProfileScreen()),
                            );

                            // Reload gambar setelah kembali dari profile
                            if (mounted) {
                              _loadProfileImage();
                            }
                          },
                          child: CircleAvatar(
                            radius: 26,
                            backgroundImage: _getProfileImageProvider(),
                            onBackgroundImageError: (exception, stackTrace) {
                              debugPrint("Error loading profile image: $exception");
                              // Refresh image jika ada error
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  _loadProfileImage();
                                }
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Text('Main Wallet', style: TextStyle(color: Colors.white)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'RP ${_formatCurrency(balance)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Transaksi Terakhir',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            if (currentFilter != 'all')
                              IconButton(
                                icon: const Icon(Icons.close),
                                color: const Color(0xFFDA79FA),
                                onPressed: () => _applyFilter('all'),
                              ),
                            TextButton(
                              onPressed: () => _showFilterDialog(context),
                              child: Text(
                                currentFilter == 'all' ? 'Filter' : currentFilter,
                                style: const TextStyle(color: Color(0xFFDA79FA)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (currentFilter != 'all')
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Menampilkan ${filteredTransactions.length} transaksi $currentFilter',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    const SizedBox(height: 8),
                    filteredTransactions.isEmpty
                        ? const Text('Belum ada transaksi')
                        : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTransactions.length > 5 ? 5 : filteredTransactions.length,
                      itemBuilder: (context, index) {
                        return _buildTransactionItem(filteredTransactions[index]);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(context),
        backgroundColor: const Color(0xFFDA79FA),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        height: kBottomNavigationBarHeight + 20,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFEDEDED))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              Icons.home,
              'Home',
              isActive: true,
              onTap: () {
                if (ModalRoute.of(context)?.settings.name != '/') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                }
              },
            ),
            const SizedBox(width: 30),
            _buildNavItem(
              Icons.person,
              'Profile',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );

                // Reload gambar setelah kembali dari profile
                if (mounted) {
                  _loadProfileImage();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color.fromRGBO(218, 121, 250, 0.2),
          child: Icon(
            transaction.type == 'pemasukan' ? Icons.arrow_upward : Icons.arrow_downward,
            color: transaction.type == 'pemasukan' ? Colors.green : Colors.red,
          ),
        ),
        title: Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(transaction.category),
            Text(
              'Rp ${_formatCurrency(transaction.amount)} • ${transaction.date}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditTransactionDialog(context, transaction);
            } else if (value == 'delete') {
              setState(() {
                transactions.removeWhere((t) => t.id == transaction.id);
                _updateBalance();
                _applyFilter(currentFilter);
              });
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit'),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Hapus'),
            ),
          ],
        ),
        onTap: () => _showTransactionDetails(context, transaction),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isActive = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? const Color(0xFFDA79FA) : const Color(0xFF585858)),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? const Color(0xFFDA79FA) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilter(String type) {
    setState(() {
      currentFilter = type;
      filteredTransactions = type == 'all'
          ? List.from(transactions)
          : transactions.where((t) => t.type == type).toList();
    });
  }

  void _showFilterDialog(BuildContext context) {
    String tempFilter = currentFilter;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Transaksi'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text('Semua'),
                    value: 'all',
                    groupValue: tempFilter,
                    onChanged: (value) => setState(() => tempFilter = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Pemasukan'),
                    value: 'pemasukan',
                    groupValue: tempFilter,
                    onChanged: (value) => setState(() => tempFilter = value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Pengeluaran'),
                    value: 'pengeluaran',
                    groupValue: tempFilter,
                    onChanged: (value) => setState(() => tempFilter = value!),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                _applyFilter(tempFilter);
                Navigator.pop(context);
              },
              child: const Text('Terapkan'),
            ),
          ],
        );
      },
    );
  }

  void _showTransactionDetails(BuildContext context, Transaction transaction) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(transaction.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${transaction.category}'),
            Text('Jumlah: Rp ${_formatCurrency(transaction.amount)}'),
            Text('Tipe: ${transaction.type}'),
            Text('Tanggal: ${transaction.date}'),
            if (transaction.notes.isNotEmpty) Text('Catatan: ${transaction.notes}'),
            if (transaction.location.isNotEmpty) Text('Lokasi: ${transaction.location}'),
            if (transaction.method.isNotEmpty) Text('Metode: ${transaction.method}'),
            if (transaction.time.isNotEmpty) Text('Jam: ${transaction.time}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    String title = '';
    String category = '';
    double amount = 0.0;
    String type = 'pengeluaran';
    String notes = '';
    DateTime selectedDate = DateTime.now();
    String location = '';
    String method = '';
    String time = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Transaksi Baru'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Judul'),
                    validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => title = value!,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => category = value!,
                  ),
                  TextFormField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah',
                      hintText: 'Contoh: 90000 atau 90.000',
                      prefixText: 'Rp ',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                    validator: (value) {
                      if (value!.isEmpty) return 'Wajib diisi';
                      if (_parseAmount(value) <= 0) return 'Jumlah harus lebih dari 0';
                      return null;
                    },
                    onSaved: (value) => amount = _parseAmount(value!),
                  ),
                  DropdownButtonFormField<String>(
                    value: type,
                    items: ['pemasukan', 'pengeluaran']
                        .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran'),
                    ))
                        .toList(),
                    onChanged: (value) => type = value!,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
                    onSaved: (value) => notes = value ?? '',
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Lokasi (Opsional)'),
                    onSaved: (value) => location = value ?? '',
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Metode Pembayaran (Opsional)'),
                    onSaved: (value) => method = value ?? '',
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Jam (Opsional)'),
                    onSaved: (value) => time = value ?? '',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                          child: Text(
                            'Tanggal: ${selectedDate.toIso8601String().substring(0, 10)}',
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  setState(() {
                    transactions.add(Transaction(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      category: category,
                      amount: amount,
                      type: type,
                      date: selectedDate.toIso8601String().substring(0, 10),
                      notes: notes,
                      location: location,
                      method: method,
                      time: time,
                    ));
                    _updateBalance();
                    _applyFilter(currentFilter);
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  String _calculatepemasukan() {
    double pemasukan = transactions
        .where((t) => t.type == 'pemasukan')
        .fold(0.0, (sum, t) => sum + t.amount);
    return pemasukan.toStringAsFixed(2);
  }

  String _calculatepengeluaran() {
    double pengeluaran = transactions
        .where((t) => t.type == 'pengeluaran')
        .fold(0.0, (sum, t) => sum + t.amount);
    return pengeluaran.toStringAsFixed(2);
  }

  void _updateBalance() {
    double pemasukan = double.parse(_calculatepemasukan());
    double pengeluaran = double.parse(_calculatepengeluaran());
    setState(() {
      balance = pemasukan - pengeluaran;
    });
  }

  void _showEditTransactionDialog(BuildContext context, Transaction transaction) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController(text: _formatCurrency(transaction.amount));
    String title = transaction.title;
    String category = transaction.category;
    double amount = transaction.amount;
    String type = (transaction.type == 'pemasukan' || transaction.type == 'pengeluaran')
        ? transaction.type
        : 'pengeluaran';
    DateTime selectedDate = DateTime.tryParse(transaction.date) ?? DateTime.now();
    String notes = transaction.notes;
    String location = transaction.location;
    String method = transaction.method;
    String time = transaction.time;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Transaksi'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(labelText: 'Judul'),
                    validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => title = value!,
                  ),
                  TextFormField(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                    onSaved: (value) => category = value!,
                  ),
                  TextFormField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah',
                      hintText: 'Contoh: 90000 atau 90.000',
                      prefixText: 'Rp ',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                    validator: (value) {
                      if (value!.isEmpty) return 'Wajib diisi';
                      if (_parseAmount(value) <= 0) return 'Jumlah harus lebih dari 0';
                      return null;
                    },
                    onSaved: (value) => amount = _parseAmount(value!),
                  ),
                  DropdownButtonFormField<String>(
                    value: type,
                    items: ['pemasukan', 'pengeluaran']
                        .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran'),
                    ))
                        .toList(),
                    onChanged: (value) => type = value!,
                  ),
                  TextFormField(
                    initialValue: notes,
                    decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
                    onSaved: (value) => notes = value ?? '',
                  ),
                  TextFormField(
                    initialValue: location,
                    decoration: const InputDecoration(labelText: 'Lokasi (Opsional)'),
                    onSaved: (value) => location = value ?? '',
                  ),
                  TextFormField(
                    initialValue: method,
                    decoration: const InputDecoration(labelText: 'Metode Pembayaran (Opsional)'),
                    onSaved: (value) => method = value ?? '',
                  ),
                  TextFormField(
                    initialValue: time,
                    decoration: const InputDecoration(labelText: 'Jam (Opsional)'),
                    onSaved: (value) => time = value ?? '',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                          child: Text(
                            'Tanggal: ${selectedDate.toIso8601String().substring(0, 10)}',
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  setState(() {
                    final index = transactions.indexWhere((t) => t.id == transaction.id);
                    transactions[index] = Transaction(
                      id: transaction.id,
                      title: title,
                      category: category,
                      amount: amount,
                      type: type,
                      date: selectedDate.toIso8601String().substring(0, 10),
                      notes: notes,
                      location: location,
                      method: method,
                      time: time,
                    );
                    _updateBalance();
                    _applyFilter(currentFilter);
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }
}