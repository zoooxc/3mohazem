// ignore_for_file: use_build_context_synchronously, file_names, deprecated_member_use

import 'package:abo_fotouh/dashbord.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:abo_fotouh/auth/getdeviceid.dart'; // تأكد من المسار صحيح

class PassportLoginPage extends StatefulWidget {
  const PassportLoginPage({super.key});

  @override
  State<PassportLoginPage> createState() => _PassportLoginPageState();
}

class _PassportLoginPageState extends State<PassportLoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DeviceIdManager _deviceIdManager = DeviceIdManager();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const String currentVersion = "1.0.0"; // نسخة تطبيق المكتب الحكومي

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _checkAppVersion();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // ✅ فحص إصدار التطبيق
  Future<void> _checkAppVersion() async {
    try {
      DocumentSnapshot versionDoc = await _firestore
          .collection('passport_config')
          .doc('app_ver')
          .get();

      if (versionDoc.exists) {
        String requiredVersion = versionDoc.get('app_version') ?? '1.0.0';

        if (_isVersionOutdated(currentVersion, requiredVersion)) {
          _showUpdateDialog(requiredVersion);
          return;
        }
      }

      await _loadUserCredentials();
      await _checkLoginStatus();
    } catch (e) {
      await _loadUserCredentials();
      await _checkLoginStatus();
    }
  }

  bool _isVersionOutdated(String currentVersion, String requiredVersion) {
    List<int> current = currentVersion.split('.').map(int.parse).toList();
    List<int> required = requiredVersion.split('.').map(int.parse).toList();

    for (int i = 0; i < 3; i++) {
      int currentPart = i < current.length ? current[i] : 0;
      int requiredPart = i < required.length ? required[i] : 0;

      if (currentPart < requiredPart) return true;
      if (currentPart > requiredPart) return false;
    }
    return false;
  }

  void _showUpdateDialog(String newVersion) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.system_update_alt,
                    color: Colors.orange,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '🔄 تحديث مطلوب',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'يتوفر إصدار جديد من تطبيق المكتب',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'الإصدار الحالي: $currentVersion',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Icon(Icons.arrow_downward, color: Colors.purple),
                      const SizedBox(height: 8),
                      Text(
                        'الإصدار الجديد: $newVersion',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showSnackBar(
                      'يرجى التواصل مع الإدارة للحصول على النسخة الجديدة',
                      Colors.blue,
                    );
                  },
                  icon: const Icon(Icons.download, color: Colors.white),
                  label: const Text(
                    'تحديث الآن',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667eea),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ✅ فحص حالة تسجيل الدخول السابق
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('passport_isLoggedIn') ?? false;
    final savedUserId = prefs.getString('passport_userId');

    if (isLoggedIn && savedUserId != null) {
      String? currentDeviceId = await _deviceIdManager.getDeviceId();

      if (currentDeviceId != null) {
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(savedUserId)
            .get();

        if (userDoc.exists) {
          String? savedDeviceId = userDoc.get('deviceId');
          var userData = userDoc.data() as Map<String, dynamic>;

          if (savedDeviceId == currentDeviceId) {
            // الانتقال للصفحة الرئيسية مباشرة
            String userName = userData['name'] ?? 'المستخدم';
            String userOffice = userData['office'] ?? 'غير محدد';
            List<String> userServices = List<String>.from(
              userData['services'] ?? [],
            );

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DashboardPage(
                  userName: userName,
                  officeName: userOffice,
                  userServices: userServices,
                ),
              ),
            );
          } else {
            await _logout();
            _showDeviceMismatchDialog();
          }
        }
      }
    }
  }

  // ✅ تحميل بيانات "تذكرني"
  Future<void> _loadUserCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('passport_rememberName');
    final savedPassword = prefs.getString('passport_rememberPassword');
    final savedRememberMe = prefs.getBool('passport_rememberMe') ?? false;

    if (savedRememberMe && savedName != null && savedPassword != null) {
      setState(() {
        _nameController.text = savedName;
        _passwordController.text = savedPassword;
        _rememberMe = true;
      });
    }
  }

  // ✅ حفظ بيانات "تذكرني"
  Future<void> _saveRememberMe(
    String userId,
    String userName,
    String userOffice,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('passport_isLoggedIn', true);

    if (_rememberMe) {
      await prefs.setString(
        'passport_rememberName',
        _nameController.text.trim(),
      );
      await prefs.setString(
        'passport_rememberPassword',
        _passwordController.text.trim(),
      );
      await prefs.setBool('passport_rememberMe', true);
    } else {
      await prefs.remove('passport_rememberName');
      await prefs.remove('passport_rememberPassword');
      await prefs.setBool('passport_rememberMe', false);
    }

    await prefs.setString('passport_userId', userId);
    await prefs.setString('passport_userName', userName);
    await prefs.setString('passport_userOffice', userOffice);
  }

  // ✅ تسجيل الدخول
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? currentDeviceId = await _deviceIdManager.getDeviceId();

      if (currentDeviceId == null) {
        throw Exception('فشل في تحديد معرف الجهاز');
      }

      QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .where('name', isEqualTo: _nameController.text.trim())
          .where('password', isEqualTo: _passwordController.text.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        _showSnackBar('❌ اسم المستخدم أو كلمة المرور غير صحيحة', Colors.red);
        setState(() => _isLoading = false);
        return;
      }

      final userData = querySnapshot.docs.first.data() as Map<String, dynamic>;
      final userId = querySnapshot.docs.first.id;
      final userName = userData['name'] ?? 'المستخدم';
      final userOffice = userData['office'] ?? 'غير محدد';
      final savedDeviceId = userData['deviceId'] as String?;
      List<String> userServices = List<String>.from(userData['services'] ?? []);

      // ✅ فحص Device ID
      if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
        if (savedDeviceId != currentDeviceId) {
          bool shouldForceLogin = await _showForceLoginDialog();
          if (!shouldForceLogin) {
            setState(() => _isLoading = false);
            return;
          }
        }
      }

      // ✅ تحديث Device ID وتاريخ آخر دخول
      await _firestore.collection('users').doc(userId).update({
        'deviceId': currentDeviceId,
        'lastLoginDate': FieldValue.serverTimestamp(),
      });

      await _saveRememberMe(userId, userName, userOffice);

      _showSnackBar('✅ مرحباً بك $userName', Colors.green);

      await Future.delayed(const Duration(milliseconds: 500));
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              DashboardPage(
                userName: userName,
                officeName: userOffice,
                userServices: userServices,
              ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } catch (e) {
      _showSnackBar('❌ حدث خطأ: ${e.toString()}', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _showForceLoginDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '⚠️ تنبيه أمني',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              content: const Text(
                'هذا الحساب مربوط بجهاز آخر.\nهل تريد تسجيل الدخول من هذا الجهاز؟',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text(
                          'تسجيل الدخول',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _showDeviceMismatchDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: Colors.red,
                  size: 64,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '🔒 جهاز غير مصرح',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: const Text(
            'تم تسجيل خروجك لأن حسابك مفتوح على جهاز آخر.\nيرجى تسجيل الدخول مرة أخرى.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667eea),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'حسناً',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('passport_isLoggedIn', false);
    await prefs.remove('passport_userId');
    await prefs.remove('passport_userName');
    await prefs.remove('passport_userOffice');
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLargeScreen = size.width > 900;
    final isMediumScreen = size.width > 600 && size.width <= 900;
    final isSmallScreen = size.width <= 600;

    double cardWidth;
    if (isLargeScreen) {
      cardWidth = 500;
    } else if (isMediumScreen) {
      cardWidth = size.width * 0.7;
    } else {
      cardWidth = size.width * 0.9;
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                const Color(0xFF667eea),
                const Color(0xFF764ba2),
                Colors.purple.shade800,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 16 : 24,
                  vertical: 20,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Card(
                      elevation: 20,
                      shadowColor: Colors.black.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Container(
                        width: cardWidth,
                        padding: EdgeInsets.all(
                          isSmallScreen ? 24 : (isMediumScreen ? 40 : 50),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildLogo(isSmallScreen),
                              SizedBox(height: isSmallScreen ? 24 : 30),
                              _buildTitle(isSmallScreen, isLargeScreen),
                              SizedBox(height: isSmallScreen ? 30 : 40),
                              _buildNameField(),
                              const SizedBox(height: 20),
                              _buildPasswordField(),
                              const SizedBox(height: 10),
                              _buildRememberMe(),
                              const SizedBox(height: 25),
                              _buildLoginButton(),
                              SizedBox(height: isSmallScreen ? 20 : 30),
                              _buildFooter(isSmallScreen),
                            ],
                          ),
                        ),
                      ),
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

  Widget _buildLogo(bool isSmallScreen) {
    return Hero(
      tag: 'passport_logo',
      child: Container(
        width: isSmallScreen ? 90 : 110,
        height: isSmallScreen ? 90 : 110,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667eea).withOpacity(0.5),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Icon(
          Icons.shield_outlined,
          size: isSmallScreen ? 45 : 55,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTitle(bool isSmallScreen, bool isLargeScreen) {
    return Column(
      children: [
        Text(
          'نظام التخليص الحكومي',
          style: TextStyle(
            fontSize: isSmallScreen ? 22 : (isLargeScreen ? 32 : 28),
            fontWeight: FontWeight.w900,
            color: const Color(0xFF667eea),
            letterSpacing: 0.5,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        Text(
          'تسجيل الدخول',
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : (isLargeScreen ? 20 : 18),
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      textAlign: TextAlign.right,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: 'اسم المستخدم',
        hintText: 'أدخل اسم المستخدم',
        prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF764ba2)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 20,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال اسم المستخدم';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      textAlign: TextAlign.right,
      obscureText: _obscurePassword,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        hintText: '••••••••',
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF764ba2)),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: Colors.grey[600],
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 20,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال كلمة المرور';
        }
        return null;
      },
    );
  }

  Widget _buildRememberMe() {
    return Row(
      children: [
        Transform.scale(
          scale: 1.1,
          child: Checkbox(
            value: _rememberMe,
            onChanged: (value) {
              setState(() {
                _rememberMe = value!;
              });
            },
            activeColor: const Color(0xFF667eea),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
        const Text(
          'تذكرني',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF667eea),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: const Color(0xFF667eea).withOpacity(0.5),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 25,
                width: 25,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'تسجيل الدخول',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.login, size: 24),
                ],
              ),
      ),
    );
  }

  Widget _buildFooter(bool isSmallScreen) {
    final currentYear = DateTime.now().year;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                '💼',
                style: TextStyle(fontSize: isSmallScreen ? 20 : 24),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
          ],
        ),
        SizedBox(height: isSmallScreen ? 16 : 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.code, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 6),
                  Text(
                    'تم التطوير بواسطة',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'م/ زياد طلعت',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '01098942843',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '© $currentYear جميع الحقوق محفوظة',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
