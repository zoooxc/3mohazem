// ignore_for_file: library_private_types_in_public_api

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

// ====== الثوابت المشتركة ======
class AppConstants {
  // الألوان
  static const Color primaryColor = Color(0xFF667eea);
  static const Color secondaryColor = Color(0xFF764ba2);

  // Cloudinary
  static const String cloudinaryCloudName = 'dxjotauy8';
  static const String cloudinaryUploadPreset = 'hazemabo';

  // خيارات مشتركة
  static const List<String> yesNoOptions = ['نعم', 'لا'];
  static const List<String> branches = ['شالي', 'ابوالفتوح'];

  // خيارات الدائرة
  static const List<String> learningForOptions = ['لنفسه', 'لغيره'];

  // خيارات صلة القرابة - محدث
  static const List<String> relationshipOptions = [
    'زوجته',
    'زوجة أخ',
    'أخت',
    'ابن',
    'ابنة',
    'والده',
    'والدته',
    'أم',
  ];
}

// ====== الثيمات المشتركة ======
class AppTheme {
  // تدرج الخلفية
  static const Gradient backgroundGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
  );

  // تنسيق الـ Card
  static RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(25),
  );

  // تنسيق InputDecoration
  static InputDecoration getInputDecoration({
    required String labelText,
    required IconData icon,
    bool isRequired = true,
    bool readOnly = false,
  }) {
    return InputDecoration(
      labelText: isRequired ? '$labelText *' : labelText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      prefixIcon: Icon(icon, color: AppConstants.secondaryColor),
      filled: true,
      fillColor: readOnly ? Colors.grey[100] : Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
    );
  }

  // تنسيق الأزرار
  static ButtonStyle getElevatedButtonStyle({Color? backgroundColor}) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppConstants.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      elevation: 5,
    );
  }

  static ButtonStyle getOutlinedButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppConstants.secondaryColor,
      side: const BorderSide(color: AppConstants.secondaryColor, width: 2),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

// ====== Shared TextField Widget ======
class SharedTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final int? maxLength;
  final bool isRequired;
  final bool readOnly;
  final bool isDateField;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  const SharedTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.maxLength,
    this.isRequired = true,
    this.readOnly = false,
    this.isDateField = false,
    this.onTap,
    this.inputFormatters,
    this.focusNode,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlign: TextAlign.right,
        readOnly: readOnly || isDateField,
        onTap: onTap,
        decoration: AppTheme.getInputDecoration(
          labelText: labelText,
          icon: icon,
          isRequired: isRequired,
          readOnly: readOnly,
        ),
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator,
        inputFormatters: inputFormatters,
      ),
    );
  }
}

// ====== Shared Dropdown Widget ======
class SharedDropdown<T> extends StatelessWidget {
  final String labelText;
  final IconData icon;
  final T? selectedValue;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String Function(T) itemLabelBuilder;

  const SharedDropdown({
    super.key,
    required this.labelText,
    required this.icon,
    required this.selectedValue,
    required this.items,
    required this.onChanged,
    required this.validator,
    required this.itemLabelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: DropdownButtonFormField<T>(
        value: selectedValue,
        decoration:
            AppTheme.getInputDecoration(
              labelText: labelText,
              icon: icon,
            ).copyWith(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 20,
              ),
            ),
        isExpanded: true,
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(itemLabelBuilder(item)),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }
}

// ====== Shared Radio Group Widget ======
class SharedRadioGroup extends StatelessWidget {
  final String label;
  final String? groupValue;
  final ValueChanged<String?> onChanged;
  final List<String> options;

  const SharedRadioGroup({
    super.key,
    required this.label,
    required this.groupValue,
    required this.onChanged,
    this.options = AppConstants.yesNoOptions,
  });

