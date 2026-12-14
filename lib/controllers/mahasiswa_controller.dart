import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../models/mahasiswa.dart';

class MahasiswaController extends GetxController {
  var mahasiswaList = <Mahasiswa>[].obs;

  // Dijalankan di Chrome / web-server:
  final String apiUrl = 'http://127.0.0.1:8000/api/mahasiswa';
  // Dijalankan di emulator Android Studio, ganti dengan:
  // final String apiUrl = 'http://10.0.2.2:8000/api/mahasiswa';

  final Map<String, String> _headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  @override
  void onInit() {
    super.onInit();
    tangkapDataMahasiswa();
  }

  Future<void> tangkapDataMahasiswa() async {
    final response = await http.get(Uri.parse(apiUrl), headers: _headers);
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      mahasiswaList.value = data
          .map((item) => Mahasiswa.fromJson(item))
          .toList();
    } else {
      Get.snackbar('Error', 'Gagal ambil data mahasiswa');
    }
  }

  Future<bool> simpanMahasiswa(Mahasiswa mahasiswa) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: _headers,
        body: json.encode(mahasiswa.toJson()),
      );
      if (response.statusCode == 201) {
        mahasiswaList.add(Mahasiswa.fromJson(json.decode(response.body)));
        return true;
      } else {
        Get.snackbar(
          'Gagal simpan (${response.statusCode})',
          response.body,
          duration: const Duration(seconds: 10),
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error koneksi',
        e.toString(),
        duration: const Duration(seconds: 10),
      );
      return false;
    }
  }

  Future<void> ubahMahasiswa(int id, Mahasiswa mahasiswa) async {
    final response = await http.put(
      Uri.parse('$apiUrl/$id'),
      headers: _headers,
      body: json.encode(mahasiswa.toJson()),
    );
    if (response.statusCode == 200) {
      final index = mahasiswaList.indexWhere((m) => m.id == id);
      if (index != -1) {
        mahasiswaList[index] = Mahasiswa.fromJson(json.decode(response.body));
      }
    } else {
      Get.snackbar(
        'Error',
        'Gagal ubah data mahasiswa (${response.statusCode})',
      );
    }
  }

  Future<void> hapusMahasiswa(int id) async {
    final response = await http.delete(
      Uri.parse('$apiUrl/$id'),
      headers: _headers,
    );
    if (response.statusCode == 204) {
      mahasiswaList.removeWhere((m) => m.id == id);
    } else {
      Get.snackbar(
        'Error',
        'Gagal hapus data mahasiswa (${response.statusCode})',
      );
    }
  }
}
