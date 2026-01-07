// ignore_for_file: file_names, library_private_types_in_public_api, use_build_context_synchronously, camel_case_types
// شهادة الجيش
import 'dart:io';
import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/addhelper.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ====== الثوابت ======
const List<String> kYesNoOptions = ['نعم', 'لا'];
const String kCloudinaryCloudName = 'dxjotauy8';
const String kCloudinaryUploadPreset = 'hazemabo';

class militaryQualification extends StatefulWidget {
  final String officeName;
  const militaryQualification({super.key, required this.officeName});

  @override
  _militaryQualificationState createState() => _militaryQualificationState();
}

class _militaryQualificationState extends State<militaryQualification> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;
  final _picker = ImagePicker();

  // بيانات الفرع من Helper
  late BranchHelper _branchHelper;
  String? _selectedBranch;

  // حقول النموذج
  final _customerNameController = TextEditingController();
  final _policeNumberController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthProvinceController = TextEditingController();
  final _serviceStartDateController = TextEditingController();
  final _serviceEndDateController = TextEditingController();
  final _servicePlaceController = TextEditingController();
  String? _hasPowerOfAttorney;
  final _powerOfAttorneyNumberController = TextEditingController();
  final _powerOfAttorneyLetterController = TextEditingController();
  final _powerOfAttorneyYearController = TextEditingController();

  bool _isLoading = false;
  bool _isUploadingImages = false;
  List<XFile> _selectedImages = [];
  List<String> _uploadedImageUrls = [];

  @override
  void initState() {
    super.initState();
    // تهيئة الفروع باستخدام Helper
    _branchHelper = BranchHelper.initializeBranches(widget.officeName);
    _selectedBranch = _branchHelper.selectedBranch;

    // إضافة listener للرقم القومي لاستخراج البيانات تلقائياً
    _nationalIdController.addListener(_onNationalIdChanged);
  }

  // استخراج البيانات من الرقم القومي تلقائياً
  void _onNationalIdChanged() {
    String nationalId = _nationalIdController.text.trim();

    if (nationalId.length == 14) {
      NationalIdData? data = NationalIdHelper.extractAllData(nationalId);

      if (data != null) {
        setState(() {
          _birthDateController.text = data.birthDate;
          _birthProvinceController.text = data.birthProvince;
        });
      }
    } else {
      if (_birthDateController.text.isNotEmpty ||
          _birthProvinceController.text.isNotEmpty) {
        setState(() {
          _birthDateController.clear();
          _birthProvinceController.clear();
        });
      }
    }
  }

  @override
  void dispose() {
    _nationalIdController.removeListener(_onNationalIdChanged);
    _customerNameController.dispose();
    _policeNumberController.dispose();
    _nationalIdController.dispose();
    _birthDateController.dispose();
    _birthProvinceController.dispose();
    _serviceStartDateController.dispose();
    _serviceEndDateController.dispose();
    _servicePlaceController.dispose();
    _powerOfAttorneyNumberController.dispose();
    _powerOfAttorneyLetterController.dispose();
    _powerOfAttorneyYearController.dispose();
    super.dispose();
  }

  // ====== دوال مساعدة ======
  void _showSnackBar(String content, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(content, textAlign: TextAlign.right),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
      locale: const Locale('ar', 'EG'),
    );
    if (picked != null) {
      controller.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  // ====== التعامل مع الصور ======
  Future<void> _showImageSourceDialog() async {
    if (kIsWeb) {
      await _pickImage(ImageSource.gallery);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر مصدر الصورة', textAlign: TextAlign.right),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Color(0xFF667eea),
              ),
              title: const Text('المعرض', textAlign: TextAlign.right),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF764ba2)),
              title: const Text('الكاميرا', textAlign: TextAlign.right),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() => _selectedImages.add(pickedFile));
        _showSnackBar('✅ تم إضافة الصورة', Colors.green);
      }
    } catch (e) {
      _showSnackBar('❌ خطأ: ${e.toString()}', Colors.red);
    }
  }

  Future<String?> _uploadImageToCloudinary(XFile imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$kCloudinaryCloudName/image/upload',
      );
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = kCloudinaryUploadPreset;

      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: imageFile.name),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath('file', imageFile.path),
        );
      }

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final jsonMap = jsonDecode(String.fromCharCodes(responseData));
        return jsonMap['secure_url'];
      }
    } catch (e) {
      debugPrint('Error uploading: $e');
    }
    return null;
  }

  Future<void> _uploadAllImages() async {
    if (_selectedImages.isEmpty) return;

    setState(() => _isUploadingImages = true);
    _uploadedImageUrls.clear();

    for (var image in _selectedImages) {
      final url = await _uploadImageToCloudinary(image);
      if (url != null) _uploadedImageUrls.add(url);
    }

    setState(() => _isUploadingImages = false);

    if (_uploadedImageUrls.length == _selectedImages.length) {
      _showSnackBar('✅ تم رفع جميع الصور', Colors.green);
    } else {
      _showSnackBar(
        '⚠️ تم رفع ${_uploadedImageUrls.length}/${_selectedImages.length}',
        Colors.orange,
      );
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
    _showSnackBar('🗑️ تم حذف الصورة', Colors.grey);
  }

  // ====== Dialog المدفوعات ======
  Future<Map<String, dynamic>?> _showPaymentDialog() async {
    final totalController = TextEditingController();
    final paidController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.payments, color: const Color(0xFF667eea), size: 30),
              const SizedBox(width: 10),
              const Text(
                'بيانات الدفع',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF667eea),
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // إجمالي الطلب
                  TextFormField(
                    controller: totalController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      labelText: 'إجمالي الطلب (جنيه) *',
                      prefixIcon: const Icon(
                        Icons.receipt_long,
                        color: Color(0xFF764ba2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) => ValidationHelpers.validateAmount(
                      value,
                      isRequired: true,
                    ),
                    onChanged: (value) => (context as Element).markNeedsBuild(),
                  ),
                  const SizedBox(height: 15),

                  // المدفوع
                  TextFormField(
                    controller: paidController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      labelText: 'المدفوع (جنيه) *',
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet,
                        color: Color(0xFF764ba2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) => ValidationHelpers.validatePaidAmount(
                      value,
                      totalController.text,
                    ),
                    onChanged: (value) => (context as Element).markNeedsBuild(),
                  ),
                  const SizedBox(height: 15),

                  // عرض المبلغ المتبقي
                  Builder(
                    builder: (context) {
                      double total = double.tryParse(totalController.text) ?? 0;
                      double paid = double.tryParse(paidController.text) ?? 0;
                      double remaining = total - paid;

                      return Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: remaining <= 0
                              ? Colors.green[50]
                              : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: remaining <= 0
                                ? Colors.green
                                : Colors.orange,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${remaining.toStringAsFixed(2)} جنيه',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: remaining <= 0
                                    ? Colors.green[800]
                                    : Colors.orange[800],
                              ),
                            ),
                            Text(
                              'المتبقي:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text(
                'إلغاء',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  double total = double.parse(totalController.text);
                  double paid = double.parse(paidController.text);
                  double remaining = total - paid;

                  Navigator.of(context).pop({
                    'totalAmount': total,
                    'paidAmount': paid,
                    'remainingAmount': remaining,
                    'paymentStatus': remaining <= 0 ? 'مكتمل' : 'غير مكتمل',
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'تأكيد',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ====== حفظ البيانات ======
  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar('⚠️ يرجى مراجعة الحقول المطلوبة', Colors.orange);
      return;
    }

    if (_branchHelper.shouldShowDropdown && _selectedBranch == null) {
      _showSnackBar('⚠️ يرجى اختيار الفرع', Colors.orange);
      return;
    }

    if (_hasPowerOfAttorney == null) {
      _showSnackBar('⚠️ يرجى اختيار هل يوجد توكيل', Colors.orange);
      return;
    }

    // عرض Dialog المدفوعات
    final paymentData = await _showPaymentDialog();
    if (paymentData == null) return;

    setState(() => _isLoading = true);

    try {
      // رفع الصور
      if (_selectedImages.isNotEmpty && _uploadedImageUrls.isEmpty) {
        await _uploadAllImages();
      }

      // تجهيز البيانات
      final customerData = <String, dynamic>{
        'type': 'شهادة الجيش',
        'branch': _selectedBranch,
        'officeName': widget.officeName,
        'customerName': _customerNameController.text.trim(),
        'policeNumber': _policeNumberController.text.trim(),
        'nationalId': _nationalIdController.text.trim(),
        'birthDate': _birthDateController.text.trim(),
        'birthProvince': _birthProvinceController.text.trim(),
        'serviceStartDate': _serviceStartDateController.text.trim(),
        'serviceEndDate': _serviceEndDateController.text.trim(),
        'servicePlace': _servicePlaceController.text.trim(),
        'hasPowerOfAttorney': _hasPowerOfAttorney,
        'passportStatus': 'معلق',
        'images': _uploadedImageUrls,
        'timestamp': FieldValue.serverTimestamp(),
        'date': DateTime.now().toString().split(' ')[0],
        'createdAt': DateTime.now().toIso8601String(),
        // بيانات الدفع
        'totalAmount': paymentData['totalAmount'],
        'paidAmount': paymentData['paidAmount'],
        'remainingAmount': paymentData['remainingAmount'],
        'paymentStatus': paymentData['paymentStatus'],
      };

      // إضافة بيانات التوكيل إذا كانت موجودة
      if (_hasPowerOfAttorney == 'نعم') {
        customerData.addAll({
          'powerOfAttorneyNumber': _powerOfAttorneyNumberController.text.trim(),
          'powerOfAttorneyLetter': _powerOfAttorneyLetterController.text.trim(),
          'powerOfAttorneyYear': _powerOfAttorneyYearController.text.trim(),
        });
      }

      await _firestore.collection('military_qualifications').add(customerData);
      _showSnackBar('✅ تم حفظ البيانات بنجاح!', Colors.green);

      // إعادة تعيين النموذج
      _resetForm();
    } catch (e) {
      _showSnackBar('❌ حدث خطأ: ${e.toString()}', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _customerNameController.clear();
    _policeNumberController.clear();
    _nationalIdController.clear();
    _birthDateController.clear();
    _birthProvinceController.clear();
    _serviceStartDateController.clear();
    _serviceEndDateController.clear();
    _servicePlaceController.clear();
    _powerOfAttorneyNumberController.clear();
    _powerOfAttorneyLetterController.clear();
    _powerOfAttorneyYearController.clear();

    setState(() {
      _selectedBranch = _branchHelper.selectedBranch;
      _hasPowerOfAttorney = null;
      _selectedImages.clear();
      _uploadedImageUrls.clear();
    });
  }

  // ====== Widgets ======
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int? maxLength,
    bool isRequired = true,
    bool isDateField = false,
    bool readOnly = false,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.right,
        readOnly: readOnly || isDateField,
        onTap: isDateField ? () => _selectDate(controller) : null,
        decoration: InputDecoration(
          labelText: isRequired ? '$labelText *' : labelText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF764ba2)),
          filled: true,
          fillColor: readOnly ? Colors.grey[100] : Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 20,
          ),
        ),
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator,
      ),
    );
  }

  Widget _buildRadioGroup({
    required String label,
    required String? groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0, top: 4.0),
            child: Text(
              '$label *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: kYesNoOptions.map((option) {
              return Flexible(
                child: RadioListTile<String>(
                  title: Text(option, style: const TextStyle(fontSize: 14)),
                  value: option,
                  groupValue: groupValue,
                  onChanged: onChanged,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: const Color(0xFF667eea),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImages.isEmpty) return const SizedBox.shrink();

    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📸 الصور المختارة (${_selectedImages.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF764ba2),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? FutureBuilder<Uint8List>(
                                future: _selectedImages[index].readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Image.memory(
                                      snapshot.data!,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    );
                                  }
                                  return Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                },
                              )
                            : Image.file(
                                File(_selectedImages[index].path),
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    final List<Widget> formFields = [
      // الفرع - يظهر حسب الحاجة
      if (_branchHelper.shouldShowDropdown)
        Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: DropdownButtonFormField<String>(
            value: _selectedBranch,
            decoration: InputDecoration(
              labelText: 'الفرع *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixIcon: const Icon(
                Icons.location_on,
                color: Color(0xFF764ba2),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            items: _branchHelper.availableBranches.map((branch) {
              return DropdownMenuItem(
                value: branch,
                child: Text('فرع $branch'),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedBranch = value),
            validator: (value) => value == null ? 'يرجى اختيار الفرع' : null,
          ),
        )
      else
        Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'الفرع: ${_branchHelper.selectedBranch}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

      _buildTextField(
        controller: _customerNameController,
        labelText: 'الاسم',
        icon: Icons.person,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'الاسم'),
      ),

      _buildTextField(
        controller: _policeNumberController,
        labelText: 'رقم الشرطة',
        icon: Icons.badge,
        keyboardType: TextInputType.number,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'رقم الشرطة'),
      ),

      _buildTextField(
        controller: _nationalIdController,
        labelText: 'الرقم القومي',
        icon: Icons.credit_card,
        keyboardType: TextInputType.number,
        maxLength: 14,
        validator: ValidationHelpers.validateNationalId,
      ),

      // تاريخ الميلاد (مستخرج تلقائياً)
      _buildTextField(
        controller: _birthDateController,
        labelText: 'تاريخ الميلاد',
        icon: Icons.cake,
        readOnly: true,
      ),

      // محافظة الميلاد (مستخرجة تلقائياً)
      _buildTextField(
        controller: _birthProvinceController,
        labelText: 'محافظة الميلاد',
        icon: Icons.location_city,
        readOnly: true,
      ),

      _buildTextField(
        controller: _serviceStartDateController,
        labelText: 'تاريخ دخول الخدمة',
        icon: Icons.calendar_today,
        isDateField: true,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'تاريخ دخول الخدمة'),
      ),

      _buildTextField(
        controller: _serviceEndDateController,
        labelText: 'تاريخ نهاية الخدمة',
        icon: Icons.event,
        isDateField: true,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'تاريخ نهاية الخدمة'),
      ),

      _buildTextField(
        controller: _servicePlaceController,
        labelText: 'مكان الخدمة',
        icon: Icons.place,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'مكان الخدمة'),
      ),

      _buildRadioGroup(
        label: 'هل يوجد توكيل',
        groupValue: _hasPowerOfAttorney,
        onChanged: (value) => setState(() {
          _hasPowerOfAttorney = value;
          if (value == 'لا') {
            _powerOfAttorneyNumberController.clear();
            _powerOfAttorneyLetterController.clear();
            _powerOfAttorneyYearController.clear();
          }
        }),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Card(
                elevation: 15,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isLargeScreen ? 40 : 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🎖️ نموذج مؤهل الجيش',
                          style: TextStyle(
                            fontSize: isLargeScreen ? 30 : 24,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF667eea),
                          ),
                        ),
                        const SizedBox(height: 30),

                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: formFields
                              .map(
                                (widget) => Padding(
                                  padding: const EdgeInsets.only(bottom: 15),
                                  child: widget,
                                ),
                              )
                              .toList(),
                        ),

                        // حقول التوكيل (تظهر فقط إذا كانت الإجابة "نعم")
                        if (_hasPowerOfAttorney == 'نعم') ...[
                          const SizedBox(height: 10),
                          Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.amber.shade200,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.description,
                                      color: Colors.amber.shade800,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'بيانات التوكيل',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                _buildTextField(
                                  controller: _powerOfAttorneyNumberController,
                                  labelText: 'رقم التوكيل',
                                  icon: Icons.numbers,
                                  keyboardType: TextInputType.number,
                                  validator: (value) =>
                                      ValidationHelpers.validateRequired(
                                        value,
                                        'رقم التوكيل',
                                      ),
                                ),
                                const SizedBox(height: 15),
                                _buildTextField(
                                  controller: _powerOfAttorneyLetterController,
                                  labelText: 'حرف التوكيل',
                                  icon: Icons.text_fields,
                                  validator: (value) =>
                                      ValidationHelpers.validateRequired(
                                        value,
                                        'حرف التوكيل',
                                      ),
                                ),
                                const SizedBox(height: 15),
                                _buildTextField(
                                  controller: _powerOfAttorneyYearController,
                                  labelText: 'سنة التوكيل',
                                  icon: Icons.calendar_month,
                                  keyboardType: TextInputType.number,
                                  maxLength: 4,
                                  validator: (value) =>
                                      ValidationHelpers.validateRequired(
                                        value,
                                        'سنة التوكيل',
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 25),

                        // معاينة الصور
                        _buildImagePreview(),
                        const SizedBox(height: 15),

                        // أزرار التحكم
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            // زر إضافة صورة
                            ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : _showImageSourceDialog,
                              icon: const Icon(
                                Icons.add_photo_alternate,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'إضافة صورة',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF764ba2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 5,
                              ),
                            ),

                            // زر الحفظ
                            ElevatedButton.icon(
                              onPressed: _isLoading || _isUploadingImages
                                  ? null
                                  : _saveData,
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save, color: Colors.white),
                              label: Text(
                                _isLoading ? 'جاري الحفظ...' : 'حفظ البيانات',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF667eea),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 5,
                              ),
                            ),
                          ],
                        ),

                        // رسالة أثناء رفع الصور
                        if (_isUploadingImages) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'جاري رفع الصور...',
                                  style: TextStyle(
                                    color: Colors.blue.shade800,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
