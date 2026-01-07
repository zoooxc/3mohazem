// ignore_for_file: deprecated_member_use, file_names

import 'package:abo_fotouh/CARDS/FormsCard/Reportforms.dart';
import 'package:abo_fotouh/CARDS/FormsCard/SendForms.dart' as sendforms;
import 'package:abo_fotouh/CARDS/FormsCard/recieveforms.dart';
import 'package:flutter/material.dart';

class FormsCard extends StatefulWidget {
  final String username;

  const FormsCard({super.key, required this.username});

  @override
  State<FormsCard> createState() => _FormsCardState();
}

class _FormsCardState extends State<FormsCard> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = _isLargeScreen();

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
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isLargeScreen ? 1200 : double.infinity,
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  SizedBox(height: _getResponsiveSpacing(16)),
                  _buildTabBar(),
                  SizedBox(height: _getResponsiveSpacing(20)),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(40),
                          topRight: Radius.circular(40),
                        ),
                      ),
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          ReceiveFormsPage(username: widget.username),
                          sendforms.TransferFormsPage(),

                          ReportsPage(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isLargeScreen = _isLargeScreen();
    final isMediumScreen = _isMediumScreen();

    return Container(
      padding: EdgeInsets.all(_getResponsivePadding(20)),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              icon: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: _getResponsiveIconSize(24),
              ),
            ),
          ),
          SizedBox(width: _getResponsiveSpacing(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ' الاستمارات',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _getResponsiveFontSize(
                      isLargeScreen
                          ? 36
                          : isMediumScreen
                          ? 32
                          : 28,
                    ),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: _getResponsiveSpacing(4)),
                Text(
                  'اختر الخدمه المطلوبه',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: _getResponsiveFontSize(isLargeScreen ? 16 : 14),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(_getResponsivePadding(14)),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.article,
              color: Colors.white,
              size: _getResponsiveIconSize(32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final isLargeScreen = _isLargeScreen();
    final isSmallScreen = MediaQuery.of(context).size.width < 360;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: _getResponsivePadding(16)),
      padding: EdgeInsets.all(_getResponsivePadding(4)),
      constraints: BoxConstraints(
        maxWidth: isLargeScreen ? 800 : double.infinity,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade600, Colors.cyan.shade400],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.teal.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: TextStyle(
          fontSize: _getResponsiveFontSize(isLargeScreen ? 15 : 13),
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: _getResponsiveFontSize(isLargeScreen ? 15 : 13),
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          _buildTab(Icons.receipt_long, 'استلام الاستمارات', isSmallScreen),
          _buildTab(Icons.description, 'تحويل الاستمارات', isSmallScreen),
          _buildTab(Icons.list_alt, 'تقارير الاستمارات', isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String text, bool isSmallScreen) {
    final isLargeScreen = _isLargeScreen();

    return Tab(
      height: _getResponsiveHeight(isLargeScreen ? 60 : 50),
      child: isSmallScreen
          ? Icon(icon, size: _getResponsiveIconSize(20))
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: _getResponsiveIconSize(isLargeScreen ? 20 : 18),
                ),
                SizedBox(width: _getResponsiveSpacing(6)),
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }

  // Helper methods for responsive design
  bool _isLargeScreen() {
    return MediaQuery.of(context).size.width >= 1024;
  }

  bool _isMediumScreen() {
    return MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;
  }

  double _getResponsiveFontSize(double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSize * 1.05; // تقليل من 1.2 إلى 1.05
    } else if (width >= 600) {
      return baseSize * 1.05;
    } else if (width < 360) {
      return baseSize * 0.9;
    }
    return baseSize;
  }

  double _getResponsiveIconSize(double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSize * 1.1; // تقليل من 1.3 إلى 1.1
    } else if (width >= 600) {
      return baseSize * 1.1;
    }
    return baseSize;
  }

  double _getResponsivePadding(double basePadding) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return basePadding * 1.2; // تقليل من 1.5 إلى 1.2
    } else if (width >= 600) {
      return basePadding * 1.1;
    } else if (width < 360) {
      return basePadding * 0.8;
    }
    return basePadding;
  }

  double _getResponsiveSpacing(double baseSpacing) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseSpacing * 1.2; // تقليل من 1.4 إلى 1.2
    } else if (width >= 600) {
      return baseSpacing * 1.1;
    }
    return baseSpacing;
  }

  double _getResponsiveHeight(double baseHeight) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) {
      return baseHeight * 1.1; // تقليل من 1.2 إلى 1.1
    }
    return baseHeight;
  }
}
