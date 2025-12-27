import 'package:flutter/material.dart';
import '../../services/seed_service.dart';

class SeedScreen extends StatefulWidget {
  const SeedScreen({super.key});

  @override
  State<SeedScreen> createState() => _SeedScreenState();
}

class _SeedScreenState extends State<SeedScreen> {
  bool loading = false;
  String msg = "Chưa seed";

  Future<void> _seed() async {
    setState(() {
      loading = true;
      msg = "Đang tạo dữ liệu...";
    });

    try {
      await SeedService.instance.seedAll();
      setState(() => msg = "✅ Seed xong! (patients>=5, doctors>=8, appointments>=12)");
    } catch (e) {
      setState(() => msg = "❌ Lỗi: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Seed Database")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(msg),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: loading ? null : _seed,
              child: loading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                  : const Text("Tạo dữ liệu Firestore (1 lần)"),
            ),
            const SizedBox(height: 10),
            const Text("Login mẫu sau seed: p1@gmail.com / 0901000001", style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
