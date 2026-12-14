import 'package:flutter/material.dart';
import '../controllers/matakuliah_controller.dart';
import '../models/mata_kuliah.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MatakuliahView extends StatefulWidget {
  const MatakuliahView({super.key});

  @override
  State<MatakuliahView> createState() => _MataKuliahListState();
}

class _MataKuliahListState extends State<MatakuliahView> {
  late Future<List<MataKuliah>> futureMataKuliah;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = ApiService().fetchMataKuliah();
  }

  void _refresh() {
    setState(() {
      futureMataKuliah = ApiService().fetchMataKuliah();
    });
  }

  Future<void> generatePdf(List<MataKuliah> mataKuliahs) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          children: [
            pw.Text(
              'Laporan Mata Kuliah',
              style: pw.TextStyle(fontSize: 24),
            ),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Kode', 'Mata Kuliah', 'SKS', 'Semester'],
              data: mataKuliahs.map((m) {
                return [
                  m.kode,
                  m.matakuliah,
                  m.sks.toString(),
                  m.semester.toString(),
                ];
              }).toList(),
            ),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}

  // Form tambah (mataKuliah == null) atau ubah (mataKuliah ada isinya)
  Future<void> _showForm(BuildContext context, {MataKuliah? mataKuliah}) {
    final kodeController = TextEditingController(text: mataKuliah?.kode);
    final matakuliahController =
        TextEditingController(text: mataKuliah?.matakuliah);
    final sksController = TextEditingController(
        text: mataKuliah != null ? mataKuliah.sks.toString() : '');
    final semesterController = TextEditingController(
        text: mataKuliah != null ? mataKuliah.semester.toString() : '');

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
              mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: const InputDecoration(labelText: 'Kode'),
                ),
                TextField(
                  controller: matakuliahController,
                  decoration:
                      const InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                TextField(
                  controller: sksController,
                  decoration: const InputDecoration(labelText: 'SKS'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: semesterController,
                  decoration: const InputDecoration(labelText: 'Semester'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (mataKuliah == null) {
                  // Tambah data
                  ApiService()
                      .createMataKuliah(MataKuliah(
                    id: 0,
                    kode: kodeController.text,
                    matakuliah: matakuliahController.text,
                    sks: int.parse(sksController.text),
                    semester: int.parse(semesterController.text),
                  ))
                      .then((_) {
                    Navigator.of(context).pop();
                    _refresh();
                  });
                } else {
                  // Ubah data
                  ApiService()
                      .updateMataKuliah(
                    mataKuliah.id,
                    MataKuliah(
                      id: mataKuliah.id,
                      kode: kodeController.text,
                      matakuliah: matakuliahController.text,
                      sks: int.parse(sksController.text),
                      semester: int.parse(semesterController.text),
                    ),
                  )
                      .then((_) {
                    Navigator.of(context).pop();
                    _refresh();
                  });
                }
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMataKuliah(int id) async {
    await ApiService().deleteMataKuliah(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () async {
              List<MataKuliah> mataKuliahs = await futureMataKuliah;
              await generatePdf(mataKuliahs);
            },
          ),
        ],

      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: futureMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data mata kuliah kosong'));
          }

          List<MataKuliah> mataKuliahs = snapshot.data!;
          return ListView.builder(
            itemCount: mataKuliahs.length,
            itemBuilder: (context, index) {
              final mk = mataKuliahs[index];
              return ListTile(
                title: Text(mk.matakuliah),
                subtitle: Text('Kode: ${mk.kode}, SKS: ${mk.sks}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showForm(context, mataKuliah: mk),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteMataKuliah(mk.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}