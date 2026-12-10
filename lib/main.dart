import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hq_model.dart';
import 'leitor_screen.dart';

void main() {
  runApp(const LeitorHqApp());
}

class LeitorHqApp extends StatelessWidget {
  const LeitorHqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leitor de HQs',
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
  List<HqModel> _biblioteca = [];
  bool _importando = false;

  @override
  void initState() {
    super.initState();
    _carregarBiblioteca();
  }

  Future<void> _carregarBiblioteca() async {
    final prefs = await SharedPreferences.getInstance();
    final listaSalva = prefs.getStringList('biblioteca_hqs') ?? [];
    setState(() {
      _biblioteca = listaSalva
          .map((item) => HqModel.fromJson(jsonDecode(item)))
          .toList();
    });
  }

  Future<void> _salvarBiblioteca() async {
    final prefs = await SharedPreferences.getInstance();
    final listaTexto =
        _biblioteca.map((hq) => jsonEncode(hq.toJson())).toList();
    await prefs.setStringList('biblioteca_hqs', listaTexto);
  }

  Future<void> _adicionarHq() async {
    final resultado = await FilePicker.pickFiles(type: FileType.any);
    if (resultado == null || resultado.single.path == null) return;

    final arquivo = resultado.single;
    final nome = arquivo.name.toLowerCase();

    if (!nome.endsWith('.cbz') && !nome.endsWith('.zip')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um arquivo .cbz ou .zip')),
      );
      return;
    }

    setState(() => _importando = true);

    try {
      final dirApp = await getApplicationDocumentsDirectory();
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      final destinoCbz = '${dirApp.path}/$id.cbz';
      await File(arquivo.path!).copy(destinoCbz);

      final bytes = await File(destinoCbz).readAsBytes();
      final zip = ZipDecoder().decodeBytes(bytes);

      final imagens = zip.where((f) {
        final n = f.name.toLowerCase();
        return f.isFile &&
            (n.endsWith('.jpg') ||
                n.endsWith('.jpeg') ||
                n.endsWith('.png') ||
                n.endsWith('.webp'));
      }).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

      if (imagens.isEmpty) {
        throw Exception('Nenhuma imagem válida encontrada.');
      }

      final destinoCapa = '${dirApp.path}/capa_$id.jpg';
      await File(destinoCapa).writeAsBytes(imagens.first.content as List<int>);

      final novaHq = HqModel(
        id: id,
        titulo: arquivo.name.replaceAll(RegExp(r'\.(cbz|zip)$', caseSensitive: false), ''),
        caminhoArquivo: destinoCbz,
        caminhoCapa: destinoCapa,
        totalPaginas: imagens.length,
      );

      setState(() {
        _biblioteca.insert(0, novaHq);
      });
      await _salvarBiblioteca();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao importar HQ: $e')),
      );
    } finally {
      if (mounted) setState(() => _importando = false);
    }
  }

  void _abrirHq(HqModel hq) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeitorScreen(
          caminhoArquivo: hq.caminhoArquivo,
          tituloHq: hq.titulo,
          paginaInicial: hq.paginaAtual,
          onPaginaAlterada: (novaPagina) {
            setState(() {
              hq.paginaAtual = novaPagina;
            });
            _salvarBiblioteca();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Estante'),
      ),
      body: _importando
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Importando HQ e gerando capa...'),
                ],
              ),
            )
          : _biblioteca.isEmpty
              ? const Center(
                  child: Text(
                    'Sua estante está vazia.\nToque no + para adicionar uma HQ .cbz',
                    textAlign: TextAlign.center,
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _biblioteca.length,
                  itemBuilder: (context, index) {
                    final hq = _biblioteca[index];
                    return GestureDetector(
                      onTap: () => _abrirHq(hq),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Image.file(
                                File(hq.caminhoCapa),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hq.titulo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Pág. ${hq.paginaAtual + 1} de ${hq.totalPaginas}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _importando ? null : _adicionarHq,
        child: const Icon(Icons.add),
      ),
    );
  }
}