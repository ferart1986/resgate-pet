import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resgate_pet_v2/model/database_helper.dart';
import 'package:resgate_pet_v2/model/denuncia_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _nomeController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _denunciaController = TextEditingController();
  XFile? _pickedImage;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      // Abre a galeria (funciona no Android e na Web)
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Opcional: comprime a imagem
      );

      if (image != null) {
        if (kIsWeb) {
          // Se for Web, precisamos ler os bytes do arquivo
          final Uint8List bytes = await image.readAsBytes();
          setState(() {
            _webImage = bytes;
            _pickedImage = image;
          });
        } else {
          // Se for Android/iOS, o caminho do arquivo resolve
          setState(() {
            _pickedImage = image;
          });
        }
      }
    } catch (e) {
      debugPrint("Erro ao selecionar imagem: $e");
    }
  }

  // Widget auxiliar para renderizar a imagem baseado na plataforma
  Widget _previewImage() {
    if (_pickedImage == null) {
      return const Center(
        child: Text(
          'Nenhuma imagem selecionada',
          textAlign: TextAlign.center,
        ),
      );
    }

    if (kIsWeb) {
      // Renderização para Web usando os bytes na memória
      return ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Image.memory(
          _webImage!,
          fit: BoxFit.cover,
        ),
      );
    } else {
      // Renderização para Android usando o arquivo local
      return ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Image.file(
          File(_pickedImage!.path),
          fit: BoxFit.cover,
        ),
      );
    }
  }

  // Função para salvar no SQLite
  Future<void> _salvarDenuncia() async {
    if (_nomeController.text.isEmpty ||
        _denunciaController.text.isEmpty ||
        _pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Por favor, preencha o nome, a denúncia e selecione uma foto.')),
      );
      return;
    }

    // Criando o objeto da denúncia
    final novaDenuncia = DenunciaModel(
      nome: _nomeController.text,
      endereco: _enderecoController.text,
      telefone: _telefoneController.text,
      denuncia: _denunciaController.text,
      fotoPath: _pickedImage!.path, // Salvando o caminho local da foto
    );

    // Se estiver no ambiente Web, o sqflite puro vai falhar. Protegemos a execução:
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'SQLite nativo (sqflite) não roda direto na Web sem configurações adicionais de WASM.')),
      );
      return;
    }

    // Salvando no Banco de dados (Android)
    await DatabaseHelper.instance.insertDenuncia(novaDenuncia);

    // Limpar campos após salvar
    _nomeController.clear();
    _enderecoController.clear();
    _telefoneController.clear();
    _denunciaController.clear();
    setState(() {
      _pickedImage = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Denúncia salva com sucesso com SQLite!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE7F6),
      appBar: AppBar(
        title: const Text("🐶 RESGATE PET"),
        centerTitle: true,
        backgroundColor: const Color(0xFF7E57C2),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.pets,
              size: 90,
              color: Color(0xFF7E57C2),
            ),
            const SizedBox(height: 20),
            const Text(
              "Ajude um animal em situação de risco.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 30),

            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _previewImage(),
            ),

            const SizedBox(height: 20),

            // Botão para acionar o seletor
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Selecionar Imagem da Galeria'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _nomeController,
              decoration: InputDecoration(
                labelText: "Nome",
                prefixIcon: const Icon(Icons.person),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _enderecoController,
              decoration: InputDecoration(
                labelText: "Endereço",
                prefixIcon: const Icon(Icons.location_on),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _telefoneController,
              decoration: InputDecoration(
                labelText: "Telefone",
                prefixIcon: const Icon(Icons.phone),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _denunciaController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Denúncia",
                alignLabelWithHint: true,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 80),
                  child: Icon(Icons.warning),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _salvarDenuncia,

              // showDialog(
              //   context: context,
              //   builder: (context) {
              //     return AlertDialog(
              //       title: const Text("Denúncia enviada"),
              //       content: Text(
              //         "Obrigado, $nome.\n\n"
              //         "Sua denúncia foi registrada com sucesso!",
              //       ),
              //       actions: [
              //         TextButton(
              //           onPressed: () {
              //             Navigator.pop(context);
              //           },
              //           child: const Text("OK"),
              //         )
              //       ],
              //     );
              //   },
              // );

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7E57C2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "Enviar denúncia",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
