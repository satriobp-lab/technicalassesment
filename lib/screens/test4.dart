import 'package:flutter/material.dart';

class TreeNode {
  final String id;
  String name;
  String? parentId;

  TreeNode({
    required this.id,
    required this.name,
    this.parentId,
  });
}

class Test4Screen extends StatefulWidget {
  const Test4Screen({Key? key}) : super(key: key);

  @override
  State<Test4Screen> createState() => _Test4ScreenState();
}

class _Test4ScreenState extends State<Test4Screen> {
  final List<TreeNode> _visualNodesDb = [
    TreeNode(id: 'N1', name: 'Sistem Root'),
    TreeNode(id: 'N2', name: 'Dokumen Penting', parentId: 'N1'),
    TreeNode(id: 'N3', name: 'Foto Liburan.png', parentId: 'N2'),
    TreeNode(id: 'N4', name: 'Unduhan', parentId: 'N1'),
    TreeNode(id: 'N5', name: 'File Projek Flutter', parentId: 'N4'),
  ];

  final _nodeNameController = TextEditingController();
  String? _parentSelectId;

  // Cascade Delete rekursif
  void _recursiveDelete(String nodeId) {
    final children = _visualNodesDb.where((n) => n.parentId == nodeId).toList();
    for (var child in children) {
      _recursiveDelete(child.id);
    }
    _visualNodesDb.removeWhere((n) => n.id == nodeId);
  }

  bool _isDescendant(String currentNodeId, String? potentialParentId) {
    if (potentialParentId == null) return false;
    if (potentialParentId == currentNodeId) return true;

    final parent = _visualNodesDb.firstWhere(
          (n) => n.id == potentialParentId,
      orElse: () => TreeNode(id: '', name: ''),
    );

    if (parent.id.isEmpty) return false;
    return _isDescendant(currentNodeId, parent.parentId);
  }

  List<Widget> _buildTreeView(String? parentId, double depth) {
    final List<TreeNode> children = _visualNodesDb.where((n) => n.parentId == parentId).toList();

    List<Widget> treeWidgets = [];

    for (var child in children) {
      treeWidgets.add(
        Padding(
          padding: EdgeInsets.only(left: depth * 24.0),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Icon(
                  child.parentId == null ? Icons.folder_copy : Icons.subdirectory_arrow_right,
                  color: child.parentId == null ? Colors.amber[800] : Colors.blueGrey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        'ID: ${child.id}',
                        style: TextStyle(color: Colors.grey[500], fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.swap_horiz, color: Colors.blue, size: 20),
                  tooltip: 'Ubah Parent',
                  onPressed: () => _showChangeParentDialog(child),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  tooltip: 'Hapus Cascade',
                  onPressed: () {
                    setState(() {
                      _recursiveDelete(child.id);
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      );

      treeWidgets.addAll(_buildTreeView(child.id, depth + 1));
    }

    return treeWidgets;
  }

  void _showChangeParentDialog(TreeNode targetNode) {
    String? tempParent = targetNode.parentId;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Pindahkan ${targetNode.name}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pilih parent baru. Node anak di bawahnya akan otomatis mengikuti jalur ini.'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: tempParent,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Parent Baru',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Set sebagai Root (Null)'),
                      ),
                      ..._visualNodesDb
                          .where((n) => n.id != targetNode.id && !_isDescendant(targetNode.id, n.id))
                          .map((node) {
                        return DropdownMenuItem<String>(
                          value: node.id,
                          child: Text(
                            node.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (val) {
                      setDialogState(() => tempParent = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      targetNode.parentId = tempParent;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                )
              ],
            );
          },
        );
      },
    );
  }

  void _addNewNode() {
    if (_nodeNameController.text.trim().isEmpty) return;

    setState(() {
      int maxId = 0;
      for (var node in _visualNodesDb) {
        final String numOnly = node.id.replaceAll(RegExp(r'[^0-9]'), '');
        final int parsed = int.tryParse(numOnly) ?? 0;
        if (parsed > maxId) {
          maxId = parsed;
        }
      }

      final newId = 'N${maxId + 1}'; // return Unique ID
      _visualNodesDb.add(
        TreeNode(
          id: newId,
          name: _nodeNameController.text.trim(),
          parentId: _parentSelectId,
        ),
      );
      _nodeNameController.clear();
      _parentSelectId = null;
    });
  }

  @override
  void dispose() {
    _nodeNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test 4: Struktur Hierarki'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                border: Border.all(color: Colors.purple[100]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.dashboard_customize_rounded, color: Colors.purple),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Uji Coba: Tambah item atau pindahkan parent secara real-time. Jika folder dihapus, seluruh anak di dalam struktur akan ikut terhapus.',
                      style: TextStyle(color: Colors.purple, fontSize: 13, height: 1.3),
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
                    const Text(
                      'Tambah Item Hierarki Baru',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nodeNameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Item',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _parentSelectId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Pilih Parent (Kosongkan jika Root)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        isDense: true,
                      ),
                      items: _visualNodesDb.map((node) {
                        return DropdownMenuItem<String>(
                          value: node.id,
                          child: Text(
                            node.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _parentSelectId = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addNewNode,
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Item'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Visualisasi Struktur Pohon (Tree View)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ..._buildTreeView(null, 0),
          ],
        ),
      ),
    );
  }
}