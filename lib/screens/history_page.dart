import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/sleep_data.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<SleepData> sleepList = [];

  @override
  void initState() {
    super.initState();
    _loadSleepData();
  }

  Future<void> _loadSleepData() async {
    final db = DBHelper();
    final data = await db.getAllSleepData();
    setState(() {
      sleepList = data.reversed.toList(); // urut dari terbaru
    });
  }

  Future<void> _deleteSleepData(int id) async {
    final db = DBHelper();
    final dbConn = await db.database;
    await dbConn.delete('sleep_data', where: 'id = ?', whereArgs: [id]);
    _loadSleepData(); // refresh tampilan
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Tidur")),
      body: sleepList.isEmpty
          ? const Center(
              child: Text(
                "Belum ada data tidur tersimpan.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: sleepList.length,
              itemBuilder: (context, index) {
                final item = sleepList[index];
                return Dismissible(
                  key: ValueKey(item.id),
                  background: Container(
                    color: Colors.redAccent,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Hapus Data"),
                        content: const Text(
                          "Apakah kamu yakin ingin menghapus data ini?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text("Batal"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text("Hapus"),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (_) async {
                    await _deleteSleepData(item.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Data berhasil dihapus."),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.nightlight_round,
                        color: Colors.indigo,
                      ),
                      title: Text(
                        "${item.sleepTime} → ${item.wakeTime}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text("Durasi: ${item.duration}"),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _deleteSleepData(item.id!),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
