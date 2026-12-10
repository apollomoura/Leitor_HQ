import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'leitor_screen.dart';

void main() {
  runApp(const LeitorHqApp());
}

class LeitorHqApp extends StatelessWidget {
  const LeitorHqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu App de HQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _status = 'Nenhuma HQ selecionada';

  Future<void> _selecionarCbz() async {
    final resultado = await FilePicker.pickFiles(
      type: FileType.any,
    );

    if (resultado != null && resultado.single.path != null) {
      final arquivo = resultado.single;

      if (!arquivo.name.toLowerCase().endsWith('.cbz')) {
        setState(() {
          _status = 'Por favor, selecione um arquivo .cbz';
        });
        return;
      }

      setState(() {
        _status = 'Arquivo carregado: ${arquivo.name}';
      });
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LeitorScreen(
            caminhoArquivo: arquivo.path!,
            tituloHq: arquivo.name,
          ),
        ),
      );
    }
   } 
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leitor de HQs')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.menu_book_rounded, size: 80, color: Colors.amber),
              const SizedBox(height: 20),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _selecionarCbz,
                icon: const Icon(Icons.folder_open),
                label: const Text('Abrir arquivo .CBZ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
  