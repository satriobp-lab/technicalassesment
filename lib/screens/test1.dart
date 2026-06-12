import 'package:flutter/material.dart';

class Test1Screen extends StatefulWidget {
  const Test1Screen({Key? key}) : super(key: key);

  @override
  State<Test1Screen> createState() => _Test1ScreenState();
}

class _Test1ScreenState extends State<Test1Screen> {
  final List<String> _databaseNames = [
    'Ahmad Subarjo',
    'Budi Santoso',
    'Chandra Wijaya',
    'Andi Wijaya',
    'Agus Setiawan',
    'Bambang Pamungkas',
    'Dewi Sartika',
    'Eko Prasetyo',
    'Fajar Ramadhan',
    'Deni Haris',
    'Cici Paramida',
    'Gilang Dirga',
    'Hendra Kurniawan',
    'Irfan Bachdim',
    'Joko Widodo',
    'Hana Pertiwi',
    'Zulkifli Hasan',
    'Yusuf Mansur',
  ];

  late Map<String, List<String>> _groupedNames;
  late List<String> _sortedKeys;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _processNames();
  }

  void _processNames() {
    final List<String> dynamicAlphabets = List.generate(
      26,
          (index) => String.fromCharCode(65 + index), // 65 adalah kode ASCII untuk 'A'
    );

    final Map<String, List<String>> temporaryGroups = {
      for (var letter in dynamicAlphabets) letter: []
    };

    for (var name in _databaseNames) {
      if (name.trim().isEmpty) continue;

      final String firstLetter = name.trim()[0].toUpperCase();

      if (_searchQuery.isNotEmpty &&
          !name.toLowerCase().contains(_searchQuery.toLowerCase())) {
        continue;
      }

      if (temporaryGroups.containsKey(firstLetter)) {
        temporaryGroups[firstLetter]!.add(name);
      }
    }

    temporaryGroups.forEach((key, list) {
      list.sort((a, b) => a.compareTo(b));
    });

    final List<String> sortedKeys = temporaryGroups.keys.toList()..sort();

    setState(() {
      _groupedNames = temporaryGroups;
      _sortedKeys = sortedKeys;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test 1: Daftar Nama'),
      ),
      body: Column(
        children: [
          // Kolom Pencarian
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                _searchQuery = value;
                _processNames();
              },
              decoration: InputDecoration(
                hintText: 'Cari nama...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[100]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.indigo, width: 1.5),
                ),
              ),
            ),
          ),

          // Daftar Alfabet Utama (Tetap Menampilkan A-Z)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _sortedKeys.length,
              itemBuilder: (context, index) {
                final String alphabet = _sortedKeys[index];
                final List<String> names = _groupedNames[alphabet]!;

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Alfabet
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withOpacity(0.08),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Text(
                          alphabet,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                      names.isEmpty
                          ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, size: 16, color: Colors.grey[400]),
                            const SizedBox(width: 8),
                            Text(
                              'Tidak ada data nama',
                              style: TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: names.length,
                        separatorBuilder: (context, i) => Divider(
                          color: Colors.grey[100],
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                        ),
                        itemBuilder: (context, nameIndex) {
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.grey[100],
                              child: Text(
                                names[nameIndex][0],
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            title: Text(
                              names[nameIndex],
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}