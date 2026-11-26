import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pr2_mobile/data/repo/barang_repo.dart';
import 'package:pr2_mobile/model/barang.dart';

class BarangController extends GetxController {
  final BarangRepo repo;

  BarangController({required this.repo});

  final RxList<Barang> listBarang = <Barang>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    getBarang();
  }

  Future<void> getBarang() async {
    isLoading.value = true;
    try {
      final data = await repo.getAll();
      listBarang.assignAll(data);
    } catch (e) {
      _showMessage('Error', 'Failed to fetch data: $e', Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> tambahBarang(Barang barang) async {
    try {
      await repo.insert(barang);
      await getBarang();

      _showMessage(
        'Success',
        'Data ${barang.nama} successfully added',
        Colors.green,
      );

      return true;
    } catch (e) {
      _showMessage(
        'Error',
        'Failed to add data: $e',
        Colors.red,
      );
      return false;
    }
  }

  Future<bool> ubahBarang(Barang barang) async {
    try {
      final jumlahBaris = await repo.update(barang);

      if (jumlahBaris > 0) {
        await getBarang();

        _showMessage(
          'Success',
          'Data ${barang.nama} successfully updated',
          Colors.green,
        );

        return true;
      } else {
        _showMessage(
          'Info',
          'Data barang not found',
          Colors.orange,
        );

        return false;
      }
    } catch (e) {
      _showMessage(
        'Error',
        'Failed to update data: $e',
        Colors.red,
      );

      return false;
    }
  }

  Future<void> hapusBarang(int id, String nama) async {
    try {
      final jumlahBaris = await repo.delete(id);
      if (jumlahBaris > 0) {
        await getBarang();
        _showMessage(
            'Success', 'Data $nama successfully deleted', Colors.green);
      } else {
        _showMessage('Info', 'Data barang not found', Colors.orange);
      }
    } catch (e) {
      _showMessage('Error', 'Failed to delete data: $e', Colors.red);
    }
  }

  void _showMessage(String title, String message, Color color) {
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }
}
