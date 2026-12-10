import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:archive/archive.dart';

class LeitorScreen extends StatefulWidget {
  final String caminhoArquivo;
  final String tituloHq;

  const LeitorScreen({
    super.key,
    required this.caminhoArquivo,
    required this.tituloHq,
  });

  @override
  State<LeitorScreen> createState() => _LeitorScreenState();
}
class _LeitorScreenState extends State<LeitorScreen> {
  List<Uint8List> _paginas = [];
  bool _carregando = true;
  int _paginaAtual = 0;

  @override
  void initState() {
    super.initState();
    _extrairPaginas();
  }

  Future<void> _extrairPaginas() async {
    final bytes = await File(widget.caminhoArquivo).readAsBytes();
    final arquivoZip = ZipDecoder().decodeBytes(bytes);

    final arquivosImagem = arquivoZip.where((arquivo) {
      final nome = arquivo.name.toLowerCase();
      return arquivo.isFile &&
          (nome.endsWith('.jpg') ||
              nome.endsWith('.jpeg') ||
              nome.endsWith('.png') ||
              nome.endsWith('.webp'));
    }).toList();

    arquivosImagem.sort((a, b) => a.name.compareTo(b.name));

    final listaBytes = arquivosImagem
        .map((img) => Uint8List.fromList(img.content as List<int>))
        .toList();

    setState(() {
      _paginas = listaBytes;
      _carregando = false;
    });
    }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          _carregando
              ? widget.tituloHq
              : '${_paginaAtual + 1} / ${_paginas.length} - ${widget.tituloHq}',
          style: const TextStyle(fontSize: 15),
        ),
        backgroundColor: Colors.black87,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _paginas.isEmpty
              ? const Center(child: Text('Nenhuma imagem encontrada no CBZ.'))
              : PageView.builder(
                  itemCount: _paginas.length,
                  onPageChanged: (index) {
                    setState(() {
                      _paginaAtual = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Center(
                        child: Image.memory(
                          _paginas[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}