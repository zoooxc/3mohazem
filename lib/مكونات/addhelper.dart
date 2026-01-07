// ignore_for_file: constant_identifier_names

// ====== الثوابت ======
const List<String> kBranches = ['شالي', 'ابوالفتوح'];

// ====== فئة مساعدة للفروع ======
class BranchHelper {
  /// بيانات الفرع
  final List<String> availableBranches;
  final String? selectedBranch;
  final bool shouldShowDropdown;

  BranchHelper({
    required this.availableBranches,
    required this.selectedBranch,
    required this.shouldShowDropdown,
  });

  /// تحديد الفروع المتاحة بناءً على اسم المكتب
  static BranchHelper initializeBranches(String officeName) {
    String office = officeName.toLowerCase().trim();

    // حالة مكتب شالي فقط
    if (office == 'شالي') {
      return BranchHelper(
        availableBranches: ['شالي'],
        selectedBranch: 'شالي',
        shouldShowDropdown: false,
      );
    }

    // حالة مكتب ابو الفتوح فقط
    if (office == 'ابو الفتوح' || office == 'ابوالفتوح') {
      return BranchHelper(
        availableBranches: ['ابوالفتوح'],
        selectedBranch: 'ابوالفتوح',
        shouldShowDropdown: false,
      );
    }

    // حالة المكتبين معاً أو الكل
    if (office == 'شالي - ابو الفتوح' ||
        office == 'شالي- ابو الفتوح' ||
        office == 'الكل') {
      return BranchHelper(
        availableBranches: ['شالي', 'ابوالفتوح'],
        selectedBranch: null,
        shouldShowDropdown: true,
      );
    }

    // حالة افتراضية
    return BranchHelper(
      availableBranches: ['شالي', 'ابوالفتوح'],
      selectedBranch: null,
      shouldShowDropdown: true,
    );
  }
}

// ====== فئة مساعدة للرقم القومي ======
class NationalIdHelper {
  /// استخراج تاريخ الميلاد من الرقم القومي
  /// يرجع التاريخ بصيغة dd/MM/yyyy أو null في حالة الفشل
  static String? extractBirthDate(String nationalId) {
    if (nationalId.length < 7) return null;

    try {
      // أول رقم يحدد القرن (1 = 1800s, 2 = 1900s, 3 = 2000s)
      String centuryDigit = nationalId[0];
      String century;

      if (centuryDigit == '2') {
        century = '19';
      } else if (centuryDigit == '3') {
        century = '20';
      } else {
        return null; // رقم قومي غير صحيح
      }

      // استخراج السنة (رقمين بعد رقم القرن)
      String year = nationalId.substring(1, 3);

      // استخراج الشهر (رقمين)
      String month = nationalId.substring(3, 5);

      // استخراج اليوم (رقمين)
      String day = nationalId.substring(5, 7);

      // التحقق من صحة التاريخ
      int monthInt = int.parse(month);
      int dayInt = int.parse(day);

      if (monthInt < 1 || monthInt > 12) return null;
      if (dayInt < 1 || dayInt > 31) return null;

      // تكوين التاريخ بصيغة dd/MM/yyyy
      return '$day/$month/$century$year';
    } catch (e) {
      return null;
    }
  }

  /// استخراج محافظة الميلاد من الرقم القومي
  /// يرجع اسم المحافظة أو null في حالة الفشل
  static String? extractBirthProvince(String nationalId) {
    if (nationalId.length < 9) return null;

    try {
      // استخراج كود المحافظة (الرقمين 7 و 8)
      String provinceCode = nationalId.substring(7, 9);

      return _provinceCodes[provinceCode];
    } catch (e) {
      return null;
    }
  }

  /// خريطة أكواد المحافظات المصرية
  static const Map<String, String> _provinceCodes = {
    '01': 'القاهرة',
    '02': 'الإسكندرية',
    '03': 'بورسعيد',
    '04': 'السويس',
    '11': 'دمياط',
    '12': 'الدقهلية',
    '13': 'الشرقية',
    '14': 'القليوبية',
    '15': 'كفر الشيخ',
    '16': 'الغربية',
    '17': 'المنوفية',
    '18': 'البحيرة',
    '19': 'الإسماعيلية',
    '21': 'الجيزة',
    '22': 'بني سويف',
    '23': 'الفيوم',
    '24': 'المنيا',
    '25': 'أسيوط',
    '26': 'سوهاج',
    '27': 'قنا',
    '28': 'أسوان',
    '29': 'الأقصر',
    '31': 'البحر الأحمر',
    '32': 'الوادي الجديد',
    '33': 'مطروح',
    '34': 'شمال سيناء',
    '35': 'جنوب سيناء',
    '88': 'خارج الجمهورية',
  };

  /// استخراج الجنس من الرقم القومي
  /// يرجع 'ذكر' أو 'أنثى' أو null في حالة الفشل
  static String? extractGender(String nationalId) {
    if (nationalId.length < 13) return null;

    try {
      // الرقم قبل الأخير يحدد الجنس (فردي = ذكر، زوجي = أنثى)
      int genderDigit = int.parse(nationalId[12]);
      return genderDigit % 2 == 0 ? 'أنثى' : 'ذكر';
    } catch (e) {
      return null;
    }
  }

