//main.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'dart:typed_data';

import 'api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemma 3n App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  // Use a nullable File for non-web platforms
  File? _imageFile;
  // Use a nullable Uint8List for web platforms
  Uint8List? _imageData;
  
  String _responseText = '';
  bool _isLoading = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeechToText();
  }

  void _initSpeechToText() async {
    bool available = await _speech.initialize(
      onError: (e) => print('Speech to Text Error: $e'),
    );
    if (available) {
      print('Speech to Text initialized successfully.');
    } else {
      print('Speech to Text not available.');
    }
  }

  Future<void> _sendTextPrompt() async {
    setState(() {
      _isLoading = true;
      _responseText = 'Thinking...';
    });
    try {
      final response = await _apiService.sendTextPrompt(_textController.text);
      setState(() {
        _responseText = response;
      });
    } catch (e) {
      setState(() {
        _responseText = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendImagePrompt() async {
    // Check for image data based on platform
    if (kIsWeb && _imageData == null) return;
    if (!kIsWeb && _imageFile == null) return;

    setState(() {
      _isLoading = true;
      _responseText = 'Thinking...';
    });

    try {
      // Pass the correct data to the API service
      final response = kIsWeb
          ? await _apiService.sendImagePromptWeb(_textController.text, _imageData!)
          : await _apiService.sendImagePrompt(_textController.text, _imageFile!);

      setState(() {
        _responseText = response;
      });
    } catch (e) {
      setState(() {
        _responseText = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        // For web, read the image as bytes
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageData = bytes;
          _imageFile = null; // Clear the file variable
        });
      } else {
        // For mobile/desktop, use the file path
        setState(() {
          _imageFile = File(pickedFile.path);
          _imageData = null; // Clear the byte data
        });
      }
    }
  }

  void _startListening() async {
    if (_speech.isNotListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          setState(() {
            _isListening = status == 'listening';
          });
        },
        onError: (error) => print('Speech to text error: $error'),
      );

      if (available) {
        setState(() {
          _isListening = true;
          _textController.text = ''; // Clear previous text
        });
        _speech.listen(
          onResult: (result) {
            setState(() {
              _textController.text = result.recognizedWords;
            });
          },
        );
      }
    }
  }

  void _stopListening() {
    if (_speech.isListening) {
      _speech.stop();
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Gemma 3n App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            // Text Input Field
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: 'Enter your text or speak',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                  onPressed: _isListening ? _stopListening : _startListening,
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Image Picker Button and Preview
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _pickImage,
                    child: const Text('Pick Image'),
                  ),
                ),
                const SizedBox(width: 16),
                // Display the image based on the platform
                if (kIsWeb && _imageData != null)
                  Expanded(
                    child: Image.memory(
                      _imageData!,
                      height: 100,
                    ),
                  ),
                if (!kIsWeb && _imageFile != null)
                  Expanded(
                    child: Image.file(
                      _imageFile!,
                      height: 100,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Send Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendTextPrompt,
                    child: const Text('Send Text'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading || (kIsWeb ? _imageData == null : _imageFile == null) ? null : _sendImagePrompt,
                    child: const Text('Send with Image'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Response Display
            Expanded(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Text(_responseText),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}