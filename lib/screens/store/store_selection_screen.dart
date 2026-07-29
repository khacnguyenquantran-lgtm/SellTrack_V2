import 'package:flutter/material.dart';
import '../home/home_screen.dart';

class StoreSelectionScreen extends StatefulWidget {
  const StoreSelectionScreen({super.key});

  @override
  State<StoreSelectionScreen> createState() =>
      _StoreSelectionScreenState();
}

class _StoreSelectionScreenState
    extends State<StoreSelectionScreen> {

  int selectedStore = -1;

  final List<String> stores = [
    "GO! Nguyễn Kiệm",
    "Co.opmart Rạch Miễu",
    "WinMart Nguyễn Văn Trỗi",
    "Bách Hóa Xanh Phan Đăng Lưu",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Store"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const SizedBox(height: 20),

            const Text(
              "Choose your store",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            ...List.generate(
              stores.length,
              (index) => ListTile(
                leading: const Icon(Icons.store),
                title: Text(stores[index]),
                selected: selectedStore == index,
                trailing: selectedStore == index
                    ? const Icon(Icons.check_circle,
                        color: Colors.green)
                    : const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  setState(() {
                    selectedStore = index;
                  });

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeScreen(
                        storeName: stores[index],
                      ),
                    ),
                  );
                },
              ),
            ),

          ],
        ),
      ),
    );
  }
}