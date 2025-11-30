import 'package:flutter/material.dart';
import 'package:p99/theme_provider.dart';
import 'package:provider/provider.dart';

// import file baru
import 'package:p99/user_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: "Theme + User Demo",
          theme: ThemeData.light(useMaterial3: true),
          darkTheme: ThemeData.dark(useMaterial3: true),
          themeMode: themeProvider.themeMode,
          home: const HomePage(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  String? _savedName;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final name = await UserPreferences.getUsername();
    setState(() {
      _savedName = name;
      if (name != null) {
        _nameController.text = name;
      }
    });
  }

  Future<void> _saveUsername() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await UserPreferences.saveUsername(name);
    setState(() {
      _savedName = name;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Username disimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan Tema & User")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Bagian username
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama pengguna',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _saveUsername,
              child: const Text('Simpan Nama'),
            ),
            const SizedBox(height: 10),
            Text(
              _savedName == null
                  ? 'Belum ada nama tersimpan'
                  : 'Nama tersimpan: $_savedName',
            ),

            const SizedBox(height: 40),

            // Bagian switch tema
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Mode Gelap", style: TextStyle(fontSize: 18)),
                Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    final provider = Provider.of<ThemeProvider>(
                      context,
                      listen: false,
                    );
                    provider.toggleTheme(value);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
