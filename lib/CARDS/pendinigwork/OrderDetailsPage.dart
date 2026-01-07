// ignore_for_file: library_private_types_in_public_api, file_names, use_build_context_synchronously

import 'package:abo_fotouh/CARDS/pendinigwork/openimage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailsPage extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String documentId;

  const OrderDetailsPage({
    super.key,
    required this.orderData,
    required this.documentId,
  });

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'غير محدد';
    try {
      if (timestamp is Timestamp) {
        final date = timestamp.toDate();
        return '${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
      return 'غير محدد';
    } catch (e) {
      return 'غير محدد';
    }
  }

  Future<void> _confirmOrder(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green, size: 30),
            SizedBox(width: 10),
            Text('تأكيد الطلب'),
          ],
        ),
        content: Text(
          'هل تريد تأكيد طلب ${orderData['customerName']}؟',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await FirebaseFirestore.instance
                    .collection('customers')
                    .doc(documentId)
                    .update({
                      'passportStatus': 'جاري العمل',
                      'confirmedAt': FieldValue.serverTimestamp(),
                    });
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✅ تم تأكيد الطلب وتحويله إلى جاري العمل!'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ حدث خطأ: ${e.toString()}'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('تأكيد', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openImageGallery(BuildContext context, List images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ImageGalleryViewer(images: images, initialIndex: initialIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String serviceType = orderData['type'] ?? '';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تفاصيل الطلب',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            orderData['customerName'] ?? 'غير محدد',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ListView(
                    padding: EdgeInsets.all(20),
                    children: [
                      // نوع الخدمة
                      _buildDetailSection(
                        icon: Icons.category,
                        title: 'نوع الخدمة',
                        color: Colors.deepPurple,
                        items: [_DetailItem('النوع', serviceType)],
                      ),

                      SizedBox(height: 20),

                      // معلومات العميل
                      _buildDetailSection(
                        icon: Icons.person,
                        title: 'معلومات العميل',
                        color: Colors.blue,
                        items: _getCustomerInfo(),
                      ),

                      SizedBox(height: 20),

                      // تفاصيل الخدمة حسب النوع
                      ..._getServiceSpecificSections(serviceType),

                      // معلومات التوكيل (إن وجد)
                      if (orderData['hasPowerOfAttorney'] == 'نعم') ...[
                        SizedBox(height: 20),
                        _buildDetailSection(
                          icon: Icons.gavel,
                          title: 'بيانات التوكيل',
                          color: Colors.indigo,
                          items: [
                            if (orderData['powerOfAttorneyNumber'] != null)
                              _DetailItem(
                                'رقم التوكيل',
                                orderData['powerOfAttorneyNumber'],
                              ),
                            if (orderData['powerOfAttorneyLetter'] != null)
                              _DetailItem(
                                'الحرف',
                                orderData['powerOfAttorneyLetter'],
                              ),
                            if (orderData['powerOfAttorneyYear'] != null)
                              _DetailItem(
                                'السنة',
                                orderData['powerOfAttorneyYear'],
                              ),
                          ],
                        ),
                      ],

                      // التأمين (إن وجد)
                      if (orderData['hasInsurance'] != null) ...[
                        SizedBox(height: 20),
                        _buildDetailSection(
                          icon: Icons.security,
                          title: 'التأمين',
                          color: Colors.teal,
                          items: [
                            _DetailItem(
                              'هل يوجد تأمين',
                              orderData['hasInsurance'] ?? 'غير محدد',
                            ),
                          ],
                        ),
                      ],

                      // الصور (إن وجدت)
                      if (orderData['images'] != null &&
                          (orderData['images'] as List).isNotEmpty) ...[
                        SizedBox(height: 20),
                        _buildImagesSection(context),
                      ],

                      SizedBox(height: 20),

                      // معلومات النظام
                      _buildDetailSection(
                        icon: Icons.info_outline,
                        title: 'معلومات النظام',
                        color: Colors.grey,
                        items: [
                          _DetailItem(
                            'الفرع',
                            orderData['branch'] ?? 'غير محدد',
                          ),
                          _DetailItem(
                            'الحالة',
                            orderData['passportStatus'] ?? 'معلق',
                          ),
                          _DetailItem(
                            'تاريخ الإضافة',
                            _formatTimestamp(orderData['timestamp']),
                          ),
                          if (orderData['date'] != null)
                            _DetailItem('التاريخ', orderData['date']),
                        ],
                      ),

                      SizedBox(height: 30),

                      // زر التأكيد
                      if (orderData['passportStatus'] == 'معلق')
                        ElevatedButton(
                          onPressed: () => _confirmOrder(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: Colors.green.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline, size: 24),
                              SizedBox(width: 10),
                              Text(
                                'تأكيد الطلب',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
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

  List<_DetailItem> _getCustomerInfo() {
    List<_DetailItem> items = [];

    if (orderData['customerName'] != null)
      items.add(_DetailItem('الاسم', orderData['customerName']));
    if (orderData['nationalId'] != null)
      items.add(_DetailItem('الرقم القومي', orderData['nationalId']));
    if (orderData['birthDate'] != null)
      items.add(_DetailItem('تاريخ الميلاد', orderData['birthDate']));
    if (orderData['phone1'] != null)
      items.add(_DetailItem('رقم الهاتف 1', orderData['phone1']));
    if (orderData['phone2'] != null &&
        orderData['phone2'].toString().isNotEmpty)
      items.add(_DetailItem('رقم الهاتف 2', orderData['phone2']));
    if (orderData['address'] != null)
      items.add(_DetailItem('العنوان', orderData['address']));

    return items;
  }

  List<Widget> _getServiceSpecificSections(String serviceType) {
    List<Widget> sections = [];

    // جوازات
    if (serviceType == 'جوازات') {
      sections.add(
        _buildDetailSection(
          icon: Icons.description,
          title: 'تفاصيل الجواز',
          color: Colors.orange,
          items: [
            if (orderData['serviceType'] != null)
              _DetailItem('نوع الخدمة', orderData['serviceType']),
            if (orderData['serviceLevel'] != null)
              _DetailItem('مستوى الخدمة', orderData['serviceLevel']),
            if (orderData['formNumber'] != null)
              _DetailItem('رقم الاستمارة', orderData['formNumber']),
          ],
        ),
      );
    }
    // تصاريح عمل
    else if (serviceType == 'تصاريح عمل') {
      sections.add(
        _buildDetailSection(
          icon: Icons.work,
          title: 'تفاصيل تصريح العمل',
          color: Colors.brown,
          items: [
            if (orderData['serviceType'] != null)
              _DetailItem('نوع الخدمة', orderData['serviceType']),
            if (orderData['serviceLevel'] != null)
              _DetailItem('مستوى الخدمة', orderData['serviceLevel']),
            if (orderData['formNumber'] != null)
              _DetailItem('رقم الاستمارة', orderData['formNumber']),
          ],
        ),
      );
    }
    // تغيير المهنة
    else if (serviceType == 'تغيير المهنة') {
      sections.add(
        _buildDetailSection(
          icon: Icons.change_circle,
          title: 'تفاصيل تغيير المهنة',
          color: Colors.deepOrange,
          items: [
            if (orderData['hasQualification'] != null)
              _DetailItem('هل يوجد مؤهل', orderData['hasQualification']),
            if (orderData['qualificationType'] != null)
              _DetailItem('نوع المؤهل', orderData['qualificationType']),
            if (orderData['graduationYear'] != null)
              _DetailItem('سنة التخرج', orderData['graduationYear']),
            if (orderData['hasMilitaryCertificate'] != null)
              _DetailItem('شهادة الجيش', orderData['hasMilitaryCertificate']),
          ],
        ),
      );
    }
    // السجل المدني
    else if (serviceType == 'السجل المدني') {
      List<_DetailItem> items = [
        if (orderData['serviceType'] != null)
          _DetailItem('نوع الخدمة', orderData['serviceType']),
        if (orderData['serviceLevel'] != null)
          _DetailItem('مستوى الخدمة', orderData['serviceLevel']),
        if (orderData['formNumber'] != null)
          _DetailItem('رقم الاستمارة', orderData['formNumber']),
      ];

      // بطاقات الرقم القومي
      if (orderData['idCardType'] != null) {
        items.add(_DetailItem('نوع البطاقة', orderData['idCardType']));
        if (orderData['factoryNumber'] != null)
          items.add(_DetailItem('رقم المصنع', orderData['factoryNumber']));
        if (orderData['factoryLetters'] != null)
          items.add(_DetailItem('حروف المصنع', orderData['factoryLetters']));
      }

      sections.add(
        _buildDetailSection(
          icon: Icons.badge,
          title: 'تفاصيل السجل المدني',
          color: Colors.cyan,
          items: items,
        ),
      );

      // شهادة الوفاة
      if (orderData['applicantName'] != null) {
        sections.add(SizedBox(height: 20));
        sections.add(
          _buildDetailSection(
            icon: Icons.person_outline,
            title: 'بيانات شهادة الوفاة',
            color: Colors.blueGrey,
            items: [
              _DetailItem('اسم مقدم الطلب', orderData['applicantName'] ?? ''),
              if (orderData['applicantNationalId'] != null)
                _DetailItem(
                  'الرقم القومي لمقدم الطلب',
                  orderData['applicantNationalId'],
                ),
              if (orderData['deceasedMotherName'] != null)
                _DetailItem('اسم أم المتوفى', orderData['deceasedMotherName']),
              if (orderData['deathFactoryNumber'] != null)
                _DetailItem('رقم المصنع', orderData['deathFactoryNumber']),
              if (orderData['deathFactoryLetters'] != null)
                _DetailItem('حروف المصنع', orderData['deathFactoryLetters']),
            ],
          ),
        );
      }

      // شهادات الزواج/الطلاق
      if (orderData['husbandName'] != null || orderData['wifeName'] != null) {
        sections.add(SizedBox(height: 20));
        sections.add(
          _buildDetailSection(
            icon: Icons.favorite,
            title: orderData['serviceType'] == 'شهادات الزواج'
                ? 'بيانات شهادة الزواج'
                : 'بيانات شهادة الطلاق',
            color: Colors.pink,
            items: [
              if (orderData['husbandName'] != null)
                _DetailItem('اسم الزوج', orderData['husbandName']),
              if (orderData['husbandNationalId'] != null)
                _DetailItem('رقم قومي الزوج', orderData['husbandNationalId']),
              if (orderData['husbandMotherName'] != null)
                _DetailItem('اسم أم الزوج', orderData['husbandMotherName']),
              if (orderData['wifeName'] != null)
                _DetailItem('اسم الزوجة', orderData['wifeName']),
              if (orderData['wifeNationalId'] != null)
                _DetailItem('رقم قومي الزوجة', orderData['wifeNationalId']),
              if (orderData['wifeMotherName'] != null)
                _DetailItem('اسم أم الزوجة', orderData['wifeMotherName']),
              if (orderData['marriageApplicantName'] != null)
                _DetailItem(
                  'اسم مقدم الطلب',
                  orderData['marriageApplicantName'],
                ),
              if (orderData['marriageApplicantNationalId'] != null)
                _DetailItem(
                  'رقم قومي مقدم الطلب',
                  orderData['marriageApplicantNationalId'],
                ),
              if (orderData['marriageFactoryNumber'] != null)
                _DetailItem('رقم المصنع', orderData['marriageFactoryNumber']),
              if (orderData['marriageFactoryLetters'] != null)
                _DetailItem('حروف المصنع', orderData['marriageFactoryLetters']),
            ],
          ),
        );
      }
    }
    // شهادة الجيش
    else if (serviceType == 'شهادة الجيش') {
      sections.add(
        _buildDetailSection(
          icon: Icons.military_tech,
          title: 'تفاصيل شهادة الجيش',
          color: Colors.green[700]!,
          items: [
            if (orderData['policeNumber'] != null)
              _DetailItem('رقم الشرطة', orderData['policeNumber']),
            if (orderData['serviceStartDate'] != null)
              _DetailItem('تاريخ دخول الخدمة', orderData['serviceStartDate']),
            if (orderData['serviceEndDate'] != null)
              _DetailItem('تاريخ نهاية الخدمة', orderData['serviceEndDate']),
            if (orderData['servicePlace'] != null)
              _DetailItem('مكان الخدمة', orderData['servicePlace']),
          ],
        ),
      );
    }

    return sections;
  }

  Widget _buildImagesSection(BuildContext context) {
    final List images = orderData['images'] as List;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.purple.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.image, color: Colors.white, size: 20),
                ),
                SizedBox(width: 12),
                Text(
                  'الصور المرفقة (${images.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(15),
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _openImageGallery(context, images, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      images[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection({
    required IconData icon,
    required String title,
    required Color color,
    required List<_DetailItem> items,
  }) {
    if (items.isEmpty) return SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              children: items.map((item) {
                if (item.label.isEmpty) {
                  return Text(
                    item.value,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  );
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: EdgeInsets.only(top: 7, left: 10),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              item.value,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem {
  final String label;
  final String value;

  _DetailItem(this.label, this.value);
}
