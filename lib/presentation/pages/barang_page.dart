import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pr2_mobile/presentation/controller/barang_controller.dart';
import 'package:pr2_mobile/model/barang.dart';

class BarangPage extends StatelessWidget {
  const BarangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BarangController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Warehouse for Goods'),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'List of Items',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.listBarang.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.listBarang.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.getBarang,
                    child: ListView(
                      children: const [
                        SizedBox(height: 140),
                        Icon(Icons.inventory_2_sharp,
                            size: 64, color: Color.fromARGB(255, 73, 73, 73)),
                        SizedBox(height: 12),
                        Center(
                            child: Text('No item data available',
                                style: TextStyle(color: Colors.grey))),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.getBarang,
                  child: ListView.builder(
                    itemCount: controller.listBarang.length,
                    itemBuilder: (context, index) {
                      final barang = controller.listBarang[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text('${index + 1}'),
                          ),
                          title: Text(
                            barang.nama,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Price: ${_formatRupiah(barang.harga)}\nStock: ${barang.stok}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showBarangForm(context, controller,
                                    barang: barang);
                              } else if (value == 'delete') {
                                _confirmDelete(context, controller, barang);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Edit'),
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  title: Text('Delete',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBarangForm(context, controller),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  Future<void> _showBarangForm(
    BuildContext context,
    BarangController controller, {
    Barang? barang,
  }) async {
    final data = await showDialog<Barang>(
      context: context,
      builder: (dialogContext) {
        return BarangFormDialog(barang: barang);
      },
    );

    // Jika Cancel, tidak ada proses penyimpanan.
    if (data == null) return;

    // Simpan setelah dialog benar-benar ditutup.
    if (barang == null) {
      await controller.tambahBarang(data);
    } else {
      await controller.ubahBarang(data);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BarangController controller,
    Barang barang,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Item'),
        content:
            Text('Are you sure you want to delete the item "${barang.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && barang.id != null) {
      await controller.hapusBarang(barang.id!, barang.nama);
    }
  }

  // String? _validateNumber(String? value, String label) {
  //   if (value == null || value.trim().isEmpty) {
  //     return '$label is required';
  //   }
  //   final number = int.tryParse(value.trim());
  //   if (number == null || number < 0) {
  //     return '$label must be a number 0 or greater';
  //   }
  //   return null;
  // }

  String _formatRupiah(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }
    return 'Rp ${buffer.toString()}';
  }
}

class BarangFormDialog extends StatefulWidget {
  final Barang? barang;

  const BarangFormDialog({
    super.key,
    this.barang,
  });

  @override
  State<BarangFormDialog> createState() => _BarangFormDialogState();
}

class _BarangFormDialogState extends State<BarangFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController namaController;
  late final TextEditingController hargaController;
  late final TextEditingController stokController;

  @override
  void initState() {
    super.initState();

    namaController = TextEditingController(
      text: widget.barang?.nama ?? '',
    );

    hargaController = TextEditingController(
      text: widget.barang?.harga.toString() ?? '',
    );

    stokController = TextEditingController(
      text: widget.barang?.stok.toString() ?? '',
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  String? validateNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }

    final number = int.tryParse(value.trim());

    if (number == null || number < 0) {
      return '$label must be a number 0 or greater';
    }

    return null;
  }

  void saveBarang() {
    if (!_formKey.currentState!.validate()) return;

    final data = Barang(
      id: widget.barang?.id,
      nama: namaController.text.trim(),
      harga: int.parse(hargaController.text.trim()),
      stok: int.parse(stokController.text.trim()),
    );

    // Tutup dialog dan kembalikan data ke halaman.
    Navigator.of(context).pop(data);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.barang == null ? 'Add Item' : 'Edit Item',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Item name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => validateNumber(value, 'Price'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: stokController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => validateNumber(value, 'Stock'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saveBarang,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
