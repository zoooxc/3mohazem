// ignore_for_file: deprecated_member_use
import 'package:abo_fotouh/AUTH/Loginscreen.dart';
import 'package:abo_fotouh/AUTH/mangmentaccount.dart';
import 'package:abo_fotouh/inprogresspage/FollowWorkPage.dart';
import 'package:abo_fotouh/CARDS/FormsCard/Forms.dart';
import 'package:abo_fotouh/CARDS/pendinigwork/PendingOrdersPage.dart';
import 'package:abo_fotouh/CARDS/SearchPeoplePage.dart';
import 'package:abo_fotouh/CARDS/newwork/NewWorkPage.dart';
import 'package:abo_fotouh/IDCARDSCANER.DART';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  final String userName;
  final List<String> userServices; // إضافة قائمة الخدمات المتاحة للمستخدم
  final String officeName;
  const DashboardPage({
    super.key,
    this.userName = 'المستخدم',
    this.userServices = const [], // قائمة فارغة افتراضياً
    this.officeName = 'المكتب',
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerAnimation;

  // تعريف الكروت مع اسم الخدمة المطابق للقاعدة
  final List<DashboardCard> allCards = [
    DashboardCard(
      title: 'شغل جديد',
      icon: Icons.work,
      color: Colors.blue,
      route: '/new-work',
      serviceName: 'شغل جديد', // نفس الاسم في القاعدة
    ),
    DashboardCard(
      title: 'متابعة شغل',
      icon: Icons.assignment,
      color: Colors.purple,
      route: '/follow-work',
      serviceName: 'متابعة شغل',
    ),
    DashboardCard(
      title: 'استعلام عن أشخاص',
      icon: Icons.people,
      color: Colors.green,
      route: '/search-people',
      serviceName: 'استعلام عن أشخاص',
    ),
    DashboardCard(
      title: 'تقارير',
      icon: Icons.description,
      color: Colors.orange,
      route: '/reports',
      serviceName: 'تقارير',
    ),
    DashboardCard(
      title: 'إنشاء حساب جديد',
      icon: Icons.person_add,
      color: Colors.pink,
      route: '/create-account',
      serviceName: 'إنشاء حساب جديد',
    ),
    DashboardCard(
      title: 'الشغل المعلق',
      icon: Icons.pending_actions,
      color: Colors.red,
      route: '/pending-work',
      serviceName: 'الشغل المعلق',
    ),
    DashboardCard(
      title: 'الاستمارات',
      icon: Icons.description,
      color: Colors.teal,
      route: '/forms-work',
      serviceName: 'الاستمارات',
    ),
    DashboardCard(
      title: 'دوره الشغل',
      icon: Icons.description,
      color: Colors.teal,
      route: '/sycle-work',
      serviceName: 'دوره الشغل',
    ),
  ];

  // فلترة الكروت بناءً على خدمات المستخدم
  List<DashboardCard> get filteredCards {
    // طباعة للتأكد من البيانات

    if (widget.userServices.isEmpty) {
      return []; // لا توجد خدمات متاحة
    }

    // البحث مع تجاهل المسافات الزائدة والحروف الإضافية
    final filtered = allCards.where((card) {
      return widget.userServices.any((service) {
        final serviceClean = service.trim();
        final cardServiceClean = card.serviceName.trim();
        return serviceClean == cardServiceClean;
      });
    }).toList();

    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _headerAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOutBack,
    );
    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  // دالة تسجيل الخروج
  Future<void> _handleLogout() async {
    // عرض رسالة تأكيد قبل تسجيل الخروج
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تسجيل الخروج',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هل أنت متأكد من تسجيل الخروج؟',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // الانتقال إلى صفحة تسجيل الدخول
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => PassportLoginPage()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 600 && size.width < 1024;
    final isDesktop = size.width >= 1024;
    final isMobile = size.width < 600;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal.shade900,
              Colors.teal.shade700,
              Colors.cyan.shade400,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(isMobile, isTablet),
                Container(
                  margin: EdgeInsets.only(top: isMobile ? 20 : 30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        // عرض رسالة إذا لم تكن هناك خدمات متاحة
                        if (filteredCards.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.block,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'لا توجد خدمات متاحة',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'يرجى التواصل مع المسؤول لإضافة الصلاحيات',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          _buildResponsiveGrid(isMobile, isTablet, isDesktop),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile, bool isTablet) {
    return ScaleTransition(
      scale: _headerAnimation,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.userName} - ${widget.officeName}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 22 : 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _handleLogout,
                    icon: Icon(
                      Icons.logout,
                      color: Colors.white,
                      size: isMobile ? 22 : 26,
                    ),
                    tooltip: 'تسجيل الخروج',
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 16 : 24),
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.dashboard,
                      color: Colors.white,
                      size: isMobile ? 28 : 36,
                    ),
                  ),
                  SizedBox(width: isMobile ? 12 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لوحة التحكم الرئيسية',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'إدارة العمليات والحسابات',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: isMobile ? 12 : 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveGrid(bool isMobile, bool isTablet, bool isDesktop) {
    int crossAxisCount;
    double childAspectRatio;
    double spacing;

    if (isDesktop) {
      crossAxisCount = 3;
      childAspectRatio = 1.3;
      spacing = 20;
    } else if (isTablet) {
      crossAxisCount = 2;
      childAspectRatio = 1.2;
      spacing = 16;
    } else {
      crossAxisCount = 1;
      childAspectRatio = 2.5;
      spacing = 16;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: filteredCards.length, // استخدام الكروت المفلترة
      itemBuilder: (context, index) {
        return _buildAnimatedMenuCard(
          card: filteredCards[index], // استخدام الكروت المفلترة
          delay: index * 100,
          isMobile: isMobile,
          onTap: () {
            Widget page;
            switch (filteredCards[index].route) {
              case '/new-work':
                page = NewWorkPage(
                  officeName: widget.officeName,
                  username: widget.userName,
                );
                break;
              case '/follow-work':
                page = const InProgressOrdersPage();
                break;
              case '/search-people':
                page = const SearchPeoplePage();
                break;
              case '/reports':
                page = const IDCardScannerPage();
                break;
              case '/create-account':
                page = ManageAccountsPage();
                break;
              case '/pending-work':
                page = PendingOrdersPage();
                break;
              case '/forms-work':
                page = FormsCard(username: widget.userName);
                break;
              case '/sycle-work':
                page = FormsCard(username: widget.userName);
              default:
                page = PendingOrdersPage();
            }

            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => page),
            );
          },
        );
      },
    );
  }

  Widget _buildAnimatedMenuCard({
    required DashboardCard card,
    required int delay,
    required bool isMobile,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 500 + delay),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.easeOutBack,
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(50 * (1 - value), 0),
          child: Opacity(opacity: value.clamp(0.01, 1.0), child: child),
        );
      },
      child: _AnimatedMenuCard(card: card, onTap: onTap, isMobile: isMobile),
    );
  }
}

