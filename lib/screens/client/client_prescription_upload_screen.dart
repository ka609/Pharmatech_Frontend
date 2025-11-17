import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../constants/api_constants.dart';
import '../../utils/session_manager.dart';
import 'package:path/path.dart' show basename;

class ClientPrescriptionUploadScreen extends StatefulWidget {
  const ClientPrescriptionUploadScreen({super.key});

  @override
  State<ClientPrescriptionUploadScreen> createState() =>
      _ClientPrescriptionUploadScreenState();
}

class _ClientPrescriptionUploadScreenState
    extends State<ClientPrescriptionUploadScreen> {
  File? file;
  bool loading = false;

  Future<void> pickFile() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery);

    if (img != null) setState(() => file = File(img.path));
  }

  Future<void> upload() async {
    if (file == null) return;

    setState(() => loading = true);

    final token = await SessionManager.getAuthToken();

    final request = http.MultipartRequest(
      "POST",
      Uri.parse(ApiConstants.PRESCRIPTIONS),
    );

    request.headers["Authorization"] = "Bearer $token";

    request.files.add(
      await http.MultipartFile.fromPath(
        "fichier",
        file!.path,
        filename: basename(file!.path),
      ),
    );

    final response = await request.send();

    if (response.statusCode == 201 && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter une ordonnance")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Sélectionnez une image ou un PDF."),
            const SizedBox(height: 20),
            file == null
                ? const Text("Aucun fichier sélectionné")
                : Image.file(file!, height: 200),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: pickFile,
              icon: const Icon(Icons.upload_file),
              label: const Text("Choisir un fichier"),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: loading ? null : upload,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Envoyer"),
            ),
          ],
        ),
      ),
    );
  }
}
