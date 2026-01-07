// ignore_for_file: library_private_types_in_public_api, file_names, use_build_context_synchronously

import 'package:abo_fotouh/CARDS/pendinigwork/openimage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InProgressOrderDetailsPage extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String documentId;

  const InProgressOrderDetailsPage({
    super.key,
    required this.orderData,
    required this.documentId,
  });

  // ============ Helper Methods ============

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'غير محدد';
    try {
      if (timestamp is Timestamp) {
        final date = timestamp.toDate();
        return '${date.day}/${date.month}/${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      }
      return 'غير محدد';
    } catch (e) {
      return 'غير محدد';
    }
  }

  Future<void> _updateOrderStatus(
    BuildContext context, {
    required String newStatus,
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(icon, color: color, size: 30),
            SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Text(message, style: TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('تأكيد', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final updateData = {
        'passportStatus': newStatus,
        if (newStatus == 'تم') 'completedAt': FieldValue.serverTimestamp(),
        if (newStatus == 'معلق')
          'returnedToPendingAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('customers')
          .doc(documentId)
          .update(updateData);

      if (!context.mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ تم ${title} بنجاح!'),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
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

  // ============ Build Methods ============

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(child: _buildContent(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تفاصيل الطلب - جاري العمل',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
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
    );
  }

  Widget _buildContent(BuildContext context) {
    final String serviceType = orderData['type'] ?? '';

    return Container(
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
          _buildStatusBanner(),
          SizedBox(height: 20),
          _buildDetailSection(
            icon: Icons.category,
            title: 'نوع الخدمة',
            color: Colors.deepPurple,
            items: [_DetailItem('النوع', serviceType)],
          ),
          SizedBox(height: 20),
          _buildDetailSection(
            icon: Icons.person,
            title: 'معلومات العميل',
            color: Colors.blue,
            items: _getCustomerInfo(),
          ),
          SizedBox(height: 20),
          ..._buildServiceSections(serviceType),
          if (orderData['hasPowerOfAttorney'] == 'نعم')
            ..._buildPowerOfAttorneySection(),
          if (orderData['hasInsurance'] != null) ..._buildInsuranceSection(),
          if (orderData['images'] != null &&
              (orderData['images'] as List).isNotEmpty) ...[
            SizedBox(height: 20),
            _buildImagesSection(context),
          ],
          SizedBox(height: 20),
          _buildSystemInfo(),
          SizedBox(height: 30),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF11998e).withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.engineering, color: Colors.white, size: 30),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'جاري العمل على الطلب',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تم التأكيد: ${_formatTimestamp(orderData['confirmedAt'])}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => _updateOrderStatus(
            context,
            newStatus: 'معلق',
            title: 'إرجاع للمعلق',
            message:
                'هل تريد إرجاع طلب ${orderData['customerName']} إلى المعلق؟',
            color: Colors.orange,
            icon: Icons.undo,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: Colors.orange.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            padding: EdgeInsets.symmetric(vertical: 16),
            minimumSize: Size(double.infinity, 50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.undo, size: 24),
              SizedBox(width: 10),
              Text(
                'إرجاع للمعلق',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        SizedBox(height: 15),
        ElevatedButton(
          onPressed: () => _updateOrderStatus(
            context,
            newStatus: 'تم',
            title: ' تم تسليم العميل',
            message: 'هل تريد تحويل طلب ${orderData['customerName']} إلى "تم"؟',
            color: Colors.green,
            icon: Icons.check_circle,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: Colors.green.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            padding: EdgeInsets.symmetric(vertical: 16),
            minimumSize: Size(double.infinity, 50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.done_all, size: 24),
              SizedBox(width: 10),
              Text(
                ' تم تسليم العميل',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============ Data Sections ============

  List<_DetailItem> _getCustomerInfo() {
    return [
      if (orderData['customerName'] != null)
        _DetailItem('الاسم', orderData['customerName']),
      if (orderData['nationalId'] != null)
        _DetailItem('الرقم القومي', orderData['nationalId']),
      if (orderData['birthDate'] != null)
        _DetailItem('تاريخ الميلاد', orderData['birthDate']),
      if (orderData['phone1'] != null)
        _DetailItem('رقم الهاتف 1', orderData['phone1']),
      if (orderData['phone2'] != null &&
          orderData['phone2'].toString().isNotEmpty)
        _DetailItem('رقم الهاتف 2', orderData['phone2']),
      if (orderData['address'] != null)
        _DetailItem('العنوان', orderData['address']),
    ];
  }

  List<Widget> _buildServiceSections(String serviceType) {
    final sections = <Widget>[];

    final serviceConfig = {
      'جوازات': (Icons.description, 'تفاصيل الجواز', Colors.orange),
      'تصاريح عمل': (Icons.work, 'تفاصيل تصريح العمل', Colors.brown),
    };

    if (serviceConfig.containsKey(serviceType)) {
      final config = serviceConfig[serviceType]!;
      sections.add(
        _buildDetailSection(
          icon: config.$1,
          title: config.$2,
          color: config.$3,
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
    } else if (serviceType == 'تغيير المهنة') {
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
    } else if (serviceType == 'السجل المدني') {
      sections.addAll(_buildCivilRegistrySections());
    } else if (serviceType == 'شهادة الجيش') {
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

  List<Widget> _buildCivilRegistrySections() {
    final sections = <Widget>[];

    sections.add(
      _buildDetailSection(
        icon: Icons.badge,
        title: 'تفاصيل السجل المدني',
        color: Colors.cyan,
        items: [
          if (orderData['serviceType'] != null)
            _DetailItem('نوع الخدمة', orderData['serviceType']),
          if (orderData['serviceLevel'] != null)
            _DetailItem('مستوى الخدمة', orderData['serviceLevel']),
          if (orderData['formNumber'] != null)
            _DetailItem('رقم الاستمارة', orderData['formNumber']),
          if (orderData['idCardType'] != null)
            _DetailItem('نوع البطاقة', orderData['idCardType']),
          if (orderData['factoryNumber'] != null)
            _DetailItem('رقم المصنع', orderData['factoryNumber']),
          if (orderData['factoryLetters'] != null)
            _DetailItem('حروف المصنع', orderData['factoryLetters']),
        ],
      ),
    );

    if (orderData['applicantName'] != null) {
      sections.add(SizedBox(height: 20));
      sections.add(
        _buildDetailSection(
          icon: Icons.person_outline,
          title: 'بيانات شهادة الوفاة',
          color: Colors.blueGrey,
          items: [
            _DetailItem('اسم مقدم الطلب', orderData['applicantName']),
            if (orderData['applicantNationalId'] != null)
              _DetailItem('الرقم القومي', orderData['applicantNationalId']),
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
              _DetailItem('اسم مقدم الطلب', orderData['marriageApplicantName']),
            if (orderData['marriageApplicantNationalId'] != null)
              _DetailItem(
                'الرقم القومي',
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

    return sections;
  }

  List<Widget> _buildPowerOfAttorneySection() {
    return [
      SizedBox(height: 20),
      _buildDetailSection(
        icon: Icons.gavel,
        title: 'بيانات التوكيل',
        color: Colors.indigo,
        items: [
          if (orderData['powerOfAttorneyNumber'] != null)
            _DetailItem('رقم التوكيل', orderData['powerOfAttorneyNumber']),
          if (orderData['powerOfAttorneyLetter'] != null)
            _DetailItem('الحرف', orderData['powerOfAttorneyLetter']),
          if (orderData['powerOfAttorneyYear'] != null)
            _DetailItem('السنة', orderData['powerOfAttorneyYear']),
        ],
      ),
    ];
  }

  List<Widget> _buildInsuranceSection() {
    return [
      SizedBox(height: 20),
      _buildDetailSection(
        icon: Icons.security,
        title: 'التأمين',
        color: Colors.teal,
        items: [
          _DetailItem('هل يوجد تأمين', orderData['hasInsurance'] ?? 'غير محدد'),
        ],
      ),
    ];
  }

  Widget _buildSystemInfo() {
    return _buildDetailSection(
      icon: Icons.info_outline,
      title: 'معلومات النظام',
      color: Colors.grey,
      items: [
        _DetailItem('الفرع', orderData['branch'] ?? 'غير محدد'),
        _DetailItem('الحالة', orderData['passportStatus'] ?? 'جاري العمل'),
        _DetailItem('تاريخ الإضافة', _formatTimestamp(orderData['timestamp'])),
        _DetailItem(
          'تاريخ التأكيد',
          _formatTimestamp(orderData['confirmedAt']),
        ),
        if (orderData['date'] != null)
          _DetailItem('التاريخ', orderData['date']),
      ],
    );
  }

  // ============ UI Components ============

  Widget _buildImagesSection(BuildContext context) {
    final List? images = orderData['images'] as List?;
    if (images == null || images.isEmpty) return SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.green.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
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
                    color: Colors.green,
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
                    color: Colors.green,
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
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[300],
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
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
