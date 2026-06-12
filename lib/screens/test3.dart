import 'package:flutter/material.dart';

class Node {
  final String id;
  String name;
  String? parentId;

  Node({
    required this.id,
    required this.name,
    this.parentId,
  });
}

class Test3Screen extends StatefulWidget {
  const Test3Screen({Key? key}) : super(key: key);

  @override
  State<Test3Screen> createState() => _Test3ScreenState();
}

class _Test3ScreenState extends State<Test3Screen> {
  final List<Node> _nodesDb = [
    Node(id: 'N01', name: 'Utama (Root)'),
    Node(id: 'N02', name: 'Sub Folder A', parentId: 'N01'),
    Node(id: 'N03', name: 'File Projek.dart', parentId: 'N02'),
    Node(id: 'N04', name: 'Sub Folder B', parentId: 'N01'),
  ];

  final _nameController = TextEditingController();
  String? _selectedParentId;
  Node? _editingNode;

  String _calculateFullPath(Node node) {
    if (node.parentId == null) {
      return node.name;
    }

    final parent = _nodesDb.firstWhere(
          (n) => n.id == node.parentId,
      orElse: () => Node(id: '', name: 'Unknown'),
    );

    if (parent.id.isEmpty) {
      return node.name;
    }

    return '${_calculateFullPath(parent)} ➔ ${node.name}';
  }

  void _saveNode() {
    if (_nameController.text.trim().isEmpty) return;

    setState(() {
      if (_editingNode == null) {
        final newId = 'N0${_nodesDb.length + 1}';
        _nodesDb.add(
          Node(
            id: newId,
            name: _nameController.text.trim(),
            parentId: _selectedParentId,
          ),
        );
      } else {
        _editingNode!.name = _nameController.text.trim();
        _editingNode!.parentId = _selectedParentId;
        _editingNode = null;
      }
      _nameController.clear();
      _selectedParentId = null;
    });
  }

  void _deleteNodeCascade(String nodeId) {
    final children = _nodesDb.where((n) => n.parentId == nodeId).toList();

    for (var child in children) {
      _deleteNodeCascade(child.id);
    }

    _nodesDb.removeWhere((n) => n.id == nodeId);
  }

  void _triggerDelete(String nodeId) {
    setState(() {
      _deleteNodeCascade(nodeId);
      if (_editingNode?.id == nodeId) {
        _editingNode = null;
        _nameController.clear();
        _selectedParentId = null;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Node dan seluruh keturunannya berhasil dihapus!'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test 3: Tree Path Kalkulator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.indigo[50],
                border: Border.all(color: Colors.indigo[100]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.indigo),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Logika: Database hanya menyimpan id parent (tidak menyimpan full path). Full path dihitung on-the-fly secara dinamis.',
                      style: TextStyle(color: Colors.indigo[900], fontSize: 13, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _editingNode == null ? 'Buat Node Baru' : 'Ubah Node / Parent',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Node / Folder',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: _selectedParentId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Pilih Parent (Kosongkan jika Root)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                      ),
                      items: _nodesDb
                          .where((n) => _editingNode == null || n.id != _editingNode!.id)
                          .map((node) {
                        return DropdownMenuItem<String>(
                          value: node.id,
                          child: Text(
                            node.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedParentId = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saveNode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text(
                              _editingNode == null ? 'Simpan' : 'Perbarui Hubungan',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (_editingNode != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _editingNode = null;
                                  _nameController.clear();
                                  _selectedParentId = null;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[200],
                                foregroundColor: Colors.grey[800],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text(
                                'Batal',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Tabel Flat View DB & Kalkulasi Path',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _nodesDb.isEmpty
                ? const Center(child: Text('Tidak ada data node.'))
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _nodesDb.length,
              itemBuilder: (context, index) {
                final node = _nodesDb[index];
                final fullPathCalculated = _calculateFullPath(node);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Expanded(
                            child: Text(
                              'ID: ${node.id} - Name: ${node.name}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _editingNode = node;
                                    _nameController.text = node.name;
                                    _selectedParentId = node.parentId;
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                onPressed: () => _triggerDelete(node.id),
                              ),
                            ],
                          )
                        ],
                      ),
                      const Divider(height: 12),
                      Text(
                        'Parent ID di DB: ${node.parentId ?? "NULL (Root)"}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 12, color: Colors.black),
                          children: [
                            const TextSpan(
                              text: 'Calculated Path: ',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                            TextSpan(text: fullPathCalculated),
                          ],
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