  @override
  Widget build(BuildContext context) {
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
            children: options.map((option) {
              return Flexible(
                child: RadioListTile<String>(
                  title: Text(option, style: const TextStyle(fontSize: 14)),
                  value: option,
                  groupValue: groupValue,
                  onChanged: onChanged,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AppConstants.primaryColor,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ====== Learning For Widget (الدائرة وصلة القرابة) ======
class LearningForWidget extends StatelessWidget {
  final String? selectedLearningFor;
  final String? selectedRelationship;
  final ValueChanged<String?> onLearningForChanged;
  final ValueChanged<String?> onRelationshipChanged;
  final String? Function(String?)? learningForValidator;
  final String? Function(String?)? relationshipValidator;

  const LearningForWidget({
    super.key,
    required this.selectedLearningFor,
    required this.selectedRelationship,
    required this.onLearningForChanged,
    required this.onRelationshipChanged,
    this.learningForValidator,
    this.relationshipValidator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        children: [
          // اختيار الدائرة (لنفسه / لغيره)
          SharedDropdown<String>(
            labelText: 'الخدمه لمن',
            icon: Icons.person_outline,
            selectedValue: selectedLearningFor,
            items: AppConstants.learningForOptions,
            onChanged: (value) {
              onLearningForChanged(value);
              // إذا اختار "لنفسه"، نمسح اختيار صلة القرابة
              if (value == 'لنفسه') {
                onRelationshipChanged(null);
              }
            },
            validator:
                learningForValidator ??
                (value) => value == null || value.isEmpty
                    ? 'يرجى اختيار الدائرة'
                    : null,
            itemLabelBuilder: (item) => item,
          ),

          // إظهار قائمة صلة القرابة فقط إذا اختار "لغيره"
          if (selectedLearningFor == 'لغيره') ...[
            const SizedBox(height: 15),
            SharedDropdown<String>(
              labelText: 'صلة القرابة',
              icon: Icons.family_restroom,
              selectedValue: selectedRelationship,
              items: AppConstants.relationshipOptions,
              onChanged: onRelationshipChanged,
              validator:
                  relationshipValidator ??
                  (value) => value == null || value.isEmpty
                      ? 'يرجى اختيار صلة القرابة'
                      : null,
              itemLabelBuilder: (item) => item,
            ),
          ],
        ],
      ),
    );
  }
}

// ====== NEW: Applicant Info Section (بيانات مقدم الطلب) ======
class ApplicantInfoSection extends StatelessWidget {
  final TextEditingController applicantNameController;
  final TextEditingController applicantNationalIdController;
  final TextEditingController factoryNumberController;
  final TextEditingController issueDateController;
  final TextEditingController expiryDateController;
  final bool isLargeScreen;
  final VoidCallback? onIssueDateTap;
  final VoidCallback? onExpiryDateTap;

  const ApplicantInfoSection({
    super.key,
    required this.applicantNameController,
    required this.applicantNationalIdController,
    required this.factoryNumberController,
    required this.issueDateController,
    required this.expiryDateController,
    required this.isLargeScreen,
    this.onIssueDateTap,
    this.onExpiryDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.shade300, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'بيانات مقدم الطلب',
            style: TextStyle(
              fontSize: isLargeScreen ? 20 : 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.secondaryColor,
            ),
          ),
          const SizedBox(height: 20),

          // اسم مقدم الطلب
          SharedTextField(
            controller: applicantNameController,
            labelText: 'اسم مقدم الطلب',
            icon: Icons.person_outline,
            validator: (value) => value == null || value.isEmpty
                ? 'يرجى إدخال اسم مقدم الطلب'
                : null,
          ),
          const SizedBox(height: 15),

          // الرقم القومي لمقدم الطلب
          SharedTextField(
            controller: applicantNationalIdController,
            labelText: 'الرقم القومي لمقدم الطلب',
            icon: Icons.credit_card,
            keyboardType: TextInputType.number,
            maxLength: 14,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال الرقم القومي';
              }
              if (value.length != 14) {
                return 'الرقم القومي يجب أن يكون 14 رقم';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),

          // رقم المصنع
          SharedTextField(
            controller: factoryNumberController,
            labelText: 'رقم المصنع',
            icon: Icons.factory,
            keyboardType: TextInputType.number,
            validator: (value) =>
                value == null || value.isEmpty ? 'يرجى إدخال رقم المصنع' : null,
          ),
          const SizedBox(height: 15),

          // تاريخ إصدار البطاقة (شهر/سنة)
          SharedTextField(
            controller: issueDateController,
            labelText: 'تاريخ إصدار البطاقة (شهر/سنة)',
            icon: Icons.calendar_today,
            readOnly: true,
            isDateField: true,
            onTap: onIssueDateTap,
            validator: (value) => value == null || value.isEmpty
                ? 'يرجى اختيار تاريخ الإصدار'
                : null,
          ),
          const SizedBox(height: 15),

          // تاريخ انتهاء البطاقة (يوم/شهر/سنة)
          SharedTextField(
            controller: expiryDateController,
            labelText: 'تاريخ انتهاء البطاقة',
            icon: Icons.event_busy,
            readOnly: true,
            isDateField: true,
            onTap: onExpiryDateTap,
            validator: (value) => value == null || value.isEmpty
                ? 'يرجى اختيار تاريخ الانتهاء'
                : null,
          ),
        ],
      ),
    );
  }
}

// ====== Branch Display Widget ======
class BranchDisplayWidget extends StatelessWidget {
  final String branchName;

  const BranchDisplayWidget({super.key, required this.branchName});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              'الفرع: $branchName',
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
    );
  }
}

// ====== Image Preview Widget ======
class ImagePreviewWidget extends StatelessWidget {
  final List<XFile> selectedImages;
  final Function(int) onRemoveImage;

