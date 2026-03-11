import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const MangoPredictApp());
}

class MangoPredictApp extends StatelessWidget {
  const MangoPredictApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MangoPredictPage(),
    );
  }
}

class MangoPredictPage extends StatefulWidget {
  const MangoPredictPage({super.key});

  @override
  State<MangoPredictPage> createState() => _MangoPredictPageState();
}

class _MangoPredictPageState extends State<MangoPredictPage> {
  File? _image;
  String? _predictedLabel;
  Map<String, dynamic>? _mangoInfo;
  Map<String, dynamic>? _allMangoData;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMangoInfo();
  }

  Future<void> _loadMangoInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/mango_info.json',
    );
    setState(() {
      _allMangoData = json.decode(jsonString);
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _predictedLabel = null;
        _mangoInfo = null;
      });
    }
  }

  Future<void> _predictMango() async {
    if (_image == null) return;

    setState(() => _loading = true);

    var uri = Uri.parse('https://mango.mamunlab.com/api/predict');
    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));

    try {
      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        var data = json.decode(responseBody);
        String label = data['label'] ?? 'Unknown';

        setState(() {
          _predictedLabel = label;
          _mangoInfo = _allMangoData?[label];
        });
      } else {
        setState(() {
          _predictedLabel = 'Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _predictedLabel = 'Error: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mango Variety Predictor'),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (_image != null)
                Image.file(_image!, height: 250, fit: BoxFit.cover)
              else
                Container(
                  height: 250,
                  color: Colors.orange.shade50,
                  child: const Center(child: Text('No image selected')),
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _predictMango,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child:
                    _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Predict Mango'),
              ),
              const SizedBox(height: 20),
              if (_predictedLabel != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Predicted: $_predictedLabel',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_mangoInfo != null)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('🍋 Name: ${_mangoInfo!['name']}'),
                              Text('🌍 Origin: ${_mangoInfo!['origin']}'),
                              Text('😋 Taste: ${_mangoInfo!['taste']}'),
                              Text('🗓️ Season: ${_mangoInfo!['season']}'),
                              const SizedBox(height: 8),
                              Text(
                                '📝 Description: ${_mangoInfo!['description']}',
                              ),
                              const SizedBox(height: 8),
                              Text('💪 Nutrition: ${_mangoInfo!['nutrition']}'),
                            ],
                          ),
                        ),
                      )
                    else
                      const Text('No details found for this variety.'),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