class _AnimatedMenuCard extends StatefulWidget {
  final DashboardCard card;
  final VoidCallback onTap;
  final bool isMobile;

  const _AnimatedMenuCard({
    required this.card,
    required this.onTap,
    required this.isMobile,
  });

  @override
  State<_AnimatedMenuCard> createState() => _AnimatedMenuCardState();
}

class _AnimatedMenuCardState extends State<_AnimatedMenuCard>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: _isPressed ? 12 : 4,
          shadowColor: widget.card.color.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: widget.isMobile ? 100 : 130,
            padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isPressed
                    ? [
                        widget.card.color,
                        widget.card.color.withOpacity(0.8),
                        widget.card.color.withOpacity(0.6),
                      ]
                    : [widget.card.color, widget.card.color.withOpacity(0.7)],
              ),
              boxShadow: _isPressed
                  ? [
                      BoxShadow(
                        color: widget.card.color.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: EdgeInsets.all(widget.isMobile ? 14 : 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(_isPressed ? 0.4 : 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    widget.card.icon,
                    size: widget.isMobile ? 32 : 44,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: widget.isMobile ? 14 : 20),
                Expanded(
                  child: Text(
                    widget.card.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 15 : 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                      shadows: _isPressed
                          ? [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ]
                          : [],
                    ),
                  ),
                ),
                AnimatedRotation(
                  duration: const Duration(milliseconds: 300),
                  turns: _isPressed ? 0.5 : 0,
                  child: Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white.withOpacity(0.8),
                    size: widget.isMobile ? 18 : 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardCard {
  final String title;
  final IconData icon;
  final MaterialColor color;
  final String route;
  final String serviceName; // إضافة اسم الخدمة

  DashboardCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
    required this.serviceName, // مطلوب
  });
}
