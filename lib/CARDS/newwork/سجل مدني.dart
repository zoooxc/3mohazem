// ignore_for_file: file_names, library_private_types_in_public_api, use_build_context_synchronously
// سجل مدني - محسّن باستخدام Helpers و Shared Widgets

import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/addhelper.dart';
import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/fixedcontent.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// الثوابت للخدمات
const List<String> kServiceTypes = [
  "بطاقات الرقم القومي",
  "شهادات الميلاد",
  "شهادات الوفاة",
  "شهادات الزواج",
  "شهادات الطلاق",
];

const List<String> kServiceLevels = ['عادي', 'عاجل', 'VIP'];
const List<String> kBirthCertificateLevels = ['عادي', 'مميز'];
const List<String> kDeathCertificateLevels = ['عادي', 'مميز'];
const List<String> kMarriageCertificateLevels = ['عادي', 'مميز'];
const List<String> kDivorceCertificateLevels = ['عادي', 'مميز'];

const List<String> kIdCardTypes = [
  'أول مرة',
  'بدل تالف',
  'بدل فاقد',
  'تغيير بيانات',
  'تجديد',
];

class CivilRegistryForm extends StatefulWidget {
  final String officeName; // اسم المكتب للتحديد التلقائي للفرع

  const CivilRegistryForm({
    super.key,
    required this.officeName, // إجباري الآن
  });

  @override
  _CivilRegistryFormState createState() => _CivilRegistryFormState();
}

