// ignore_for_file: deprecated_member_use, file_names, must_be_immutable

import 'package:abo_fotouh/CARDS/newwork/جوازات.dart';
import 'package:flutter/material.dart';

import 'تصاريح العمل .dart';
import 'تغير المهنه.dart';
import 'سجل مدني.dart';
import 'شهاده الجيش.dart';

class NewWorkPage extends StatefulWidget {
  String username;
  String officeName;
  NewWorkPage({super.key, required this.officeName, required this.username});

  @override
  State<NewWorkPage> createState() => _NewWorkPageState();
}

class _NewWorkPageState extends State<NewWorkPage>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _scaleAnimations;
  late List<Animation<Offset>> _slideAnimations;

  final List<WorkTypeCard> workTypes = [
    WorkTypeCard(
      title: 'جوازات',
      icon: Icons.card_travel,
      color: Colors.teal,
      route: '/passports',
    ),
    WorkTypeCard(
      title: 'تصاريح عمل',
      icon: Icons.work,
      color: Colors.blue,
      route: '/work-permits',
    ),
    WorkTypeCard(
      title: 'شهاده جيش',
      icon: Icons.military_tech,
      color: Colors.green,
      route: '/military',
    ),
    WorkTypeCard(
      title: 'تغير مهنه',
      icon: Icons.change_circle,
      color: Colors.orange,
      route: '/profession-change',
    ),
    WorkTypeCard(
      title: 'قوي عامله(شهادات قياس المهاره)',
      icon: Icons.business_center,
      color: Colors.purple,
      route: '/labor-force',
    ),
    WorkTypeCard(
      title: 'قضايا',
      icon: Icons.gavel,
      color: Colors.red,
      route: '/cases',
    ),
    WorkTypeCard(
      title: 'سجل مدني',
      icon: Icons.assignment_ind,
      color: Colors.indigo,
      route: '/civil-registry',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      workTypes.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
    );

    _scaleAnimations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.elasticOut));
    }).toList();

    _slideAnimations = _controllers.map((controller) {
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
      );
    }).toList();

    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: 200 + (i * 150)), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _getPageForCard(WorkTypeCard card) {
    switch (card.route) {
      case '/passports':
        return PassportCreatCustomer(
          officeName: widget.officeName,
          username: widget.username,
        );
      case '/work-permits':
        return worklicense(officeName: widget.officeName);
      case '/military':
        return militaryQualification(officeName: widget.officeName);
      case '/profession-change':
        return changeProfession(officeName: widget.officeName);
      case '/labor-force':
        return WorkDetailPage(title: card.title, color: card.color);
      case '/cases':
        return WorkDetailPage(title: card.title, color: card.color);
      case '/civil-registry':
        return CivilRegistryForm(officeName: widget.officeName);
      default:
        return WorkDetailPage(title: card.title, color: card.color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final isDesktop = screenWidth >= 1024;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF1E3A8A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 40 : (isTablet ? 24 : 16),
                  vertical: isDesktop ? 24 : (isTablet ? 20 : 16),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: isDesktop ? 32 : (isTablet ? 28 : 24),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: isDesktop ? 16 : 12),
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 600),
                      builder: (context, double value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(30 * (1 - value), 0),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        'شغل جديد',
                        style: TextStyle(
                          fontSize: isDesktop ? 40 : (isTablet ? 36 : 28),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 48 : (isTablet ? 32 : 20),
                      vertical: isDesktop ? 32 : (isTablet ? 24 : 16),
                    ),
                    child: Column(
                      children: [
                        // Title
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, double value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.scale(
                                scale: value,
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 40 : (isTablet ? 32 : 24),
                              vertical: isDesktop ? 20 : (isTablet ? 16 : 12),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'اختر نوع الشغل',
                              style: TextStyle(
                                fontSize: isDesktop ? 28 : (isTablet ? 24 : 20),
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 60 : (isTablet ? 40 : 30)),

                        // Cards Grid
                        LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount;
                            double childAspectRatio;
                            double spacing;

                            if (isDesktop) {
                              crossAxisCount = 3;
                              childAspectRatio = 1.4;
                              spacing = 24;
                            } else if (isTablet) {
                              crossAxisCount = 2;
                              childAspectRatio = 1.3;
                              spacing = 20;
                            } else {
                              crossAxisCount = 1;
                              childAspectRatio = 2.2;
                              spacing = 16;
                            }

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: spacing,
                                    mainAxisSpacing: spacing,
                                    childAspectRatio: childAspectRatio,
                                  ),
                              itemCount: workTypes.length,
                              itemBuilder: (context, index) {
                                return SlideTransition(
                                  position: _slideAnimations[index],
                                  child: ScaleTransition(
                                    scale: _scaleAnimations[index],
                                    child: WorkTypeCardWidget(
                                      card: workTypes[index],
                                      isDesktop: isDesktop,
                                      isTablet: isTablet,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                _getPageForCard(
                                                  workTypes[index],
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        SizedBox(height: isDesktop ? 40 : (isTablet ? 30 : 20)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkTypeCardWidget extends StatefulWidget {
  final WorkTypeCard card;
  final VoidCallback onTap;
  final bool isDesktop;
  final bool isTablet;

  const WorkTypeCardWidget({
    super.key,
    required this.card,
    required this.onTap,
    this.isDesktop = false,
    this.isTablet = false,
  });

  @override
  State<WorkTypeCardWidget> createState() => _WorkTypeCardWidgetState();
}

class _WorkTypeCardWidgetState extends State<WorkTypeCardWidget>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _hoverController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = widget.isDesktop ? 70.0 : (widget.isTablet ? 60.0 : 50.0);
    final iconCircleSize = widget.isDesktop
        ? 40.0
        : (widget.isTablet ? 36.0 : 32.0);
    final fontSize = widget.isDesktop ? 20.0 : (widget.isTablet ? 18.0 : 16.0);
    final horizontalPadding = widget.isDesktop
        ? 24.0
        : (widget.isTablet ? 20.0 : 16.0);
    final verticalPadding = widget.isDesktop
        ? 20.0
        : (widget.isTablet ? 16.0 : 12.0);

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              elevation: _isHovered ? 20 : 12,
              borderRadius: BorderRadius.circular(20),
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: _isHovered
                          ? [
                              widget.card.color.shade600,
                              widget.card.color.shade800,
                            ]
                          : [
                              widget.card.color.shade500,
                              widget.card.color.shade700,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: widget.card.color.withOpacity(0.4),
                        blurRadius: _isHovered ? 25 : 15,
                        offset: Offset(0, _isHovered ? 12 : 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Background icon
                      Positioned(
                        left: -20,
                        top: -10,
                        child: AnimatedOpacity(
                          opacity: _isHovered ? 0.2 : 0.12,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            widget.card.icon,
                            size: iconSize + 40,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      // Content
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: verticalPadding,
                        ),
                        child: Row(
                          children: [
                            // Icon circle
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: iconSize,
                              height: iconSize,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                shape: BoxShape.circle,
                                boxShadow: _isHovered
                                    ? [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.3),
                                          blurRadius: 15,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Icon(
                                widget.card.icon,
                                size: iconCircleSize,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(
                              width: widget.isDesktop
                                  ? 20
                                  : (widget.isTablet ? 16 : 12),
                            ),

                            // Title
                            Expanded(
                              child: Text(
                                widget.card.title,
                                style: TextStyle(
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            // Arrow icon
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              transform: Matrix4.translationValues(
                                _isHovered ? 5 : 0,
                                0,
                                0,
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                                size: widget.isDesktop
                                    ? 24
                                    : (widget.isTablet ? 20 : 18),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Shine effect
                      if (_isHovered)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.15),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class WorkTypeCard {
  final String title;
  final IconData icon;
  final MaterialColor color;
  final String route;

  WorkTypeCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class WorkDetailPage extends StatelessWidget {
  final String title;
  final MaterialColor color;

  const WorkDetailPage({super.key, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: color, elevation: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.shade500, color.shade800],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.construction,
                size: isDesktop ? 100 : (isTablet ? 80 : 60),
                color: Colors.white.withOpacity(0.8),
              ),
              SizedBox(height: isDesktop ? 24 : 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isDesktop ? 36 : (isTablet ? 32 : 24),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: isDesktop ? 16 : 12),
              Text(
                'الصفحة قيد الإنشاء',
                style: TextStyle(
                  fontSize: isDesktop ? 20 : (isTablet ? 18 : 16),
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
