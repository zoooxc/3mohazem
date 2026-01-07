// ignore_for_file: file_names, library_private_types_in_public_api, use_build_context_synchronously, deprecated_member_use, camel_case_types
//تصاريح العمل - نسخة محسّنة باستخدام Shared Widgets

import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/fixedcontent.dart';
import 'package:abo_fotouh/مكونات/addhelper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// الثوابت الخاصة بتصاريح العمل
const List<String> kServiceTypes = ['جديد', 'تالف/بدل فاقد', 'تجديد'];
const List<String> kServiceLevels = ['عادي', 'عاجل', 'VIP'];

class worklicense extends StatefulWidget {
  final String officeName;
  const worklicense({super.key, required this.officeName});

  @override
  _worklicenseState createState() => _worklicenseState();
}

class _worklicenseState extends State<worklicense> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  // بيانات الفرع من Helper
  late BranchHelper _branchHelper;
  String? _selectedBranch;

  // حقول النموذج
  String? _selectedServiceType;
  String? _selectedServiceLevel;
  final _customerNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthProvinceController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _formNumberController = TextEditingController();
  String? _hasInsurance;
  String? _hasPowerOfAttorney;
  final _powerOfAttorneyNumberController = TextEditingController();
  final _powerOfAttorneyLetterController = TextEditingController();
  final _powerOfAttorneyYearController = TextEditingController();
  bool _isLoading = false;

  // الصور
  final List<XFile> _selectedImages = [];
  final List<String> _uploadedImageUrls = [];
  bool _isUploadingImages = false;

  @override
  void initState() {
    super.initState();
    _branchHelper = BranchHelper.initializeBranches(widget.officeName);
    _selectedBranch = _branchHelper.selectedBranch;
    _nationalIdController.addListener(_onNationalIdChanged);
  }

  void _onNationalIdChanged() {
    String nationalId = _nationalIdController.text.trim();

    if (nationalId.length >= 9) {
      NationalIdData? data = NationalIdHelper.extractAllData(nationalId);

      if (data != null) {
        setState(() {
          _birthDateController.text = data.birthDate;
          _birthProvinceController.text = data.birthProvince;
        });
      }
    } else {
      setState(() {
        _birthDateController.clear();
        _birthProvinceController.clear();
      });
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
    _formNumberController.dispose();
    _powerOfAttorneyNumberController.dispose();
    _powerOfAttorneyLetterController.dispose();
    _powerOfAttorneyYearController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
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
      SharedUtils.showSnackBar(
        context,
        '❌ خطأ في اختيار الصورة: ${e.toString()}',
        Colors.red,
      );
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
        final responseString = String.fromCharCodes(responseData);
        final jsonMap = jsonDecode(responseString);
        return jsonMap['secure_url'];
      }
    } catch (e) {
      debugPrint('Error uploading to Cloudinary: $e');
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
      SharedUtils.showSnackBar(
        context,
        '✅ تم رفع جميع الصور بنجاح',
        Colors.green,
      );
    } else {
      SharedUtils.showSnackBar(
        context,
        '⚠️ تم رفع ${_uploadedImageUrls.length} من ${_selectedImages.length} صورة',
        Colors.orange,
      );
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
    SharedUtils.showSnackBar(context, '🗑️ تم حذف الصورة', Colors.grey);
  }

  Future<void> _saveData() async {
    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى مراجعة الحقول المطلوبة.',
        Colors.orange,
      );
      return;
    }

    // التحقق من اختيار الفرع
    if (_branchHelper.shouldShowDropdown && _selectedBranch == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار الفرع', Colors.orange);
      return;
    }

    // التحقق من أزرار الراديو
    if (_hasInsurance == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار تأمين', Colors.orange);
      return;
    }

    if (_hasPowerOfAttorney == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار توكيل', Colors.orange);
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
        'type': 'تصاريح عمل',
        'branch': _selectedBranch,
        'customerName': _customerNameController.text.trim(),
        'nationalId': _nationalIdController.text.trim(),
        'birthDate': _birthDateController.text.trim(),
        'birthProvince': _birthProvinceController.text.trim(),
        'phone1': _phone1Controller.text.trim(),
        'phone2': _phone2Controller.text.trim(),
        'formNumber': _formNumberController.text.trim(),
        'serviceType': _selectedServiceType,
        'serviceLevel': _selectedServiceLevel,
        'hasInsurance': _hasInsurance,
        'hasPowerOfAttorney': _hasPowerOfAttorney,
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

      if (_hasPowerOfAttorney == 'نعم') {
        customerData['powerOfAttorneyNumber'] = _powerOfAttorneyNumberController
            .text
            .trim();
        customerData['powerOfAttorneyLetter'] = _powerOfAttorneyLetterController
            .text
            .trim();
        customerData['powerOfAttorneyYear'] = _powerOfAttorneyYearController
            .text
            .trim();
      }

      // حفظ البيانات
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
    _formNumberController.clear();
    _powerOfAttorneyNumberController.clear();
    _powerOfAttorneyLetterController.clear();
    _powerOfAttorneyYearController.clear();

    setState(() {
      _selectedBranch = _branchHelper.selectedBranch;
      _selectedServiceType = null;
      _selectedServiceLevel = null;
      _hasInsurance = null;
      _hasPowerOfAttorney = null;
      _selectedImages.clear();
      _uploadedImageUrls.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    final List<Widget> formFields = [
      // الفرع - يظهر حسب الحاجة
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

      // نوع الخدمة
      SharedDropdown<String>(
        labelText: 'نوع الخدمة',
        icon: Icons.miscellaneous_services,
        selectedValue: _selectedServiceType,
        items: kServiceTypes,
        onChanged: (value) => setState(() => _selectedServiceType = value),
        validator: (value) => value == null ? 'يرجى اختيار نوع الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

      // مستوى الخدمة
      SharedDropdown<String>(
        labelText: 'مستوى الخدمة',
        icon: Icons.speed,
        selectedValue: _selectedServiceLevel,
        items: kServiceLevels,
        onChanged: (value) => setState(() => _selectedServiceLevel = value),
        validator: (value) => value == null ? 'يرجى اختيار مستوى الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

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

      // رقم الاستمارة
      SharedTextField(
        controller: _formNumberController,
        labelText: 'رقم الاستمارة',
        icon: Icons.description,
        keyboardType: TextInputType.number,
        validator: (value) =>
            ValidationHelpers.validateRequired(value, 'رقم الاستمارة'),
      ),

      // تأمين
      SharedRadioGroup(
        label: 'تأمين',
        groupValue: _hasInsurance,
        onChanged: (value) => setState(() => _hasInsurance = value),
      ),

      // توكيل
      SharedRadioGroup(
        label: 'توكيل',
        groupValue: _hasPowerOfAttorney,
        onChanged: (value) => setState(() => _hasPowerOfAttorney = value),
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
                  title: '📋 نموذج تسجيل تصاريح العمل',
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
                          padding: const EdgeInsets.only(bottom: 20),
                          child: widget,
                        ),
                      )
                      .toList(),
                ),

                // قسم بيانات التوكيل (يظهر فقط إذا كانت الإجابة نعم)
                if (_hasPowerOfAttorney == 'نعم')
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 20),
                    child: PowerOfAttorneySection(
                      numberController: _powerOfAttorneyNumberController,
                      letterController: _powerOfAttorneyLetterController,
                      yearController: _powerOfAttorneyYearController,
                      isLargeScreen: isLargeScreen,
                    ),
                  ),

                const SizedBox(height: 20),

                // قسم الصور
                Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => SharedUtils.showImageSourceDialog(
                          context,
                          _pickImage,
                        ),
                        icon: const Icon(Icons.add_photo_alternate),
                        label: Text(
                          kIsWeb
                              ? 'إضافة صور/مستندات'
                              : 'إضافة صور/مستندات (كاميرا أو معرض)',
                        ),
                        style: AppTheme.getOutlinedButtonStyle(),
                      ),
                      const SizedBox(height: 15),
                      ImagePreviewWidget(
                        selectedImages: _selectedImages,
                        onRemoveImage: _removeImage,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // زر الحفظ
                SaveButtonWidget(
                  isLoading: _isLoading || _isUploadingImages,
                  onPressed: _saveData,
                  isLargeScreen: isLargeScreen,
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
