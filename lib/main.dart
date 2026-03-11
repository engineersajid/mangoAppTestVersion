import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/services.dart';

// ---------------- MangoInfo Model ----------------
class MangoInfo {
  final String name;
  final String origin;
  final String taste;
  final String season;
  final String nutrition;

  MangoInfo({
    required this.name,
    required this.origin,
    required this.taste,
    required this.season,
    required this.nutrition,
  });

  factory MangoInfo.fromJson(Map<String, dynamic> json) {
    return MangoInfo(
      name: json['name'] ?? '',
      origin: json['origin'] ?? '',
      taste: json['taste'] ?? '',
      season: json['season'] ?? '',
      nutrition: json['nutrition'] ?? '',
    );
  }
}

// ---------------- MangoInfoService ----------------
class MangoInfoService {
  final Map<String, MangoInfo> _mangoData = {};

  Future<void> loadLocalInfo() async {
    final String jsonString = await rootBundle.loadString(
      'assets/mango_info.json',
    );
    final Map<String, dynamic> jsonMap = json.decode(jsonString);

    jsonMap.forEach((key, value) {
      _mangoData[key.toLowerCase()] = MangoInfo.fromJson(
        value,
      ); // lowercase for matching
    });
  }

  MangoInfo getMangoInfo(String label) {
    return _mangoData[label.toLowerCase()] ??
        MangoInfo(
          name: label,
          origin: 'Unknown',
          taste: 'Unknown',
          season: 'Unknown',
          nutrition: 'Information not available',
        );
  }
}

// ---------------- Main App ----------------
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MangoPredictionPage(),
    ),
  );
}

class MangoPredictionPage extends StatefulWidget {
  const MangoPredictionPage({super.key});

  @override
  State<MangoPredictionPage> createState() => _MangoPredictionPageState();
}

class _MangoPredictionPageState extends State<MangoPredictionPage> {
  File? _imageFile;
  String _predictedLabel = '';
  Map<String, dynamic>? _apiResponse;
  bool _loading = false;

  final ImagePicker _picker = ImagePicker();
  final MangoInfoService _mangoService = MangoInfoService();

  @override
  void initState() {
    super.initState();
    _mangoService.loadLocalInfo().then((_) => setState(() {}));
  }

  /// Pick image
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _predictedLabel = '';
        _apiResponse = null;
      });
    }
  }

  /// Upload image to API
  Future<void> _uploadImage() async {
    if (_imageFile == null) return;

    setState(() {
      _loading = true;
      _predictedLabel = '';
      _apiResponse = null;
    });

    try {
      final url = Uri.parse('https://mango.mamunlab.com/api/predict');
      final request = http.MultipartRequest('POST', url)
        ..files.add(
          await http.MultipartFile.fromPath(
            'image',
            _imageFile!.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonData = jsonDecode(responseData);

        setState(() {
          _apiResponse = jsonData;
          _predictedLabel = jsonData['name'] ?? 'Unknown'; // Correct field
        });
      } else {
        _showError('Failed: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  Widget _buildMangoCard() {
    if (_predictedLabel.isEmpty) return const SizedBox();

    final info = _mangoService.getMangoInfo(_predictedLabel);

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Origin: ${info.origin}",
              style: const TextStyle(fontSize: 16),
            ),
            Text("Taste: ${info.taste}", style: const TextStyle(fontSize: 16)),
            Text(
              "Season: ${info.season}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              "Nutrition: ${info.nutrition}",
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            if (_apiResponse != null) ...[
              const Divider(height: 20, thickness: 1),
              const Text(
                "API Response:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(const JsonEncoder.withIndent('  ').convert(_apiResponse!)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MangoFusionNet'),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Image preview
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  _imageFile != null
                      ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                      : const Center(child: Text('No image selected')),
            ),
            const SizedBox(height: 16),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Upload & predict button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
              ),
              onPressed: _loading ? null : _uploadImage,
              child:
                  _loading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                      : const Text(
                        'Upload & Predict',
                        style: TextStyle(fontSize: 18),
                      ),
            ),

            // Mango info card + API response
            Expanded(child: SingleChildScrollView(child: _buildMangoCard())),
          ],
        ),
      ),
    );
  }
}
