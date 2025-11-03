import 'package:flutter/material.dart';
import 'add_sleep_page.dart';
import 'history_page.dart';
import '../database/db_helper.dart';
import '../models/sleep_data.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  SleepData? lastSleep;

  @override
  void initState() {
    super.initState();
    _loadLastSleep();
  }

  Future<void> _loadLastSleep() async {
    final db = DBHelper();
    final allData = await db.getAllSleepData();
    if (allData.isNotEmpty) {
      setState(() {
        lastSleep = allData.last; // ambil data terakhir
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sleep Tracker 🛌")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔹 Card Data Tidur Terakhir
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Terakhir Tidur",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (lastSleep != null) ...[
                      Text(
                        "${lastSleep!.sleepTime} → ${lastSleep!.wakeTime}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Durasi: ${lastSleep!.duration}",
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                    ] else ...[
                      const Text(
                        "Belum ada data tidur",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 Tombol Navigasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AddSleepPage()),
                    );
                    _loadLastSleep(); // reload setelah tambah data
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Tambah Data"),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => HistoryPage()),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: const Text("Riwayat"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