class _CivilRegistryFormState extends State<CivilRegistryForm> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  // متغيرات الفرع
  late BranchHelper _branchHelper;
  String? _selectedBranch;
  bool _shouldShowBranchDropdown = true;

  // متغيرات الخدمة
  String? _selectedServiceType;
  String? _selectedServiceLevel;
  String? _selectedIdCardType;

  // Controllers أساسية
  final _customerNameController = TextEditingController();
  final _nationalIdController = TextEditingController();

  // بيانات مستخرجة من الرقم القومي
  final _birthDateController = TextEditingController();
  final _birthProvinceController = TextEditingController();
  final _genderController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _formNumberController = TextEditingController();

  // Controllers رقم المصنع للبطاقة
  final _factoryNumberController = TextEditingController();
  final _factoryLettersController = TextEditingController();

  // Controllers شهادة الوفاة
  final _applicantNameController = TextEditingController();
  final _applicantNationalIdController = TextEditingController();
  final _deceasedMotherNameController = TextEditingController();
  final _deathFactoryNumberController = TextEditingController();
  final _deathFactoryLettersController = TextEditingController();

  // Controllers شهادة الزواج والطلاق
  final _husbandNameController = TextEditingController();
  final _husbandNationalIdController = TextEditingController();
  final _husbandMotherNameController = TextEditingController();
  final _wifeNameController = TextEditingController();
  final _wifeNationalIdController = TextEditingController();
  final _wifeMotherNameController = TextEditingController();
  final _marriageApplicantNameController = TextEditingController();
  final _marriageApplicantNationalIdController = TextEditingController();
  final _marriageFactoryNumberController = TextEditingController();
  final _marriageFactoryLettersController = TextEditingController();

  // متغيرات التوكيل والتأمين
  String? _hasInsurance;
  String? _hasPowerOfAttorney;
  final _powerOfAttorneyNumberController = TextEditingController();
  final _powerOfAttorneyLetterController = TextEditingController();
  final _powerOfAttorneyYearController = TextEditingController();

  // متغيرات الصور
  final List<XFile> _selectedImages = [];
  final List<String> _uploadedImageUrls = [];
  bool _isUploadingImages = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // تهيئة الفروع بناءً على اسم المكتب
    _branchHelper = BranchHelper.initializeBranches(widget.officeName);
    _selectedBranch = _branchHelper.selectedBranch;
    _shouldShowBranchDropdown = _branchHelper.shouldShowDropdown;

    // إضافة مستمع للرقم القومي لاستخراج البيانات تلقائيًا
    _nationalIdController.addListener(() {
      _extractNationalIdData(_nationalIdController.text);
    });
  }

  @override
  void dispose() {
    // تنظيف جميع الـ Controllers
    _customerNameController.dispose();
    _nationalIdController.dispose();
    _birthDateController.dispose();
    _birthProvinceController.dispose();
    _genderController.dispose();
    _phone1Controller.dispose();
    _phone2Controller.dispose();
    _formNumberController.dispose();
    _factoryNumberController.dispose();
    _factoryLettersController.dispose();
    _applicantNameController.dispose();
    _applicantNationalIdController.dispose();
    _deceasedMotherNameController.dispose();
    _deathFactoryNumberController.dispose();
    _deathFactoryLettersController.dispose();
    _husbandNameController.dispose();
    _husbandNationalIdController.dispose();
    _husbandMotherNameController.dispose();
    _wifeNameController.dispose();
    _wifeNationalIdController.dispose();
    _wifeMotherNameController.dispose();
    _marriageApplicantNameController.dispose();
    _marriageApplicantNationalIdController.dispose();
    _marriageFactoryNumberController.dispose();
    _marriageFactoryLettersController.dispose();
    _powerOfAttorneyNumberController.dispose();
    _powerOfAttorneyLetterController.dispose();
    _powerOfAttorneyYearController.dispose();
    super.dispose();
  }

  // ========== دوال مساعدة ==========

  // استخراج البيانات من الرقم القومي
  void _extractNationalIdData(String nationalId) {
    if (nationalId.length == 14) {
      final data = NationalIdHelper.extractAllData(nationalId);
      if (data != null) {
        setState(() {
          _birthDateController.text = data.birthDate;
          _birthProvinceController.text = data.birthProvince;
          _genderController.text = data.gender ?? '';
        });
      }
    } else {
      // مسح البيانات إذا كان الرقم غير مكتمل
      setState(() {
        _birthDateController.clear();
        _birthProvinceController.clear();
        _genderController.clear();
      });
    }
  }

  bool _shouldShowFactoryNumber() {
    return _selectedIdCardType == 'تغيير بيانات' ||
        _selectedIdCardType == 'تجديد' ||
        _selectedIdCardType == 'بدل تالف';
  }

  bool _shouldShowFormNumber() {
    return _selectedServiceType != 'شهادات الميلاد';
  }

  List<String> _getServiceLevels() {
    if (_selectedServiceType == 'شهادات الميلاد') {
      return kBirthCertificateLevels;
    } else if (_selectedServiceType == 'شهادات الوفاة') {
      return kDeathCertificateLevels;
    } else if (_selectedServiceType == 'شهادات الزواج') {
      return kMarriageCertificateLevels;
    } else if (_selectedServiceType == 'شهادات الطلاق') {
      return kDivorceCertificateLevels;
    }
    return kServiceLevels;
  }

  // ========== دوال رفع الصور ==========

  Future<String?> _uploadImageToCloudinary(XFile imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/${AppConstants.cloudinaryCloudName}/image/upload',
      );

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = AppConstants.cloudinaryUploadPreset;

      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: imageFile.name),
      );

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

  // ========== دالة الحفظ ==========

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى مراجعة الحقول المطلوبة',
        Colors.orange,
      );
      return;
    }

    if (_hasInsurance == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار تأمين', Colors.orange);
      return;
    }

    if (_hasPowerOfAttorney == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار توكيل', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // رفع الصور
      if (_selectedImages.isNotEmpty && _uploadedImageUrls.isEmpty) {
        await _uploadAllImages();
      }

      // تجهيز البيانات
      final customerData = <String, dynamic>{
        'type': 'السجل المدني',
        'branch': _selectedBranch,
        'customerName': _customerNameController.text.trim(),
        'nationalId': _nationalIdController.text.trim(),
        'phone1': _phone1Controller.text.trim(),
        'phone2': _phone2Controller.text.trim(),
        'serviceType': _selectedServiceType,
        'serviceLevel': _selectedServiceLevel,
        'hasInsurance': _hasInsurance,
        'hasPowerOfAttorney': _hasPowerOfAttorney,
        'passportStatus': 'معلق',
        'images': _uploadedImageUrls,
        'timestamp': FieldValue.serverTimestamp(),
        'date': DateTime.now().toString().split(' ')[0],
        'createdAt': DateTime.now().toIso8601String(),
      };

      // إضافة رقم الاستمارة
      if (_shouldShowFormNumber()) {
        customerData['formNumber'] = _formNumberController.text.trim();
      }

      // بيانات بطاقة الرقم القومي
      if (_selectedServiceType == 'بطاقات الرقم القومي') {
        customerData['idCardType'] = _selectedIdCardType;
        if (_shouldShowFactoryNumber()) {
          customerData['factoryNumber'] = _factoryNumberController.text.trim();
          customerData['factoryLetters'] = _factoryLettersController.text
              .trim();
        }
      }

      // بيانات شهادة الوفاة
      if (_selectedServiceType == 'شهادات الوفاة') {
        customerData['applicantName'] = _applicantNameController.text.trim();
        customerData['applicantNationalId'] = _applicantNationalIdController
            .text
            .trim();
        customerData['deceasedMotherName'] = _deceasedMotherNameController.text
            .trim();
        customerData['deathFactoryNumber'] = _deathFactoryNumberController.text
            .trim();
        customerData['deathFactoryLetters'] = _deathFactoryLettersController
            .text
            .trim();
      }

      // بيانات شهادة الزواج/الطلاق
      if (_selectedServiceType == 'شهادات الزواج' ||
          _selectedServiceType == 'شهادات الطلاق') {
        customerData['husbandName'] = _husbandNameController.text.trim();
        customerData['husbandNationalId'] = _husbandNationalIdController.text
            .trim();
        customerData['husbandMotherName'] = _husbandMotherNameController.text
            .trim();
        customerData['wifeName'] = _wifeNameController.text.trim();
        customerData['wifeNationalId'] = _wifeNationalIdController.text.trim();
        customerData['wifeMotherName'] = _wifeMotherNameController.text.trim();

        final applicantKey = _selectedServiceType == 'شهادات الزواج'
            ? 'marriageApplicantName'
            : 'divorceApplicantName';
        customerData[applicantKey] = _marriageApplicantNameController.text
            .trim();

        final applicantIdKey = _selectedServiceType == 'شهادات الزواج'
            ? 'marriageApplicantNationalId'
            : 'divorceApplicantNationalId';
        customerData[applicantIdKey] = _marriageApplicantNationalIdController
            .text
            .trim();

        final factoryNumKey = _selectedServiceType == 'شهادات الزواج'
            ? 'marriageFactoryNumber'
            : 'divorceFactoryNumber';
        customerData[factoryNumKey] = _marriageFactoryNumberController.text
            .trim();

        final factoryLetKey = _selectedServiceType == 'شهادات الزواج'
            ? 'marriageFactoryLetters'
            : 'divorceFactoryLetters';
        customerData[factoryLetKey] = _marriageFactoryLettersController.text
            .trim();
      }

      // بيانات التوكيل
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

    // مسح جميع الـ Controllers
    _customerNameController.clear();
    _nationalIdController.clear();
    _birthDateController.clear();
    _birthProvinceController.clear();
    _genderController.clear();
    _phone1Controller.clear();
    _phone2Controller.clear();
    _formNumberController.clear();
    _factoryNumberController.clear();
    _factoryLettersController.clear();
    _applicantNameController.clear();
    _applicantNationalIdController.clear();
    _deceasedMotherNameController.clear();
    _deathFactoryNumberController.clear();
    _deathFactoryLettersController.clear();
    _husbandNameController.clear();
    _husbandNationalIdController.clear();
    _husbandMotherNameController.clear();
    _wifeNameController.clear();
    _wifeNationalIdController.clear();
    _wifeMotherNameController.clear();
    _marriageApplicantNameController.clear();
    _marriageApplicantNationalIdController.clear();
    _marriageFactoryNumberController.clear();
    _marriageFactoryLettersController.clear();
    _powerOfAttorneyNumberController.clear();
    _powerOfAttorneyLetterController.clear();
    _powerOfAttorneyYearController.clear();

    setState(() {
      _selectedBranch = _branchHelper.selectedBranch;
      _selectedServiceType = null;
      _selectedServiceLevel = null;
      _selectedIdCardType = null;
      _hasInsurance = null;
      _hasPowerOfAttorney = null;
      _selectedImages.clear();
      _uploadedImageUrls.clear();
    });
  }

  // ========== بناء الـ UI ==========

  Widget _buildFactoryNumberField({
    required TextEditingController numberController,
    required TextEditingController lettersController,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: numberController,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: 'رقم المصنع (7 أرقام) *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 10,
                ),
              ),
              keyboardType: TextInputType.number,
              maxLength: 7,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                if (value.length != 7) return '7 أرقام';
                return null;
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: lettersController,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'الحروف *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 10,
                ),
              ),
              maxLength: 2,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z]')),
                TextInputFormatter.withFunction((oldValue, newValue) {
                  return newValue.copyWith(text: newValue.text.toUpperCase());
                }),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                if (value.length != 2) return 'حرفين';
                return null;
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
      // عرض الفرع أو اختياره
      if (_shouldShowBranchDropdown)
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
        BranchDisplayWidget(branchName: _selectedBranch!),

      // نوع الخدمة
      SharedDropdown<String>(
        labelText: 'نوع الخدمة',
        icon: Icons.miscellaneous_services,
        selectedValue: _selectedServiceType,
        items: kServiceTypes,
        onChanged: (value) {
          setState(() {
            _selectedServiceType = value;
            _selectedServiceLevel = null;
            if (value != 'بطاقات الرقم القومي') {
              _selectedIdCardType = null;
              _factoryNumberController.clear();
              _factoryLettersController.clear();
            }
            if (value == 'شهادات الميلاد') {
              _formNumberController.clear();
            }
            // مسح حقول شهادة الوفاة
            if (value != 'شهادات الوفاة') {
              _applicantNameController.clear();
              _applicantNationalIdController.clear();
              _deceasedMotherNameController.clear();
              _deathFactoryNumberController.clear();
              _deathFactoryLettersController.clear();
            }
            // مسح حقول الزواج والطلاق
            if (value != 'شهادات الزواج' && value != 'شهادات الطلاق') {
              _husbandNameController.clear();
              _husbandNationalIdController.clear();
              _husbandMotherNameController.clear();
              _wifeNameController.clear();
              _wifeNationalIdController.clear();
              _wifeMotherNameController.clear();
              _marriageApplicantNameController.clear();
              _marriageApplicantNationalIdController.clear();
              _marriageFactoryNumberController.clear();
              _marriageFactoryLettersController.clear();
            }
          });
        },
        validator: (value) => value == null ? 'يرجى اختيار نوع الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

      // مستوى الخدمة
      SharedDropdown<String>(
        labelText: 'مستوى الخدمة',
        icon: Icons.speed,
        selectedValue: _selectedServiceLevel,
        items: _getServiceLevels(),
        onChanged: (value) => setState(() => _selectedServiceLevel = value),
        validator: (value) => value == null ? 'يرجى اختيار مستوى الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

      // نوع البطاقة
      if (_selectedServiceType == 'بطاقات الرقم القومي')
        SharedDropdown<String>(
          labelText: 'نوع البطاقة',
          icon: Icons.badge,
          selectedValue: _selectedIdCardType,
          items: kIdCardTypes,
          onChanged: (value) {
            setState(() {
              _selectedIdCardType = value;
              if (!_shouldShowFactoryNumber()) {
                _factoryNumberController.clear();
                _factoryLettersController.clear();
              }
            });
          },
          validator: (value) =>
              value == null ? 'يرجى اختيار نوع البطاقة' : null,
          itemLabelBuilder: (item) => item,
        ),

      // رقم المصنع للبطاقة
      if (_shouldShowFactoryNumber())
        _buildFactoryNumberField(
          numberController: _factoryNumberController,
          lettersController: _factoryLettersController,
        ),

      // اسم العميل/المتوفى
      if (_selectedServiceType != 'شهادات الزواج' &&
          _selectedServiceType != 'شهادات الطلاق')
        SharedTextField(
          controller: _customerNameController,
          labelText: _selectedServiceType == 'شهادات الوفاة'
              ? 'اسم المتوفى'
              : 'اسم العميل',
          icon: Icons.person,
          validator: (value) => ValidationHelpers.validateRequired(
            value,
            _selectedServiceType == 'شهادات الوفاة'
                ? 'اسم المتوفى'
                : 'اسم العميل',
          ),
        ),

      // الرقم القومي
      if (_selectedServiceType != 'شهادات الزواج' &&
          _selectedServiceType != 'شهادات الطلاق')
        SharedTextField(
          controller: _nationalIdController,
          labelText: _selectedServiceType == 'شهادات الوفاة'
              ? 'الرقم القومي للمتوفى'
              : 'الرقم القومي',
          icon: Icons.credit_card,
          keyboardType: TextInputType.number,
          maxLength: 14,
          isRequired: _selectedServiceType != 'شهادات الوفاة',
          validator: (value) {
            if (_selectedServiceType == 'شهادات الوفاة') {
              if (value != null && value.isNotEmpty && value.length != 14) {
                return 'الرقم القومي يجب أن يكون 14 رقم';
              }
              return null;
            }
            return ValidationHelpers.validateNationalId(value);
          },
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),

      // البيانات المستخرجة من الرقم القومي
      if (_nationalIdController.text.length == 14 &&
          _selectedServiceType != 'شهادات الزواج' &&
          _selectedServiceType != 'شهادات الطلاق') ...[
        SharedTextField(
          controller: _birthDateController,
          labelText: 'تاريخ الميلاد',
          icon: Icons.cake,
          readOnly: true,
          isRequired: false,
        ),
        SharedTextField(
          controller: _birthProvinceController,
          labelText: 'محافظة الميلاد',
          icon: Icons.location_city,
          readOnly: true,
          isRequired: false,
        ),
        SharedTextField(
          controller: _genderController,
          labelText: 'النوع',
          icon: Icons.person_outline,
          readOnly: true,
          isRequired: false,
        ),
      ],

      // اسم أم المتوفى
      if (_selectedServiceType == 'شهادات الوفاة')
        SharedTextField(
          controller: _deceasedMotherNameController,
          labelText: 'اسم أم المتوفى',
          icon: Icons.person_outline,
          isRequired: false,
        ),

      // حقول شهادة الوفاة
      if (_selectedServiceType == 'شهادات الوفاة') ...[
        SharedTextField(
          controller: _applicantNameController,
          labelText: 'اسم مقدم الطلب',
          icon: Icons.person_outline,
          validator: (value) =>
              ValidationHelpers.validateRequired(value, 'اسم مقدم الطلب'),
        ),
        SharedTextField(
          controller: _applicantNationalIdController,
          labelText: 'الرقم القومي لمقدم الطلب',
          icon: Icons.badge,
          keyboardType: TextInputType.number,
          maxLength: 14,
          validator: ValidationHelpers.validateNationalId,
        ),
        _buildFactoryNumberField(
          numberController: _deathFactoryNumberController,
          lettersController: _deathFactoryLettersController,
        ),
      ],

      // حقول شهادة الزواج والطلاق
      if (_selectedServiceType == 'شهادات الزواج' ||
          _selectedServiceType == 'شهادات الطلاق') ...[
        SharedTextField(
          controller: _husbandNameController,
          labelText: 'اسم الزوج',
          icon: Icons.person,
          validator: (value) =>
              ValidationHelpers.validateRequired(value, 'اسم الزوج'),
        ),
        SharedTextField(
          controller: _husbandNationalIdController,
          labelText: 'الرقم القومي للزوج',
          icon: Icons.credit_card,
          keyboardType: TextInputType.number,
          maxLength: 14,
          isRequired: false,
          validator: (value) {
            if (value != null && value.isNotEmpty && value.length != 14) {
              return 'الرقم القومي يجب أن يكون 14 رقم';
            }
            return null;
          },
        ),
        SharedTextField(
          controller: _husbandMotherNameController,
          labelText: 'اسم أم الزوج',
          icon: Icons.person_outline,
          isRequired: false,
        ),
        SharedTextField(
          controller: _wifeNameController,
          labelText: 'اسم الزوجة',
          icon: Icons.person,
          validator: (value) =>
              ValidationHelpers.validateRequired(value, 'اسم الزوجة'),
        ),
        SharedTextField(
          controller: _wifeNationalIdController,
          labelText: 'الرقم القومي للزوجة',
          icon: Icons.credit_card,
          keyboardType: TextInputType.number,
          maxLength: 14,
          isRequired: false,
          validator: (value) {
            if (value != null && value.isNotEmpty && value.length != 14) {
              return 'الرقم القومي يجب أن يكون 14 رقم';
            }
            return null;
          },
        ),
        SharedTextField(
          controller: _wifeMotherNameController,
          labelText: 'اسم أم الزوجة',
          icon: Icons.person_outline,
          isRequired: false,
        ),
        SharedTextField(
          controller: _marriageApplicantNameController,
          labelText: 'اسم مقدم الطلب',
          icon: Icons.person_pin,
          validator: (value) =>
              ValidationHelpers.validateRequired(value, 'اسم مقدم الطلب'),
        ),
        SharedTextField(
          controller: _marriageApplicantNationalIdController,
          labelText: 'الرقم القومي لمقدم الطلب',
          icon: Icons.badge,
          keyboardType: TextInputType.number,
          maxLength: 14,
          validator: ValidationHelpers.validateNationalId,
        ),
        _buildFactoryNumberField(
          numberController: _marriageFactoryNumberController,
          lettersController: _marriageFactoryLettersController,
        ),
      ],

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

      // رقم الهاتف الثاني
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
      if (_shouldShowFormNumber())
        SharedTextField(
          controller: _formNumberController,
          labelText: 'رقم الاستمارة',
          icon: Icons.description,
          keyboardType: TextInputType.number,
          validator: (value) =>
              ValidationHelpers.validateRequired(value, 'رقم الاستمارة'),
        ),

      // التأمين
      SharedRadioGroup(
        label: 'تأمين',
        groupValue: _hasInsurance,
        onChanged: (value) => setState(() => _hasInsurance = value),
      ),

      // التوكيل
      SharedRadioGroup(
        label: 'توكيل',
        groupValue: _hasPowerOfAttorney,
        onChanged: (value) => setState(() => _hasPowerOfAttorney = value),
      ),

      // بيانات التوكيل
      if (_hasPowerOfAttorney == 'نعم')
        PowerOfAttorneySection(
          numberController: _powerOfAttorneyNumberController,
          letterController: _powerOfAttorneyLetterController,
          yearController: _powerOfAttorneyYearController,
          isLargeScreen: isLargeScreen,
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
                PageTitleWidget(
                  title: 'نموذج تسجيل السجل المدني',
                  isLargeScreen: isLargeScreen,
                ),
                const SizedBox(height: 30),

                // جميع حقول النموذج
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

                const SizedBox(height: 20),

                // قسم الصور
                Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => SharedUtils.showImageSourceDialog(
                          context,
                          (source) async {
                            try {
                              final XFile? pickedFile = await _picker.pickImage(
                                source: source,
                                maxWidth: 1920,
                                maxHeight: 1080,
                                imageQuality: 85,
                              );

                              if (pickedFile != null) {
                                setState(() => _selectedImages.add(pickedFile));
                                SharedUtils.showSnackBar(
                                  context,
                                  '✅ تم إضافة الصورة',
                                  Colors.green,
                                );
                              }
                            } catch (e) {
                              SharedUtils.showSnackBar(
                                context,
                                '❌ خطأ في اختيار الصورة: ${e.toString()}',
                                Colors.red,
                              );
                            }
                          },
                        ),
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('إضافة صور/مستندات'),
                        style: AppTheme.getOutlinedButtonStyle(),
                      ),
                      const SizedBox(height: 15),

                      // عرض الصور
                      ImagePreviewWidget(
                        selectedImages: _selectedImages,
                        onRemoveImage: _removeImage,
                      ),

                      // مؤشر رفع الصور
                      if (_isUploadingImages) ...[
                        const SizedBox(height: 15),
                        const UploadProgressWidget(),
                      ],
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
