import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SelectRmPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ApiConfig {
  static const baseUrl = 'https://generic-items-api-a785ff596d21.herokuapp.com';

  static postLegumes() => '$baseUrl/api/legumes';
  static getLegumes(String rm) => '$baseUrl/api/legumes/$rm';
  static deleteById(String rm, String id) => '$baseUrl/api/legumes/$rm/$id';
}

class Legume {
  final String id;
  final String rm;
  final String imagem;
  final String titulo;
  final String descricao;
  final String kcal100gramas;

  Legume({
    required this.id,
    required this.rm,
    required this.imagem,
    required this.titulo,
    required this.descricao,
    required this.kcal100gramas,
  });

  factory Legume.fromJson(Map<String, dynamic> json) {
    return Legume(
      id: json['id'],
      rm: json['rm'],
      imagem: json['imagem'],
      titulo: json['titulo'],
      descricao: json['descricao'],
      kcal100gramas: json['kcal'],
    );
  }
}

class SettingsRepository {
  static const _keySavedRm = 'saved_rm';
  final SharedPreferences _prefs;

  SettingsRepository._(this._prefs);

  static Future<SettingsRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsRepository._(prefs);
  }

  Future<String> getSavedRm() =>
      Future.value(_prefs.getString(_keySavedRm) ?? '');

  Future<void> setSavedRm(String value) => _prefs.setString(_keySavedRm, value);

  String getKey() {
    return _keySavedRm;
  }
}

class SelectRmPage extends StatefulWidget {
  const SelectRmPage({super.key});

  @override
  State<SelectRmPage> createState() => _SelectRmPageState();
}

class _SelectRmPageState extends State<SelectRmPage> {
  TextEditingController rmController = TextEditingController();
  SettingsRepository? _settingsRepository;

  Future<void> _initRepository() async {
    final repo = await SettingsRepository.create();
    setState(() {
      _settingsRepository = repo;
    });
  }

  @override
  void initState() {
    super.initState();
    _initRepository();
    loadSavedRm();
  }

  Future<void> loadSavedRm() async {
    final repo = await SettingsRepository.create();
    rmController.text = await repo.getSavedRm();
  }

  Future<void> goToHome() async {
    if (rmController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Preencha o campo com o RM!')));
      return;
    }

    final repo = await SettingsRepository.create();
    repo.setSavedRm(rmController.text);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage(rm: rmController.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Informe seu RM")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              TextField(
                controller: rmController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'Informe o RM',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: goToHome,
                label: Text('Avançar'),
                icon: Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.rm});
  final String rm;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Legume> legumes = [];
  bool isLoading = false;

  Future<void> fetchLegumes() async {
    setState(() {
      isLoading = true;
    });
    final response = await http.get(Uri.parse(ApiConfig.getLegumes(widget.rm)));

    try {
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          legumes = data.map((l) => Legume.fromJson(l)).toList();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível listar os legumes!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível listar os legumes! Erro: $e')),
      );
    } finally {
      isLoading = false;
    }
  }

  Future<void> deleteLegume(String id) async {
    final response = await http.delete(
      Uri.parse(ApiConfig.deleteById(widget.rm, id)),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Legume deletado com sucesso!")));
      fetchLegumes();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro ao excluir o legume!")));
    }
  }

  Future<void> goBackAndCleanSavedRm() async {
    final repo = await SettingsRepository.create();
    await repo._prefs.remove(repo.getKey());
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SelectRmPage()),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchLegumes();
  }

  void goToFormPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormAddLegume(rm: widget.rm)),
    );
    fetchLegumes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Listagem de Legumes - RM ${widget.rm}"),
        actions: [
          IconButton(
            onPressed: goBackAndCleanSavedRm,
            icon: Icon(Icons.supervised_user_circle),
          ),
          SizedBox(width: 5),
          IconButton(
            onPressed: () => fetchLegumes(),
            icon: Icon(Icons.replay_outlined),
          ),
          SizedBox(width: 15),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: goToFormPage,
        child: Icon(Icons.add),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : legumes.isEmpty
          ? Center(child: Text('Não existem legumes cadastrados para esse RM'))
          : ListView.builder(
              itemCount: legumes.length,
              itemBuilder: (context, index) {
                Legume legume = legumes[index];
                return LegumeItemLista(
                  id: legume.id,
                  imagem: legume.imagem,
                  titulo: legume.titulo,
                  descricao: legume.descricao,
                  kcal: legume.kcal100gramas,
                  onDelete: () => deleteLegume(legume.id),
                );
              },
            ),
    );
  }
}