  const ImagePreviewWidget({
    super.key,
    required this.selectedImages,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedImages.isEmpty) return const SizedBox.shrink();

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
            '📸 الصور المختارة (${selectedImages.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.secondaryColor,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: selectedImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? FutureBuilder<Uint8List>(
                                future: selectedImages[index].readAsBytes(),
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
                                File(selectedImages[index].path),
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: GestureDetector(
                          onTap: () => onRemoveImage(index),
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
}

// ====== Page Title Widget ======
class PageTitleWidget extends StatelessWidget {
  final String title;
  final bool isLargeScreen;

  const PageTitleWidget({
    super.key,
    required this.title,
    required this.isLargeScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: isLargeScreen ? 30 : 24,
        fontWeight: FontWeight.w900,
        color: AppConstants.primaryColor,
      ),
    );
  }
}

// ====== Loading Indicator Widget ======
class LoadingIndicatorWidget extends StatelessWidget {
  final String message;

  const LoadingIndicatorWidget({super.key, this.message = 'جاري الحفظ...'});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        const SizedBox(width: 15),
        Text(
          message,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ====== Save Button Widget ======
class SaveButtonWidget extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final bool isLargeScreen;

  const SaveButtonWidget({
    super.key,
    required this.isLoading,
    required this.onPressed,
    required this.isLargeScreen,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isLargeScreen ? 400 : double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: AppTheme.getElevatedButtonStyle(),
        child: isLoading
            ? const LoadingIndicatorWidget()
            : const Text(
                '💾 حفظ البيانات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

// ====== Power of Attorney Section Widget ======
class PowerOfAttorneySection extends StatelessWidget {
  final TextEditingController numberController;
  final TextEditingController letterController;
  final TextEditingController yearController;
  final bool isLargeScreen;

  const PowerOfAttorneySection({
    super.key,
    required this.numberController,
    required this.letterController,
    required this.yearController,
    required this.isLargeScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppConstants.primaryColor, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'بيانات التوكيل',
            style: TextStyle(
              fontSize: isLargeScreen ? 20 : 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.secondaryColor,
            ),
          ),
          const SizedBox(height: 20),
          SharedTextField(
            controller: numberController,
            labelText: 'رقم التوكيل',
            icon: Icons.numbers,
            keyboardType: TextInputType.number,
            validator: (value) => value == null || value.isEmpty
                ? 'يرجى إدخال رقم التوكيل'
                : null,
          ),
          const SizedBox(height: 20),
          SharedTextField(
            controller: letterController,
            labelText: 'الحرف',
            icon: Icons.text_fields,
            validator: (value) =>
                value == null || value.isEmpty ? 'يرجى إدخال الحرف' : null,
          ),
          const SizedBox(height: 20),
          SharedTextField(
            controller: yearController,
            labelText: 'السنة',
            icon: Icons.calendar_today,
            keyboardType: TextInputType.number,
            maxLength: 4,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال السنة';
              }
              if (value.length != 4) {
                return 'السنة يجب أن تكون 4 أرقام';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

// ====== Upload Progress Widget ======
class UploadProgressWidget extends StatelessWidget {
  const UploadProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: CircularProgressIndicator(strokeWidth: 2),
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
    );
  }
}

// ====== Payment Dialog ======
class PaymentDialog {
  static Future<Map<String, dynamic>?> show(BuildContext context) async {
    final totalController = TextEditingController();
    final paidController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            double total = double.tryParse(totalController.text) ?? 0;
            double paid = double.tryParse(paidController.text) ?? 0;
            double remaining = total - paid;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.payments,
                    color: AppConstants.primaryColor,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'بيانات الدفع',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryColor,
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
                      TextFormField(
                        controller: totalController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          labelText: 'إجمالي الطلب (جنيه) *',
                          prefixIcon: const Icon(
                            Icons.receipt_long,
                            color: AppConstants.secondaryColor,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال إجمالي الطلب';
                          }
                          if (double.tryParse(value) == null) {
                            return 'يرجى إدخال رقم صحيح';
                          }
                          if (double.parse(value) <= 0) {
                            return 'المبلغ يجب أن يكون أكبر من صفر';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: paidController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          labelText: 'المدفوع (جنيه) *',
                          prefixIcon: const Icon(
                            Icons.account_balance_wallet,
                            color: AppConstants.secondaryColor,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال المبلغ المدفوع';
                          }
                          if (double.tryParse(value) == null) {
                            return 'يرجى إدخال رقم صحيح';
                          }
                          double paidAmount = double.parse(value);
                          if (paidAmount < 0) {
                            return 'المبلغ لا يمكن أن يكون سالباً';
                          }
                          double totalAmount =
                              double.tryParse(totalController.text) ?? 0;
                          if (paidAmount > totalAmount) {
                            return 'المدفوع لا يمكن أن يكون أكبر من الإجمالي';
                          }
                          return null;
                        },
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 15),

                      // عرض المبلغ المتبقي
                      Container(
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
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(null),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(dialogContext).pop({
                        'totalAmount': total,
                        'paidAmount': paid,
                        'remainingAmount': remaining,
                        'paymentStatus': remaining <= 0 ? 'مكتمل' : 'غير مكتمل',
                      });
                    }
                  },
                  style: AppTheme.getElevatedButtonStyle().copyWith(
                    padding: WidgetStateProperty.all(
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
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
      },
    );
  }
}

// ====== Shared Page Scaffold ======
class SharedPageScaffold extends StatelessWidget {
  final Widget child;

  const SharedPageScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ====== Utility Functions ======
class SharedUtils {
  // عرض SnackBar
  static void showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // عرض حوار اختيار مصدر الصورة
  static Future<void> showImageSourceDialog(
    BuildContext context,
    Function(ImageSource) onSourceSelected,
  ) async {
    if (kIsWeb) {
      onSourceSelected(ImageSource.gallery);
      return;
    }

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('اختر مصدر الصورة', textAlign: TextAlign.right),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppConstants.primaryColor,
                ),
                title: const Text('المعرض', textAlign: TextAlign.right),
                onTap: () {
                  Navigator.pop(context);
                  onSourceSelected(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: AppConstants.secondaryColor,
                ),
                title: const Text('الكاميرا', textAlign: TextAlign.right),
                onTap: () {
                  Navigator.pop(context);
                  onSourceSelected(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
