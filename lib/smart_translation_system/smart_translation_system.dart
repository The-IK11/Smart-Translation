import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_translate_text/smart_translate_text.dart';

class SmartTranslationScreen extends StatefulWidget {
  const SmartTranslationScreen({super.key});
  @override
  State<SmartTranslationScreen> createState() => _SmartTranslationScreenState();
}

class _SmartTranslationScreenState extends State<SmartTranslationScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _translatedController = TextEditingController();
  bool _isTranslating = false;
  @override
  void initState() {
    super.initState();
    // Set a default target language for translation
    LanguageService.setDefault('es'); // Spanish by default
  }

  @override
  void dispose() {
    _inputController.dispose();
    _translatedController.dispose();
    super.dispose();
  }

  Future<void> _translateText() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isTranslating = true;
    });
    try {
      final translated = await TranslationService.translate(text);
      setState(() {
        _translatedController.text = translated;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error translating: $e')));
    } finally {
      setState(() {
        _isTranslating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Smart Translation'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: 'Target Language',
            onSelected: (String langCode) {
              LanguageService.change(langCode);
              // Retranslate if there is text
              if (_inputController.text.isNotEmpty) {
                _translateText();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'es', child: Text('Spanish')),
              const PopupMenuItem<String>(value: 'fr', child: Text('French')),
              const PopupMenuItem<String>(value: 'de', child: Text('German')),
              const PopupMenuItem<String>(value: 'hi', child: Text('Hindi')),
              const PopupMenuItem<String>(
                value: 'zh-cn',
                child: Text('Chinese (Simplified)'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Input Box
              Expanded(
                child: _buildTranslationBox(
                  title: 'Input Text',
                  hint: 'Enter text to translate...',
                  controller: _inputController,
                  isInput: true,
                ),
              ),

              const SizedBox(height: 16),

              // Translate Button
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: _isTranslating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.translate, color: Colors.white),
                    onPressed: _isTranslating ? null : _translateText,
                    tooltip: 'Translate',
                  ),
                ),
              ),

              const SizedBox(height: 16),
              // Translated Output Box
              Expanded(
                child: _buildTranslationBox(
                  title: 'Translated Text',
                  hint: 'Translation will appear here...',
                  controller: _translatedController,
                  isInput: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTranslationBox({
    required String title,
    required String hint,
    required TextEditingController controller,
    required bool isInput,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (isInput)
                IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () => controller.clear(),
                  color: Colors.grey,
                  tooltip: 'Clear text',
                )
              else
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: controller.text),
                    );
                    // In a real app you'd use Clipboard.setData(ClipboardData(text: controller.text))

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Copied Successfully "),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  color: Colors.grey,
                  tooltip: 'Copy text',
                ),
            ],
          ),
          const Divider(),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              readOnly: !isInput,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey[400]),
              ),
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
