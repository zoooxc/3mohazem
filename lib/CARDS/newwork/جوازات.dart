// ignore_for_file: file_names, library_private_types_in_public_api, use_build_context_synchronously, deprecated_member_use
//جوازات - نسخة محسّنة مع بيانات الدفع وبيانات مقدم الطلب

import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/fixedcontent.dart';
import 'package:abo_fotouh/%D9%85%D9%83%D9%88%D9%86%D8%A7%D8%AA/scanner.dart';
import 'package:abo_fotouh/مكونات/addhelper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const List<String> kServiceTypes = [
  'تعديل بيانات',
  'جديد',
  'تالف/بدل فاقد',
  'تجديد',
];
const List<String> kServiceLevels = ['عادي', 'عاجل', 'VIP', 'VIP 01'];

class PassportCreatCustomer extends StatefulWidget {
  final String username;
  final String officeName;
  const PassportCreatCustomer({
    super.key,
    required this.officeName,
    required this.username,
  });

  @override
  _PassportCreatCustomerState createState() => _PassportCreatCustomerState();
}

class _PassportCreatCustomerState extends State<PassportCreatCustomer> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();
  final FocusNode _formNumberFocusNode = FocusNode();

  late BranchHelper _branchHelper;
  String? _selectedBranch;

  // حقول النموذج
  String? _selectedServiceType;
  String? _selectedServiceLevel;
  final _customerNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _formNumberController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthProvinceController = TextEditingController();
  String? _hasInsurance;
  String? _hasPowerOfAttorney;
  final _powerOfAttorneyNumberController = TextEditingController();
  final _powerOfAttorneyLetterController = TextEditingController();
  final _powerOfAttorneyYearController = TextEditingController();
  bool _isLoading = false;

  // ===== مضاف: متغيرات "لنفسه/لغيره" =====
  String? _selectedLearningFor;
  String? _selectedRelationship;

  // ===== مضاف: متغيرات بيانات مقدم الطلب =====
  final _applicantNameController = TextEditingController();
  final _applicantNationalIdController = TextEditingController();
  final _factoryNumberController = TextEditingController();
  final _issueDateController = TextEditingController();
  final _expiryDateController = TextEditingController();

  // الصور
  final List<XFile> _selectedImages = [];
  final List<String> _uploadedImageUrls = [];
  bool _isUploadingImages = false;

  // بيانات الدفع
  Map<String, dynamic>? _paymentData;

  @override
  void initState() {
    super.initState();
    _branchHelper = BranchHelper.initializeBranches(widget.officeName);
    _selectedBranch = _branchHelper.selectedBranch;
    _nationalIdController.addListener(_onNationalIdChanged);
    _formNumberFocusNode.addListener(() {
      if (!_formNumberFocusNode.hasFocus) {
        String barcode = _formNumberController.text.trim();
        if (barcode.isNotEmpty) {
          _validateFormBarcode(barcode);
        }
      }
    });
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

  Future<void> _validateFormBarcode(String barcode) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final formQuery = await _firestore
          .collection('forms')
          .where('barcode', isEqualTo: barcode)
          .limit(1)
          .get();

      if (mounted) Navigator.of(context).pop();

      if (formQuery.docs.isEmpty) {
        _formNumberController.clear();
        SharedUtils.showSnackBar(
          context,
          '❌ الاستمارة لم يقم المكتب بمسحها',
          Colors.red,
        );
        return;
      }

      final formData = formQuery.docs.first.data();

      if (formData['service'] != 'جوازات') {
        _formNumberController.clear();
        SharedUtils.showSnackBar(
          context,
          '❌ هذه الاستمارة ليست للجوازات',
          Colors.red,
        );
        return;
      }

      if (formData['owner'] != widget.username) {
        _formNumberController.clear();
        SharedUtils.showSnackBar(
          context,
          '❌ الاستمارة ليست على عهدتك',
          Colors.red,
        );
        return;
      }

      if (formData['status'] != 'جديده') {
        _formNumberController.clear();
        SharedUtils.showSnackBar(
          context,
          '⚠️ هذه الاستمارة بحالة: ${formData['status']}',
          Colors.orange,
        );
        return;
      }

      SharedUtils.showSnackBar(
        context,
        '✅ تم التحقق من رقم الاستمارة: $barcode',
        Colors.green,
      );
    } catch (e) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      SharedUtils.showSnackBar(
        context,
        '❌ خطأ في التحقق: ${e.toString()}',
        Colors.red,
      );
    }
  }

  Future<void> _scanBarcode() async {
    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
      );

      if (result != null && result is String) {
        setState(() {
          _formNumberController.text = result;
        });
        _validateFormBarcode(result);
      }
    } catch (e) {
      SharedUtils.showSnackBar(
        context,
        '❌ خطأ في مسح الباركود: ${e.toString()}',
        Colors.red,
      );
    }
  }

  // ===== مضاف: اختيار تاريخ الإصدار (شهر/سنة) =====
  Future<void> _selectIssueDate() async {
    final DateTime now = DateTime.now();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        int selectedMonth = now.month;
        int selectedYear = now.year;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'اختر تاريخ الإصدار',
                textAlign: TextAlign.right,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<int>(
                    value: selectedMonth,
                    isExpanded: true,
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(
                          '${index + 1}',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                    onChanged: (value) {
                      setState(() => selectedMonth = value!);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButton<int>(
                    value: selectedYear,
                    isExpanded: true,
                    items: List.generate(50, (index) {
                      int year = now.year - index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text('$year', textAlign: TextAlign.center),
                      );
                    }),
                    onChanged: (value) {
                      setState(() => selectedYear = value!);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    this.setState(() {
                      _issueDateController.text =
                          '$selectedMonth/$selectedYear';
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('تأكيد'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===== مضاف: اختيار تاريخ الانتهاء (يوم/شهر/سنة) =====
  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('ar', 'EG'),
    );

    if (picked != null) {
      setState(() {
        _expiryDateController.text =
            '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  @override
  void dispose() {
    _nationalIdController.removeListener(_onNationalIdChanged);
    _formNumberFocusNode.dispose();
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
    _applicantNameController.dispose();
    _applicantNationalIdController.dispose();
    _factoryNumberController.dispose();
    _issueDateController.dispose();
    _expiryDateController.dispose();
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
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
    SharedUtils.showSnackBar(context, '🗑️ تم حذف الصورة', Colors.grey);
  }

  Future<void> _showPaymentDialog() async {
    final result = await PaymentDialog.show(context);
    if (result != null) {
      setState(() {
        _paymentData = result;
      });
      SharedUtils.showSnackBar(
        context,
        '✅ تم تسجيل بيانات الدفع',
        Colors.green,
      );
    }
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى مراجعة الحقول المطلوبة.',
        Colors.orange,
      );
      return;
    }
    if (_branchHelper.shouldShowDropdown && _selectedBranch == null) {
      SharedUtils.showSnackBar(context, '⚠️ يرجى اختيار الفرع', Colors.orange);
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

    // التحقق من بيانات الدفع
    if (_paymentData == null) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى إدخال بيانات الدفع',
        Colors.orange,
      );
      return;
    }

    // ===== مضاف: التحقق من بيانات مقدم الطلب إذا اختار "لغيره" =====
    if (_selectedLearningFor == null) {
      SharedUtils.showSnackBar(
        context,
        '⚠️ يرجى اختيار لنفسه أو لغيره',
        Colors.orange,
      );
      return;
    }

    if (_selectedLearningFor == 'لغيره') {
      if (_selectedRelationship == null) {
        SharedUtils.showSnackBar(
          context,
          '⚠️ يرجى اختيار صلة القرابة',
          Colors.orange,
        );
        return;
      }

      if (_applicantNameController.text.trim().isEmpty ||
          _applicantNationalIdController.text.trim().isEmpty ||
          _factoryNumberController.text.trim().isEmpty ||
          _issueDateController.text.trim().isEmpty ||
          _expiryDateController.text.trim().isEmpty) {
        SharedUtils.showSnackBar(
          context,
          '⚠️ يرجى إكمال بيانات مقدم الطلب',
          Colors.orange,
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      if (_selectedImages.isNotEmpty && _uploadedImageUrls.isEmpty) {
        await _uploadAllImages();
      }

      final customerData = <String, dynamic>{
        'type': 'جوازات',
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

        // ===== مضاف: بيانات "لنفسه/لغيره" =====
        'learningFor': _selectedLearningFor,
        'relationship': _selectedRelationship,

        // بيانات الدفع
        'payment': {
          'totalAmount': _paymentData!['totalAmount'],
          'paidAmount': _paymentData!['paidAmount'],
          'remainingAmount': _paymentData!['remainingAmount'],
          'paymentStatus': _paymentData!['paymentStatus'],
          'paymentDate': DateTime.now().toIso8601String(),
        },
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

      // ===== مضاف: حفظ بيانات مقدم الطلب إذا اختار "لغيره" =====
      if (_selectedLearningFor == 'لغيره') {
        customerData['applicantInfo'] = {
          'applicantName': _applicantNameController.text.trim(),
          'applicantNationalId': _applicantNationalIdController.text.trim(),
          'factoryNumber': _factoryNumberController.text.trim(),
          'issueDate': _issueDateController.text.trim(),
          'expiryDate': _expiryDateController.text.trim(),
        };
      }

      await _firestore.collection('customers').add(customerData);
      SharedUtils.showSnackBar(
        context,
        '✅ تم حفظ البيانات بنجاح!',
        Colors.green,
      );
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
    _applicantNameController.clear();
    _applicantNationalIdController.clear();
    _factoryNumberController.clear();
    _issueDateController.clear();
    _expiryDateController.clear();

    setState(() {
      _selectedBranch = _branchHelper.selectedBranch;
      _selectedServiceType = null;
      _selectedServiceLevel = null;
      _hasInsurance = null;
      _hasPowerOfAttorney = null;
      _selectedLearningFor = null;
      _selectedRelationship = null;
      _selectedImages.clear();
      _uploadedImageUrls.clear();
      _paymentData = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    final List<Widget> formFields = [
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
      // ===== مضاف: اختيار "لنفسه/لغيره" وصلة القرابة =====
      LearningForWidget(
        selectedLearningFor: _selectedLearningFor,
        selectedRelationship: _selectedRelationship,
        onLearningForChanged: (value) => setState(() {
          _selectedLearningFor = value;
          if (value == 'لنفسه') {
            _selectedRelationship = null;
            _applicantNameController.clear();
            _applicantNationalIdController.clear();
            _factoryNumberController.clear();
            _issueDateController.clear();
            _expiryDateController.clear();
          }
        }),
        onRelationshipChanged: (value) => setState(() {
          _selectedRelationship = value;
        }),
      ),

      // ===== مضاف: قسم بيانات مقدم الطلب (يظهر فقط إذا اختار "لغيره") =====
      if (_selectedLearningFor == 'لغيره') ...[
        const SizedBox(height: 10),
        ApplicantInfoSection(
          applicantNameController: _applicantNameController,
          applicantNationalIdController: _applicantNationalIdController,
          factoryNumberController: _factoryNumberController,
          issueDateController: _issueDateController,
          expiryDateController: _expiryDateController,
          isLargeScreen: isLargeScreen,
          onIssueDateTap: _selectIssueDate,
          onExpiryDateTap: _selectExpiryDate,
        ),
      ],

      SharedDropdown<String>(
        labelText: 'نوع الخدمة',
        icon: Icons.miscellaneous_services,
        selectedValue: _selectedServiceType,
        items: kServiceTypes,
        onChanged: (value) => setState(() => _selectedServiceType = value),
        validator: (value) => value == null ? 'يرجى اختيار نوع الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

      SharedDropdown<String>(
        labelText: 'مستوى الخدمة',
        icon: Icons.speed,
        selectedValue: _selectedServiceLevel,
        items: kServiceLevels,
        onChanged: (value) => setState(() => _selectedServiceLevel = value),
        validator: (value) => value == null ? 'يرجى اختيار مستوى الخدمة' : null,
        itemLabelBuilder: (item) => item,
      ),

      SharedTextField(
        controller: _customerNameController,
        labelText: 'اسم العميل',
        icon: Icons.person,
        validator: (value) =>
            value == null || value.isEmpty ? 'يرجى إدخال اسم العميل' : null,
      ),

      SharedTextField(
        controller: _nationalIdController,
        labelText: 'الرقم القومي',
        icon: Icons.credit_card,
        keyboardType: TextInputType.number,
        maxLength: 14,
        validator: (value) {
          if (value == null || value.isEmpty) return 'يرجى إدخال الرقم القومي';
          if (value.length != 14) return 'الرقم القومي يجب أن يكون 14 رقم';
          return null;
        },
      ),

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
        controller: _phone1Controller,
        labelText: 'رقم الهاتف الأساسي',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 11,
        validator: (value) {
          if (value == null || value.isEmpty) return 'يرجى إدخال رقم الهاتف';
          if (value.length != 11) return 'رقم الهاتف يجب أن يكون 11 رقماً';
          if (!value.startsWith('01')) return 'رقم الهاتف يجب أن يبدأ بـ 01';
          if (int.tryParse(value) == null) return 'يرجى إدخال أرقام فقط';
          return null;
        },
      ),

      SharedTextField(
        controller: _phone2Controller,
        labelText: 'رقم هاتف آخر',
        icon: Icons.phone_android,
        keyboardType: TextInputType.phone,
        maxLength: 11,
        isRequired: false,
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            if (value.length != 11) return 'رقم الهاتف يجب أن يكون 11 رقماً';
            if (!value.startsWith('01')) return 'رقم الهاتف يجب أن يبدأ بـ 01';
            if (int.tryParse(value) == null) return 'يرجى إدخال أرقام فقط';
          }
          return null;
        },
      ),

      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SharedTextField(
              controller: _formNumberController,
              focusNode: _formNumberFocusNode,
              labelText: 'رقم الاستمارة',
              icon: Icons.description,
              keyboardType: TextInputType.number,
              validator: (value) => value == null || value.isEmpty
                  ? 'يرجى إدخال رقم الاستمارة'
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _scanBarcode,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.qr_code_scanner,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      SharedRadioGroup(
        label: 'تأمين',
        groupValue: _hasInsurance,
        onChanged: (value) => setState(() => _hasInsurance = value),
      ),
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
                PageTitleWidget(
                  title: '📋 نموذج تسجيل الجوازات',
                  isLargeScreen: isLargeScreen,
                ),
                const SizedBox(height: 30),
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

                // ===== مضاف: قسم بيانات الدفع =====
                const SizedBox(height: 20),
                Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _showPaymentDialog,
                        icon: const Icon(Icons.payments, color: Colors.white),
                        label: Text(
                          _paymentData == null
                              ? 'إضافة بيانات الدفع *'
                              : 'تعديل بيانات الدفع ✓',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: AppTheme.getElevatedButtonStyle(
                          backgroundColor: _paymentData == null
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                      if (_paymentData != null) ...[
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.green.shade300,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_paymentData!['totalAmount']} جنيه',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'الإجمالي:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_paymentData!['paidAmount']} جنيه',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const Text(
                                    'المدفوع:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_paymentData!['remainingAmount']} جنيه',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          _paymentData!['remainingAmount'] > 0
                                          ? Colors.orange
                                          : Colors.green,
                                    ),
                                  ),
                                  const Text(
                                    'المتبقي:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),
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
                SaveButtonWidget(
                  isLoading: _isLoading || _isUploadingImages,
                  onPressed: _saveData,
                  isLargeScreen: isLargeScreen,
                ),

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
