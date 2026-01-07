// ignore_for_file: file_names, library_private_types_in_public_api, use_build_context_synchronously, deprecated_member_use, camel_case_types
//تغيير المهنة - نسخة محسّنة باستخدام Shared Widgets

import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/fixedcontent.dart';
import 'package:abo_fotouh/مكونات/addhelper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// الثوابت الخاصة بتغيير المهنة
const List<String> kQualificationTypes = [
  'بكالوريوس',
  'ليسانس',
  'دبلوم',
  'ثانوية عامة',
  'أخرى',
];

class changeProfession extends StatefulWidget {
  final String officeName;
  const changeProfession({super.key, required this.officeName});

  @override
  _changeProfessionState createState() => _changeProfessionState();
}

class _changeProfessionState extends State<changeProfession> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;
  final _picker = ImagePicker();

  // بيانات الفرع من Helper
  late BranchHelper _branchHelper;
  String? _selectedBranch;

  // حقول النموذج
  final _customerNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthProvinceController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _addressController = TextEditingController();
  String? _hasQualification;
  String? _selectedQualificationType;
  final _graduationYearController = TextEditingController();
  String? _hasMilitaryCertificate;

  bool _isLoading = false;
  bool _isUploadingImages = false;
  List<XFile> _selectedImages = [];
  List<String> _uploadedImageUrls = [];

  @override
  void initState() {
    super.initState();
    _branchHelper = BranchHelper.initializeBranches(widget.officeName);
    _selectedBranch = _branchHelper.selectedBranch;
    _nationalIdController.addListener(_onNationalIdChanged);
  }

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
    _nationalIdController.dispose();
    _birthDateController.dispose();
    _birthProvinceController.dispose();
    _phone1Controller.dispose();
    _phone2Controller.dispose();
    _addressController.dispose();
    _graduationYearController.dispose();
    super.dispose();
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
        SharedUtils.showSnackBar(context, '✅ تم إضافة الصورة', Colors.green);
      }
    } catch (e) {
      SharedUtils.showSnackBar(context, '❌ خطأ: ${e.toString()}', Colors.red);
    }
  }

  Future<String?> _uploadImageToCloudinary(XFile imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/${AppConstants.cloudinaryCloudName}/image/upload',
      );
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = AppConstants.cloudinaryUploadPreset;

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
      SharedUtils.showSnackBar(context, '✅ تم رفع جميع الصور', Colors.green);
    } else {
      SharedUtils.showSnackBar(
        context,
        '⚠️ تم رفع ${_uploadedImageUrls.length}/${_selectedImages.length}',
        Colors.orange,
      );
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
    SharedUtils.showSnackBar(context, '🗑️ تم حذف الصورة', Colors.grey);
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى مراجعة الحقول المطلوبة',
        Colors.orange,
      );
      return;
    }

    if (_branchHelper.shouldShowDropdown && _selectedBranch == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار الفرع', Colors.orange);
      return;
    }

    if (_hasQualification == null) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى اختيار هل يوجد مؤهل',
        Colors.orange,
      );
      return;
    }

    if (_hasMilitaryCertificate == null) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى اختيار شهادة الجيش',
        Colors.orange,
      );
      return;
    }

    // عرض Dialog المدفوعات
    final paymentData = await PaymentDialog.show(context);
    if (paymentData == null) return;

    setState(() => _isLoading = true);

    try {
      // رفع الصور
      if (_selectedImages.isNotEmpty && _uploadedImageUrls.isEmpty) {
        await _uploadAllImages();
      }

      // تجهيز البيانات
      final customerData = <String, dynamic>{
        'type': 'تغيير المهنة',
        'branch': _selectedBranch,
        'officeName': widget.officeName,
        'customerName': _customerNameController.text.trim(),
        'nationalId': _nationalIdController.text.trim(),
        'birthDate': _birthDateController.text.trim(),
        'birthProvince': _birthProvinceController.text.trim(),
        'phone1': _phone1Controller.text.trim(),
        'phone2': _phone2Controller.text.trim(),
        'address': _addressController.text.trim(),
        'hasQualification': _hasQualification,
        'hasMilitaryCertificate': _hasMilitaryCertificate,
        'passportStatus': 'معلق',
        'images': _uploadedImageUrls,
        'timestamp': FieldValue.serverTimestamp(),
        'date': DateTime.now().toString().split(' ')[0],
        'createdAt': DateTime.now().toIso8601String(),
        'totalAmount': paymentData['totalAmount'],
        'paidAmount': paymentData['paidAmount'],
        'remainingAmount': paymentData['remainingAmount'],
        'paymentStatus': paymentData['paymentStatus'],
      };

      // إضافة بيانات المؤهل إذا كانت موجودة
      if (_hasQualification == 'نعم') {
        customerData.addAll({
          'qualificationType': _selectedQualificationType,
          'graduationYear': _graduationYearController.text.trim(),
        });
      }

      await _firestore.collection('customers').add(customerData);
      SharedUtils.showSnackBar(
        context,
        '✅ تم حفظ البيانات بنجاح!',
        Colors.green,
      );

      // إعادة تعيين النموذج
      _resetForm();
    } catch (e) {
      SharedUtils.showSnackBar(
        context,
        '❌ حدث خطأ: ${e.toString()}',
        Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _customerNameController.clear();
    _nationalIdController.clear();
    _birthDateController.clear();
    _birthProvinceController.clear();
    _phone1Controller.clear();
    _phone2Controller.clear();
    _addressController.clear();
    _graduationYearController.clear();

    setState(() {
      _selectedBranch = _branchHelper.selectedBranch;
      _hasQualification = null;
      _selectedQualificationType = null;
      _hasMilitaryCertificate = null;
      _selectedImages.clear();
      _uploadedImageUrls.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    final List<Widget> formFields = [
      // الفرع
      if (_branchHelper.shouldShowDropdown)
        SharedDropdown<String>(
          labelText: 'الفرع',
          icon: Icons.location_on,
          selectedValue: _selectedBranch,
          items: _branchHelper.availableBranches,
          onChanged: (value) => setState(() => _selectedBranch = value),
          validator: (value) => value == null ? 'يرجى اختيار الفرع' : null,
          itemLabelBuilder: (item) => 'فرع $item',
        )
      else
        BranchDisplayWidget(branchName: _branchHelper.selectedBranch!),

      // اسم العميل
      SharedTextField(
        controller: _customerNameController,
        labelText: 'اسم العميل',
        icon: Icons.person,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'اسم العميل'),
      ),

      // الرقم القومي
      SharedTextField(
        controller: _nationalIdController,
        labelText: 'الرقم القومي',
        icon: Icons.credit_card,
        keyboardType: TextInputType.number,
        maxLength: 14,
        validator: ValidationHelpers.validateNationalId,
      ),

      // تاريخ الميلاد (مستخرج تلقائياً)
      SharedTextField(
        controller: _birthDateController,
        labelText: 'تاريخ الميلاد',
        icon: Icons.cake,
        readOnly: true,
        isRequired: false,
      ),

      // محافظة الميلاد (مستخرجة تلقائياً)
      SharedTextField(
        controller: _birthProvinceController,
        labelText: 'محافظة الميلاد',
        icon: Icons.location_city,
        readOnly: true,
        isRequired: false,
      ),

      // رقم الهاتف الأساسي
      SharedTextField(
        controller: _phone1Controller,
        labelText: 'رقم الهاتف الأساسي',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 11,
        validator: (value) =>
            ValidationHelpers.validatePhone(value, isRequired: true),
      ),

      // رقم هاتف آخر
      SharedTextField(
        controller: _phone2Controller,
        labelText: 'رقم هاتف آخر',
        icon: Icons.phone_android,
        keyboardType: TextInputType.phone,
        maxLength: 11,
        isRequired: false,
        validator: (value) =>
            ValidationHelpers.validatePhone(value, isRequired: false),
      ),

      // العنوان
      SharedTextField(
        controller: _addressController,
        labelText: 'العنوان',
        icon: Icons.home,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'العنوان'),
      ),

      // هل يوجد مؤهل
      SharedRadioGroup(
        label: 'هل يوجد مؤهل',
        groupValue: _hasQualification,
        onChanged: (value) => setState(() {
          _hasQualification = value;
          if (value == 'لا') {
            _selectedQualificationType = null;
            _graduationYearController.clear();
          }
        }),
      ),

      // شهادة الجيش
      SharedRadioGroup(
        label: 'شهادة الجيش',
        groupValue: _hasMilitaryCertificate,
        onChanged: (value) => setState(() => _hasMilitaryCertificate = value),
      ),
    ];

    return SharedPageScaffold(
      child: Card(
        elevation: 15,
        shape: AppTheme.cardShape,
        child: Padding(
          padding: EdgeInsets.all(isLargeScreen ? 40 : 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // العنوان
                PageTitleWidget(
                  title: '📋 نموذج تغيير المهنة',
                  isLargeScreen: isLargeScreen,
                ),
                const SizedBox(height: 30),

                // حقول النموذج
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

                // قسم بيانات المؤهل (يظهر فقط إذا كانت الإجابة "نعم")
                if (_hasQualification == 'نعم') ...[
                  const SizedBox(height: 10),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.purple.shade200,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school, color: Colors.purple.shade800),
                            const SizedBox(width: 8),
                            Text(
                              'بيانات المؤهل',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // نوع المؤهل
                        SharedDropdown<String>(
                          labelText: 'نوع المؤهل',
                          icon: Icons.school,
                          selectedValue: _selectedQualificationType,
                          items: kQualificationTypes,
                          onChanged: (value) => setState(
                            () => _selectedQualificationType = value,
                          ),
                          validator: (value) =>
                              (_hasQualification == 'نعم' && value == null)
                              ? 'يرجى اختيار نوع المؤهل'
                              : null,
                          itemLabelBuilder: (item) => item,
                        ),
                        const SizedBox(height: 15),

                        // سنة التخرج
                        SharedTextField(
                          controller: _graduationYearController,
                          labelText: 'سنة التخرج',
                          icon: Icons.calendar_today,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          validator: (value) {
                            if (_hasQualification == 'نعم' &&
                                (value == null || value.isEmpty)) {
                              return 'يرجى إدخال سنة التخرج';
                            }
                            if (value != null &&
                                value.isNotEmpty &&
                                value.length != 4) {
                              return 'السنة يجب أن تكون 4 أرقام';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                // قسم الصور
                ImagePreviewWidget(
                  selectedImages: _selectedImages,
                  onRemoveImage: _removeImage,
                ),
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
                          : () => SharedUtils.showImageSourceDialog(
                              context,
                              _pickImage,
                            ),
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
                      style: AppTheme.getElevatedButtonStyle(
                        backgroundColor: AppConstants.secondaryColor,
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
                      style: AppTheme.getElevatedButtonStyle(),
                    ),
                  ],
                ),

                // مؤشر رفع الصور
                if (_isUploadingImages) ...[
                  const SizedBox(height: 20),
                  const UploadProgressWidget(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
