import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/sleep_data.dart';

class AddSleepPage extends StatefulWidget {
  const AddSleepPage({super.key});

  @override
  _AddSleepPageState createState() => _AddSleepPageState();
}

class _AddSleepPageState extends State<AddSleepPage> {
  TimeOfDay? sleepTime;
  TimeOfDay? wakeTime;
  Duration? duration;

  // 🔹 Fungsi rekomendasi otomatis
  String getRecommendation(Duration dur) {
    if (dur.inHours < 6) {
      return "Tidurmu terlalu singkat. Cobalah tidur lebih awal agar tubuh lebih segar 🌙";
    } else if (dur.inHours >= 6 && dur.inHours < 8) {
      return "Durasi tidurmu cukup, tapi bisa ditingkatkan jadi 7–9 jam 👍";
    } else if (dur.inHours >= 8 && dur.inHours <= 9) {
      return "Tidurmu ideal! Pertahankan pola tidur yang baik 💪";
    } else {
      return "Tidur terlalu lama bisa bikin tubuh lemas. Cobalah bangun lebih awal ☀️";
    }
  }

  Future<void> _pickTime(bool isSleep) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isSleep) {
          sleepTime = picked;
        } else {
          wakeTime = picked;
        }
        _calculateDuration();
      });
    }
  }

  void _calculateDuration() {
    if (sleepTime != null && wakeTime != null) {
      final now = DateTime.now();
      final sleepDate = DateTime(
        now.year,
        now.month,
        now.day,
        sleepTime!.hour,
        sleepTime!.minute,
      );
      var wakeDate = DateTime(
        now.year,
        now.month,
        now.day,
        wakeTime!.hour,
        wakeTime!.minute,
      );

      // Jika jam bangun lebih kecil dari jam tidur (lewat tengah malam)
      if (wakeDate.isBefore(sleepDate)) {
        wakeDate = wakeDate.add(Duration(days: 1));
      }

      setState(() {
        duration = wakeDate.difference(sleepDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tambah Data Tidur")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: () => _pickTime(true),
              child: Text("Pilih Waktu Tidur"),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _pickTime(false),
              child: Text("Pilih Waktu Bangun"),
            ),
            SizedBox(height: 20),
            if (sleepTime != null && wakeTime != null && duration != null)
              Column(
                children: [
                  Text("Tidur: ${sleepTime!.format(context)}"),
                  Text("Bangun: ${wakeTime!.format(context)}"),
                  Text(
                    "Durasi: ${duration!.inHours} jam ${duration!.inMinutes % 60} menit",
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (duration != null &&
                          sleepTime != null &&
                          wakeTime != null) {
                        // 🔹 Simpan ke database SQLite
                        final db = DBHelper();
                        final data = SleepData(
                          sleepTime: sleepTime!.format(context),
                          wakeTime: wakeTime!.format(context),
                          duration:
                              "${duration!.inHours} jam ${duration!.inMinutes % 60} menit",
                        );

                        await db.insertSleepData(data);

                        // 🔹 Rekomendasi otomatis
                        String rec = getRecommendation(duration!);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(rec),
                            duration: Duration(seconds: 4),
                          ),
                        );

                        // 🔹 Kembali ke halaman utama
                        Navigator.pop(context);
                      }
                    },
                    child: Text("Simpan"),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
