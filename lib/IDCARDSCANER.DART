import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'dart:io';

class IDCardScannerPage extends StatefulWidget {
  const IDCardScannerPage({Key? key}) : super(key: key);

  @override
  State<IDCardScannerPage> createState() => _IDCardScannerPageState();
}

class _IDCardScannerPageState extends State<IDCardScannerPage> {
  File? _image;
  String? _extractedName;
  String? _extractedNationalId;
  bool _isProcessing = false;
  String? _allText;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 100,
        maxWidth: 2400,
        maxHeight: 2400,
      );
      
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          _isProcessing = true;
          _extractedName = null;
          _extractedNationalId = null;
          _allText = null;
        });
        
        await _processImage();
      }
    } catch (e) {
      _showError('خطأ في اختيار الصورة: $e');
    }
  }

  Future<void> _processImage() async {
    if (_image == null) return;

    try {
      String allExtractedText = '';
      
      // قراءة النص بالعربية
      print('🔍 محاولة قراءة النص بالعربية...');
      final arabicText = await FlutterTesseractOcr.extractText(
        _image!.path,
        language: 'ara',
        args: {
          "psm": "6",  // Assume uniform block of text
          "preserve_interword_spaces": "1",
        }
      );
      allExtractedText += '=== النص العربي ===\n$arabicText\n\n';
      print('Arabic result: $arabicText');
      
      // قراءة النص بالإنجليزية والأرقام
      print('🔍 محاولة قراءة النص بالإنجليزية...');
      final englishText = await FlutterTesseractOcr.extractText(
        _image!.path,
        language: 'eng',
        args: {
          "psm": "6",
          "preserve_interword_spaces": "1",
        }
      );
      allExtractedText += '=== النص الإنجليزي ===\n$englishText\n\n';
      print('English result: $englishText');
      
      // محاولة بالعربي والإنجليزي معاً
      print('🔍 محاولة قراءة النص بالعربية والإنجليزية معاً...');
      final mixedText = await FlutterTesseractOcr.extractText(
        _image!.path,
        language: 'ara+eng',
        args: {
          "psm": "6",
          "preserve_interword_spaces": "1",
        }
      );
      allExtractedText += '=== النص المختلط (عربي + إنجليزي) ===\n$mixedText';
      print('Mixed result: $mixedText');
      
      setState(() {
        _allText = allExtractedText;
      });
      
      // استخراج البيانات من كل النصوص
      _extractIDData(allExtractedText);
      
    } catch (e) {
      _showError('خطأ في معالجة الصورة: $e');
      print('Error details: $e');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _extractIDData(String text) {
    // استخراج الرقم القومي (14 رقم متتالي)
    final nationalIdRegex = RegExp(r'\d{14}');
    final nationalIdMatches = nationalIdRegex.allMatches(text);
    
    if (nationalIdMatches.isNotEmpty) {
      setState(() {
        _extractedNationalId = nationalIdMatches.first.group(0);
      });
    }

    // استخراج الاسم - طرق متعددة
    final lines = text.split('\n');
    
    // الطريقة 1: البحث عن كلمة "اسم" أو "name"
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      
      // البحث عن مؤشرات الاسم
      if (line.contains(RegExp(r'(اسم|الاسم|الإسم|اسماء|name|Name|NAME)', caseSensitive: false))) {
        
        String possibleName = line
            .replaceAll(RegExp(r'(اسم|الاسم|الإسم|اسماء|name|Name|NAME|:|-|/|\|)', caseSensitive: false), '')
            .trim();
        
        // إذا السطر فاضي، جرب السطر اللي بعده
        if (possibleName.length < 5 && i + 1 < lines.length) {
          possibleName = lines[i + 1].trim();
        }
        
        // تنظيف الاسم
        possibleName = _cleanName(possibleName);
        
        if (possibleName.length >= 5) {
          setState(() {
            _extractedName = possibleName;
          });
          return;
        }
      }
    }
    
    // الطريقة 2: البحث عن أطول النصوص العربية
    if (_extractedName == null) {
      final arabicLines = lines
          .where((line) => 
              line.contains(RegExp(r'[\u0600-\u06FF]')) && 
              line.length > 5 &&
              !line.contains(RegExp(r'\d{5,}'))) // تجنب الأسطر المليئة بالأرقام
          .toList();
      
      if (arabicLines.isNotEmpty) {
        // خذ أطول سطر عربي
        arabicLines.sort((a, b) => b.length.compareTo(a.length));
        String possibleName = _cleanName(arabicLines.first);
        
        if (possibleName.length >= 5) {
          setState(() {
            _extractedName = possibleName;
          });
        }
      }
    }
    
    // الطريقة 3: جمع أطول الكلمات العربية
    if (_extractedName == null) {
      final words = text
          .split(RegExp(r'[\n\s]+'))
          .where((word) => 
              word.contains(RegExp(r'[\u0600-\u06FF]')) &&
              word.length > 3 &&
              !word.contains(RegExp(r'[0-9]')))
          .toList();
      
      if (words.isNotEmpty) {
        words.sort((a, b) => b.length.compareTo(a.length));
        final nameParts = words.take(4).toList();
        if (nameParts.isNotEmpty) {
          setState(() {
            _extractedName = _cleanName(nameParts.join(' '));
          });
        }
      }
    }
  }

  String _cleanName(String name) {
    return name
        .replaceAll(RegExp(r'[0-9]'), '') // إزالة الأرقام
        .replaceAll(RegExp(r'[^\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFFa-zA-Z\s]'), '') // الحفاظ على الحروف والمسافات
        .replaceAll(RegExp(r'\s+'), ' ') // تنظيف المسافات الزائدة
        .trim();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
    setState(() {
      _isProcessing = false;
    });
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _showSuccess('تم نسخ $label');
  }

  void _clearData() {
    setState(() {
      _image = null;
      _extractedName = null;
      _extractedNationalId = null;
      _allText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استخراج بيانات البطاقة'),
        centerTitle: true,
        actions: [
          if (_image != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'مسح البيانات',
              onPressed: _clearData,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // معلومات مهمة
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[800]),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'استخدم صورة واضحة بإضاءة جيدة للحصول على أفضل نتائج',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // عرض الصورة
              if (_image != null)
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_image!, fit: BoxFit.contain),
                  ),
                )
              else
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey, width: 2, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.credit_card, size: 64, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'قم بالتقاط صورة البطاقة أو اختيارها',
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 20),
              
              // أزرار اختيار الصورة
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('التقاط صورة'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('اختيار من المعرض'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // مؤشر التحميل
              if (_isProcessing)
                Center(
                  child: Column(
                    children: [
                      const CircularProgressIndicator(strokeWidth: 3),
                      const SizedBox(height: 15),
                      const Text(
                        'جاري معالجة الصورة...',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'قد يستغرق 10-20 ثانية',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              
              // عرض النص الكامل المستخرج (للتشخيص)
              if (!_isProcessing && _allText != null && _allText!.isNotEmpty)
                Card(
                  color: Colors.amber[50],
                  child: ExpansionTile(
                    title: const Row(
                      children: [
                        Icon(Icons.analytics_outlined, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'عرض كل النص المستخرج (للتشخيص)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: SelectableText(
                          _allText!,
                          style: const TextStyle(fontSize: 11, fontFamily: 'monospace', height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 20),
              
              // رسالة في حالة عدم استخراج بيانات
              if (!_isProcessing && _image != null && 
                  _extractedName == null && _extractedNationalId == null)
                Card(
                  color: Colors.orange[100],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber, color: Colors.orange[800], size: 28),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'لم يتم العثور على بيانات واضحة',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'نصائح لتحسين النتائج:\n\n'
                          '• استخدم إضاءة قوية ومباشرة\n'
                          '• اجعل البطاقة مسطحة تماماً\n'
                          '• تأكد من وضوح النص بدون ظلال\n'
                          '• التقط الصورة من الأعلى مباشرة\n'
                          '• تجنب الانعكاسات على البطاقة',
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // عرض البيانات المستخرجة
              if (!_isProcessing && (_extractedName != null || _extractedNationalId != null))
                Card(
                  elevation: 4,
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 32),
                            const SizedBox(width: 12),
                            const Text(
                              'تم استخراج البيانات بنجاح!',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 30, thickness: 1.5),
                        
                        if (_extractedName != null) ...[
                          Row(
                            children: [
                              Icon(Icons.person, color: Colors.grey[700], size: 20),
                              const SizedBox(width: 8),
                              const Text(
                                'الاسم:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green[200]!),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    _extractedName!,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy, size: 22),
                                  tooltip: 'نسخ الاسم',
                                  color: Colors.green[700],
                                  onPressed: () => _copyToClipboard(_extractedName!, 'الاسم'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        
                        if (_extractedNationalId != null) ...[
                          Row(
                            children: [
                              Icon(Icons.badge, color: Colors.grey[700], size: 20),
                              const SizedBox(width: 8),
                              const Text(
                                'الرقم القومي:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green[200]!),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    _extractedNationalId!,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'monospace',
                                      letterSpacing: 3,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy, size: 22),
                                  tooltip: 'نسخ الرقم القومي',
                                  color: Colors.green[700],
                                  onPressed: () => _copyToClipboard(_extractedNationalId!, 'الرقم القومي'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}