class FormAddLegume extends StatefulWidget {
  const FormAddLegume({super.key, required this.rm});
  final String rm;

  @override
  State<FormAddLegume> createState() => _FormAddLegumeState();
}

class _FormAddLegumeState extends State<FormAddLegume> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController imagemController = TextEditingController();
  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();
  final TextEditingController kcalController = TextEditingController();

  Future<void> saveLegume() async {
    if (_formKey.currentState!.validate()) {
      final Map<String, dynamic> data = {
        "rm": widget.rm,
        "imagem": imagemController.text,
        "titulo": tituloController.text,
        "descricao": descricaoController.text,
        "kcal": kcalController.text,
      };

      try {
        final response = await http.post(
          Uri.parse(ApiConfig.postLegumes()),
          headers: {"Content-Type": "application/json"},
          body: json.encode(data),
        );

        if (response.statusCode == 201) {
          if (mounted) Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Legume salvo com sucesso!')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar! Erro: $e')),
        );
      }
    }
  }

  Widget PreviewImagem() {
    if (imagemController.text.isNotEmpty) {
      return Column(
        children: [
          Text("Preview da Imagem"),
          SizedBox(height: 5),
          SizedBox(
            height: 200,
            width: 200,
            child: Image.network(
              imagemController.text,
              width: 200,
              height: 200,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[300],
                height: 200,
                child: const Icon(Icons.broken_image, size: 60),
              ),
            ),
          ),
        ],
      );
    } else {
      return SizedBox();
    }
  }

  @override
  void initState() {
    super.initState();
    imagemController.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Cadastrar Legume")),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: ListView(
            children: [
              Text('RM - ${widget.rm}'),
              SizedBox(height: 10),
              TextFormField(
                controller: imagemController,
                decoration: const InputDecoration(labelText: 'Imagem URL'),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Preencha a URL da imagem'
                    : null,
              ),
              SizedBox(height: 10),
              PreviewImagem(),
              SizedBox(),
              TextFormField(
                controller: tituloController,
                decoration: const InputDecoration(
                  labelText: 'Titulo do Legume',
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Preencha o titulo do legume'
                    : null,
              ),
              TextFormField(
                controller: descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descricao do Legume',
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Preencha a descricao do legume'
                    : null,
              ),
              TextFormField(
                controller: kcalController,
                decoration: const InputDecoration(
                  labelText: 'Kcal(a cada 100g)',
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Preencha com o valor de kcal/100g'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saveLegume,
                child: const Text("Salvar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LegumeItemLista extends StatelessWidget {
  const LegumeItemLista({
    super.key,
    required this.id,
    required this.imagem,
    required this.titulo,
    required this.descricao,
    required this.kcal,
    required this.onDelete,
  });
  final String id;
  final String imagem;
  final String titulo;
  final String descricao;
  final String kcal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        height: 100,
        width: 100,
        child: Image.network(
          imagem,
          width: 200,
          height: 250,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            height: 200,
            child: const Icon(Icons.broken_image, size: 60),
          ),
        ),
      ),
      title: Text('$titulo ($kcal kcal a cada 100g)'),
      subtitle: Text(descricao),
      trailing: IconButton(
        onPressed: onDelete,
        icon: Icon(Icons.delete, color: Colors.red),
      ),
    );
  }
}
