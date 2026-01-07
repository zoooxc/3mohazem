// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:abo_fotouh/مكونات/scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReceiveFormsPage extends StatefulWidget {
  final String username;

  const ReceiveFormsPage({super.key, required this.username});

  @override
  State<ReceiveFormsPage> createState() => _ReceiveFormsPageState();
}

class _ReceiveFormsPageState extends State<ReceiveFormsPage> {
  String selectedService = 'جوازات';
  List<Map<String, dynamic>> scannedForms = [];
  final TextEditingController _barcodeController = TextEditingController();

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  // فحص إذا كانت الاستمارة موجودة في Firebase
  Future<bool> _isBarcodeExists(String barcode) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final querySnapshot = await firestore
          .collection('forms')
          .where('barcode', isEqualTo: barcode)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // إضافة استمارة يدوياً
  void _addManualBarcode() async {
    final barcode = _barcodeController.text.trim();

    if (barcode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: _getResponsiveSpacing(8)),
              const Text('من فضلك أدخل رقم الاستمارة'),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    bool exists = await _isBarcodeExists(barcode);
    Navigator.pop(context);

    if (exists) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange.shade700,
                size: _getResponsiveIconSize(28),
              ),
              SizedBox(width: _getResponsiveSpacing(8)),
              Text(
                'تحذير',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(18),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الاستمارة دي مسحوبة من قبل!',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(16),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: _getResponsiveSpacing(8)),
              Text(
                'الباركود: $barcode',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(14),
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'حسناً',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(16),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: _getResponsiveSpacing(8)),
              Expanded(child: Text('الاستمارة $barcode مسحوبة من قبل')),
            ],
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      setState(() {
        scannedForms.add({
          'barcode': barcode,
          'service': selectedService,
          'time': DateTime.now(),
        });
        _barcodeController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: _getResponsiveSpacing(8)),
              const Text('تم إضافة الاستمارة بنجاح'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openScanner() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );

    if (result != null && result.toString().isNotEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      bool exists = await _isBarcodeExists(result.toString());
      Navigator.pop(context);

      if (exists) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange.shade700,
                  size: _getResponsiveIconSize(28),
                ),
                SizedBox(width: _getResponsiveSpacing(8)),
                Text(
                  'تحذير',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الاستمارة دي مسحوبة من قبل!',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: _getResponsiveSpacing(8)),
                Text(
                  'الباركود: ${result.toString()}',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(14),
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'حسناً',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: _getResponsiveSpacing(8)),
                Expanded(
                  child: Text('الاستمارة ${result.toString()} مسحوبة من قبل'),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        setState(() {
          scannedForms.add({
            'barcode': result.toString(),
            'service': selectedService,
            'time': DateTime.now(),
          });
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: _getResponsiveSpacing(8)),
                const Text('تم إضافة الاستمارة بنجاح'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _saveForms() async {
    if (scannedForms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد استمارات لحفظها'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      for (var form in scannedForms) {
        final docRef = firestore.collection('forms').doc();
        batch.set(docRef, {
          'barcode': form['barcode'],
          'service': form['service'],
          'time': form['time'],
          'owner': 'مكتب أبو فتوح',
          'user': widget.username,
          'status': 'جديده',
        });
      }

      await batch.commit();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ ${scannedForms.length} استمارة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        scannedForms.clear();
      });
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _deleteForm(int index) {
    setState(() {
      scannedForms.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = _isLargeScreen();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isLargeScreen ? 900 : double.infinity,
          ),
          child: Padding(
            padding: EdgeInsets.all(_getResponsivePadding(16)),
            child: Column(
              children: [
                // اختيار نوع الخدمة
                Row(
                  children: [
                    Expanded(
                      child: _buildServiceButton(
                        'جوازات',
                        Icons.flight_takeoff,
                        selectedService == 'جوازات',
                      ),
                    ),
                    SizedBox(width: _getResponsiveSpacing(8)),
                    Expanded(
                      child: _buildServiceButton(
                        'أحوال مدنية',
                        Icons.assignment_ind,
                        selectedService == 'أحوال مدنية',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: _getResponsiveSpacing(10)),

                // بطاقة العدد
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: _getResponsivePadding(12),
                    vertical: _getResponsivePadding(8),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal.shade600, Colors.cyan.shade400],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الاستمارات المسجلة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _getResponsiveFontSize(12),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: _getResponsivePadding(12),
                          vertical: _getResponsivePadding(4),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${scannedForms.length}',
                          style: TextStyle(
                            color: Colors.teal.shade700,
                            fontSize: _getResponsiveFontSize(14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: _getResponsiveSpacing(10)),

                // خانة إدخال رقم الاستمارة يدوياً
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // حقل الإدخال
                      Expanded(
                        child: TextField(
                          controller: _barcodeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(13),
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: 'أدخل رقم الاستمارة',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: _getResponsiveFontSize(12),
                            ),
                            prefixIcon: Icon(
                              Icons.edit,
                              color: Colors.grey.shade600,
                              size: _getResponsiveIconSize(18),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: _getResponsivePadding(12),
                              vertical: _getResponsivePadding(12),
                            ),
                          ),
                          onSubmitted: (_) => _addManualBarcode(),
                        ),
                      ),

                      // زر الإضافة (السهم)
                      Container(
                        height: _getResponsiveSize(45),
                        width: _getResponsiveSize(45),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.shade600,
                              Colors.purple.shade400,
                            ],
                          ),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(0),
                            bottomRight: Radius.circular(0),
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _addManualBarcode,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(0),
                              bottomRight: Radius.circular(0),
                            ),
                            child: Icon(
                              Icons.arrow_downward_rounded,
                              color: Colors.white,
                              size: _getResponsiveIconSize(20),
                            ),
                          ),
                        ),
                      ),

                      // زر الكاميرا
                      Container(
                        height: _getResponsiveSize(45),
                        width: _getResponsiveSize(45),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.blue.shade600,
                              Colors.blue.shade400,
                            ],
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _openScanner,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: _getResponsiveIconSize(20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: _getResponsiveSpacing(10)),

                // قائمة الاستمارات
                Expanded(
                  child: scannedForms.isEmpty
                      ? _buildEmptyState()
                      : _buildFormsList(),
                ),

                SizedBox(height: _getResponsiveSpacing(10)),

                // زر الحفظ
                _buildActionButton(
                  onTap: _saveForms,
                  icon: Icons.save,
                  text: 'حفظ الاستمارات',
                  colors: [Colors.green.shade600, Colors.green.shade400],
                  shadowColor: Colors.green,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    required IconData icon,
    required String text,
    required List<Color> colors,
    required Color shadowColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: _getResponsivePadding(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(_getResponsivePadding(4)),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: _getResponsiveIconSize(18),
                  ),
                ),
                SizedBox(width: _getResponsiveSpacing(8)),
                Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _getResponsiveFontSize(13),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(_getResponsivePadding(16)),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.qr_code_scanner,
              size: _getResponsiveIconSize(40),
              color: Colors.grey.shade400,
            ),
          ),
          SizedBox(height: _getResponsiveSpacing(10)),
          Text(
            'لا توجد استمارات',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(12),
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: _getResponsiveSpacing(4)),
          Text(
            'أدخل رقم الاستمارة أو امسحها بالكاميرا',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(11),
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormsList() {
    return ListView.builder(
      itemCount: scannedForms.length,
      itemBuilder: (context, index) {
        final form = scannedForms[index];
        final time = form['time'] as DateTime;
        return Container(
          margin: EdgeInsets.only(bottom: _getResponsiveSpacing(8)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: _getResponsivePadding(10),
              vertical: _getResponsivePadding(4),
            ),
            leading: Container(
              width: _getResponsiveSize(34),
              height: _getResponsiveSize(34),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: form['service'] == 'جوازات'
                      ? [Colors.blue.shade400, Colors.blue.shade600]
                      : [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _getResponsiveFontSize(13),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              form['barcode'],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: _getResponsiveFontSize(12),
              ),
            ),
            subtitle: Row(
              children: [
                Icon(
                  form['service'] == 'جوازات'
                      ? Icons.flight_takeoff
                      : Icons.assignment_ind,
                  size: _getResponsiveIconSize(10),
                  color: form['service'] == 'جوازات'
                      ? Colors.blue
                      : Colors.green,
                ),
                SizedBox(width: _getResponsiveSpacing(3)),
                Text(
                  form['service'],
                  style: TextStyle(
                    color: form['service'] == 'جوازات'
                        ? Colors.blue
                        : Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: _getResponsiveFontSize(10),
                  ),
                ),
                SizedBox(width: _getResponsiveSpacing(6)),
                Text(
                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(9),
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: _getResponsiveIconSize(18),
              ),
              color: Colors.red.shade400,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => _deleteForm(index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceButton(String title, IconData icon, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedService = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(
          vertical: _getResponsivePadding(8),
          horizontal: _getResponsivePadding(8),
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [Colors.teal.shade600, Colors.cyan.shade400],
                )
              : null,
          color: isSelected ? null : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey.shade700,
              size: _getResponsiveIconSize(16),
            ),
            SizedBox(width: _getResponsiveSpacing(6)),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: _getResponsiveFontSize(11),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods for responsive design
  bool _isLargeScreen() {
    return MediaQuery.of(context).size.width >= 1024;
  }

  double _getResponsiveFontSize(double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSize * 0.95;
    } else if (width >= 600) {
      return baseSize;
    } else if (width < 360) {
      return baseSize * 0.9;
    }
    return baseSize;
  }

  double _getResponsiveIconSize(double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSize * 0.95;
    } else if (width >= 600) {
      return baseSize;
    }
    return baseSize;
  }

  double _getResponsivePadding(double basePadding) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return basePadding * 0.9;
    } else if (width >= 600) {
      return basePadding;
    } else if (width < 360) {
      return basePadding * 0.8;
    }
    return basePadding;
  }

  double _getResponsiveSpacing(double baseSpacing) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSpacing * 0.85;
    } else if (width >= 600) {
      return baseSpacing;
    }
    return baseSpacing;
  }

  double _getResponsiveSize(double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSize * 0.95;
    } else if (width >= 600) {
      return baseSize;
    }
    return baseSize;
  }
}