  /// التحقق من صحة الرقم القومي
  static bool isValidNationalId(String nationalId) {
    if (nationalId.length != 14) return false;
    if (int.tryParse(nationalId) == null) return false;

    // التحقق من رقم القرن
    String centuryDigit = nationalId[0];
    if (centuryDigit != '2' && centuryDigit != '3') return false;

    // التحقق من صحة التاريخ
    String? birthDate = extractBirthDate(nationalId);
    if (birthDate == null) return false;

    // التحقق من صحة كود المحافظة
    String? province = extractBirthProvince(nationalId);
    if (province == null) return false;

    return true;
  }

  /// استخراج كل البيانات من الرقم القومي دفعة واحدة
  static NationalIdData? extractAllData(String nationalId) {
    if (!isValidNationalId(nationalId)) return null;

    return NationalIdData(
      birthDate: extractBirthDate(nationalId)!,
      birthProvince: extractBirthProvince(nationalId)!,
      gender: extractGender(nationalId),
    );
  }
}

/// فئة لتخزين البيانات المستخرجة من الرقم القومي
class NationalIdData {
  final String birthDate;
  final String birthProvince;
  final String? gender;

  NationalIdData({
    required this.birthDate,
    required this.birthProvince,
    this.gender,
  });
}

// ====== فئة مساعدة للحسابات المالية ======
class PaymentCalculator {
  final double totalAmount;
  final double paidAmount;

  PaymentCalculator({required this.totalAmount, required this.paidAmount});

  /// حساب المبلغ المتبقي
  double get remainingAmount {
    double remaining = totalAmount - paidAmount;
    return remaining < 0 ? 0 : remaining; // لا يمكن أن يكون الباقي سالب
  }

  /// التحقق من اكتمال الدفع
  bool get isFullyPaid => remainingAmount == 0;

  /// نسبة المدفوع من الإجمالي (من 0 إلى 1)
  double get paymentPercentage {
    if (totalAmount == 0) return 0;
    double percentage = paidAmount / totalAmount;
    return percentage > 1 ? 1 : percentage;
  }

  /// تحويل البيانات إلى Map للتخزين
  Map<String, dynamic> toMap() {
    return {
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'remainingAmount': remainingAmount,
    };
  }

  /// إنشاء من Map
  factory PaymentCalculator.fromMap(Map<String, dynamic> map) {
    return PaymentCalculator(
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      paidAmount: (map['paidAmount'] ?? 0).toDouble(),
    );
  }

  /// نسخة جديدة مع تحديث المدفوع
  PaymentCalculator copyWithPaid(double newPaidAmount) {
    return PaymentCalculator(
      totalAmount: totalAmount,
      paidAmount: newPaidAmount,
    );
  }

  /// نسخة جديدة مع تحديث الإجمالي
  PaymentCalculator copyWithTotal(double newTotalAmount) {
    return PaymentCalculator(
      totalAmount: newTotalAmount,
      paidAmount: paidAmount,
    );
  }
}

// ====== دوال مساعدة للتحقق من المدخلات ======
class ValidationHelpers {
  /// التحقق من صحة رقم الهاتف المصري
  static String? validatePhone(String? value, {required bool isRequired}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'يرجى إدخال رقم الهاتف';
    }

    if (value != null && value.isNotEmpty) {
      if (value.length != 11) {
        return 'رقم الهاتف يجب أن يكون 11 رقماً';
      }
      if (!value.startsWith('01')) {
        return 'رقم الهاتف يجب أن يبدأ بـ 01';
      }
      if (int.tryParse(value) == null) {
        return 'يرجى إدخال أرقام فقط';
      }
    }
    return null;
  }

  /// التحقق من صحة الرقم القومي
  static String? validateNationalId(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال الرقم القومي';
    }
    if (value.length != 14) {
      return 'الرقم القومي يجب أن يكون 14 رقماً';
    }
    if (!NationalIdHelper.isValidNationalId(value)) {
      return 'الرقم القومي غير صحيح';
    }
    return null;
  }

  /// التحقق من صحة السنة (4 أرقام)
  static String? validateYear(String? value, {required bool isRequired}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'يرجى إدخال السنة';
    }

    if (value != null && value.isNotEmpty) {
      if (value.length != 4) {
        return 'السنة يجب أن تكون 4 أرقام';
      }
      if (int.tryParse(value) == null) {
        return 'يرجى إدخال أرقام فقط';
      }
    }
    return null;
  }

  /// التحقق من حقل مطلوب عام
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }

  /// التحقق من صحة المبلغ المالي
  static String? validateAmount(String? value, {required bool isRequired}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return 'يرجى إدخال المبلغ';
    }

    if (value != null && value.isNotEmpty) {
      final double? amount = double.tryParse(value);
      if (amount == null) {
        return 'يرجى إدخال رقم صحيح';
      }
      if (amount < 0) {
        return 'المبلغ لا يمكن أن يكون سالباً';
      }
    }
    return null;
  }

  /// التحقق من أن المدفوع لا يتجاوز الإجمالي
  static String? validatePaidAmount(String? paidValue, String? totalValue) {
    if (paidValue == null || paidValue.isEmpty) {
      return 'يرجى إدخال المبلغ المدفوع';
    }
    if (totalValue == null || totalValue.isEmpty) {
      return 'يرجى إدخال إجمالي الطلب أولاً';
    }

    final double? paid = double.tryParse(paidValue);
    final double? total = double.tryParse(totalValue);

    if (paid == null || total == null) {
      return 'يرجى إدخال أرقام صحيحة';
    }

    if (paid > total) {
      return 'المدفوع لا يمكن أن يتجاوز الإجمالي';
    }

    if (paid < 0) {
      return 'المبلغ لا يمكن أن يكون سالباً';
    }

    return null;
  }
}
