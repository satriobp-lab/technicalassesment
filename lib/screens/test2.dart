import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String name;
  final int year;
  final int month;
  final DateTime inputDate;

  Transaction({
    required this.id,
    required this.name,
    required this.year,
    required this.month,
    required this.inputDate,
  });
}

class Test2Screen extends StatefulWidget {
  const Test2Screen({Key? key}) : super(key: key);

  @override
  State<Test2Screen> createState() => _Test2ScreenState();
}

class _Test2ScreenState extends State<Test2Screen> {
  final List<Transaction> _transactionsDb = [
    Transaction(id: 'TX001', name: 'Pembelian Laptop', year: 2026, month: 5, inputDate: DateTime(2026, 5, 1)),
    Transaction(id: 'TX002', name: 'Sewa Kantor', year: 2026, month: 5, inputDate: DateTime(2026, 5, 4)),
    Transaction(id: 'TX003', name: 'Membeli Meja', year: 2026, month: 6, inputDate: DateTime(2026, 6, 1)),
    Transaction(id: 'TX004', name: 'Internet Bulanan', year: 2026, month: 6, inputDate: DateTime(2026, 6, 2)),
    Transaction(id: 'TX005', name: 'Listrik Kantor', year: 2026, month: 5, inputDate: DateTime(2026, 5, 12)),
  ];

  final _nameController = TextEditingController();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  final List<String> _monthsName = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  void _addTransaction() {
    if (_nameController.text.trim().isEmpty) return;

    setState(() {
      _transactionsDb.add(
        Transaction(
          id: 'TX00${_transactionsDb.length + 1}',
          name: _nameController.text.trim(),
          year: _selectedYear,
          month: _selectedMonth,
          inputDate: DateTime.now(),
        ),
      );
      _nameController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi berhasil ditambahkan!'),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  String _calculateSequenceNumber(Transaction targetTx) {
    List<Transaction> filteredGroup = _transactionsDb.where((tx) {
      return tx.year == targetTx.year && tx.month == targetTx.month;
    }).toList();

    filteredGroup.sort((a, b) => a.inputDate.compareTo(b.inputDate));

    int indexInGroup = filteredGroup.indexWhere((tx) => tx.id == targetTx.id);
    int sequence = indexInGroup + 1;

    String monthStr = targetTx.month.toString().padLeft(2, '0');
    String seqStr = sequence.toString().padLeft(3, '0');

    return 'TRX/${targetTx.year}/$monthStr/$seqStr';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sortedTxToShow = List<Transaction>.from(_transactionsDb);
    sortedTxToShow.sort((a, b) => b.inputDate.compareTo(a.inputDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test 2: Reset No Urut'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Input Transaksi Baru',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Transaksi',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedMonth,
                            decoration: InputDecoration(
                              labelText: 'Bulan',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              isDense: true,
                            ),
                            items: List.generate(12, (index) {
                              return DropdownMenuItem(
                                value: index + 1,
                                child: Text(_monthsName[index]),
                              );
                            }),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedMonth = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedYear,
                            decoration: InputDecoration(
                              labelText: 'Tahun',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              isDense: true,
                            ),
                            items: [2025, 2026, 2027].map((yr) {
                              return DropdownMenuItem(
                                value: yr,
                                child: Text(yr.toString()),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedYear = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addTransaction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Simpan Transaksi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Daftar Semua Transaksi di DB',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedTxToShow.length,
              itemBuilder: (context, index) {
                final tx = sortedTxToShow[index];
                final String autoNoUrut = _calculateSequenceNumber(tx);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Grup Input: ${_monthsName[tx.month - 1]} ${tx.year}',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.amber[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber[200]!),
                        ),
                        child: Text(
                          autoNoUrut,
                          style: TextStyle(
                            color: Colors.amber[900],
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}