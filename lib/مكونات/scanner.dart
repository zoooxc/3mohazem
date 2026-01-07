// ignore_for_file: deprecated_member_use, use_build_context_synchronously, library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:math' as math;

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  _BarcodeScannerScreenState createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    with TickerProviderStateMixin {
  MobileScannerController cameraController = MobileScannerController();
  bool _isDetecting = false;
  bool _isTorchOn = false;
  bool _isFrontCamera = false;

  late AnimationController _animationController;
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _scanAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);

    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    _rotationController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(_rotationController);
    _rotationController.repeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
              Color(0xFF533483),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header المحسن بتصميم عصري فاخر
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // زر الرجوع بتصميم جذاب
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF7C3AED).withOpacity(0.8),
                            Color(0xFF5B21B6).withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF7C3AED).withOpacity(0.4),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.qr_code_scanner_rounded,
                                color: Color(0xFF7C3AED),
                                size: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'مسح الباركود',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            'ضع الباركود داخل الإطار للمسح',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.7),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // أزرار التحكم المحسنة
                    Row(
                      children: [
                        _buildControlButton(
                          icon: _isTorchOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          isActive: _isTorchOn,
                          onPressed: () async {
                            try {
                              await cameraController.toggleTorch();
                              setState(() {
                                _isTorchOn = !_isTorchOn;
                              });
                            } catch (e) {
                              _showErrorSnackBar('خطأ في تشغيل الفلاش: $e');
                            }
                          },
                        ),
                        SizedBox(width: 8),
                        _buildControlButton(
                          icon: _isFrontCamera
                              ? Icons.camera_front_rounded
                              : Icons.camera_rear_rounded,
                          isActive: false,
                          onPressed: () async {
                            try {
                              await cameraController.switchCamera();
                              setState(() {
                                _isFrontCamera = !_isFrontCamera;
                              });
                            } catch (e) {
                              _showErrorSnackBar('خطأ في تغيير الكاميرا: $e');
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // منطقة المسح المحسنة
              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF7C3AED).withOpacity(0.3),
                        blurRadius: 30,
                        offset: Offset(0, 15),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(
                      children: [
                        // كاميرا المسح
                        MobileScanner(
                          controller: cameraController,
                          onDetect: (capture) {
                            if (!_isDetecting) {
                              _isDetecting = true;
                              final List<Barcode> barcodes = capture.barcodes;
                              if (barcodes.isNotEmpty) {
                                final String? code = barcodes.first.rawValue;
                                if (code != null) {
                                  _showSuccessAndReturn(code);
                                }
                              }
                            }
                          },
                        ),

                        // الطبقة العلوية مع إطار المسح المتطور
                        Container(
                          child: Stack(
                            children: [
                              // قناع الخلفية بتأثير متدرج
                              CustomPaint(
                                painter: ScannerOverlayPainter(),
                                size: Size.infinite,
                              ),

                              // إطار المسح الرئيسي المتحرك
                              Center(
                                child: AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _pulseAnimation.value,
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.85,
                                        height: 180,
                                        child: Stack(
                                          children: [
                                            // توهج خلفي للإطار
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Color(
                                                      0xFF7C3AED,
                                                    ).withOpacity(0.4),
                                                    blurRadius: 30,
                                                    spreadRadius: 5,
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // الإطار الرئيسي
                                            Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: Color(0xFF7C3AED),
                                                  width: 3,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),

                                            // الزوايا المتحركة والمتوهجة
                                            ...List.generate(4, (index) {
                                              return _buildAnimatedCorner(
                                                index,
                                              );
                                            }),

                                            // خط المسح المتحرك المحسن
                                            AnimatedBuilder(
                                              animation: _scanAnimation,
                                              builder: (context, child) {
                                                return Positioned(
                                                  top:
                                                      _scanAnimation.value *
                                                      150,
                                                  left: 15,
                                                  right: 15,
                                                  child: Container(
                                                    height: 3,
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          Colors.transparent,
                                                          Color(
                                                            0xFF7C3AED,
                                                          ).withOpacity(0.3),
                                                          Color(0xFF7C3AED),
                                                          Color(0xFFEC4899),
                                                          Color(0xFF7C3AED),
                                                          Color(
                                                            0xFF7C3AED,
                                                          ).withOpacity(0.3),
                                                          Colors.transparent,
                                                        ],
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Color(
                                                            0xFF7C3AED,
                                                          ),
                                                          blurRadius: 15,
                                                          spreadRadius: 2,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),

                                            // نقاط ضوئية متحركة على الإطار
                                            AnimatedBuilder(
                                              animation: _rotationAnimation,
                                              builder: (context, child) {
                                                return Positioned(
                                                  top:
                                                      80 +
                                                      math.sin(
                                                            _rotationAnimation
                                                                .value,
                                                          ) *
                                                          60,
                                                  left:
                                                      MediaQuery.of(
                                                            context,
                                                          ).size.width *
                                                          0.425 +
                                                      math.cos(
                                                            _rotationAnimation
                                                                .value,
                                                          ) *
                                                          (MediaQuery.of(
                                                                context,
                                                              ).size.width *
                                                              0.4),
                                                  child: Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Color(0xFFEC4899),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Color(
                                                            0xFFEC4899,
                                                          ),
                                                          blurRadius: 20,
                                                          spreadRadius: 3,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // نص الإرشادات المحسن
                              Positioned(
                                bottom: 40,
                                left: 20,
                                right: 20,
                                child: Container(
                                  padding: EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF7C3AED).withOpacity(0.9),
                                        Color(0xFFEC4899).withOpacity(0.9),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(
                                          0xFF7C3AED,
                                        ).withOpacity(0.4),
                                        blurRadius: 20,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(
                                                0.2,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.center_focus_strong_rounded,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'ضع الباركود داخل الإطار',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          'تأكد من وضوح الباركود وإضاءة جيدة',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.9,
                                            ),
                                            fontSize: 13,
                                            letterSpacing: 0.3,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [Color(0xFF7C3AED), Color(0xFFEC4899)]
              : [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? Color(0xFF7C3AED).withOpacity(0.5)
              : Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Color(0xFF7C3AED).withOpacity(0.4),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCorner(int index) {
    return AnimatedBuilder(
      animation: _scanAnimation,
      builder: (context, child) {
        double opacity = 0.5 + (_scanAnimation.value * 0.5);
        return Positioned(
          top: index < 2 ? -2 : null,
          bottom: index >= 2 ? -2 : null,
          left: index % 2 == 0 ? -2 : null,
          right: index % 2 == 1 ? -2 : null,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF7C3AED).withOpacity(opacity),
                  Color(0xFFEC4899).withOpacity(opacity),
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: index == 0 ? Radius.circular(20) : Radius.zero,
                topRight: index == 1 ? Radius.circular(20) : Radius.zero,
                bottomLeft: index == 2 ? Radius.circular(20) : Radius.zero,
                bottomRight: index == 3 ? Radius.circular(20) : Radius.zero,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF7C3AED).withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessAndReturn(String code) {
    _animationController.stop();
    _pulseController.stop();
    _rotationController.stop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'تم مسح الباركود بنجاح! ✓',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 0.3,
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'الكود: $code',
                        style: TextStyle(fontSize: 12, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Color(0xFF7C3AED),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
        elevation: 10,
      ),
    );

    Future.delayed(Duration(milliseconds: 500), () {
      Navigator.pop(context, code);
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_rounded, color: Colors.white, size: 22),
            ),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    _rotationController.dispose();
    cameraController.dispose();
    super.dispose();
  }
}

// Custom Painter للخلفية المتدرجة
class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final path = Path();

    // رسم الخلفية الداكنة مع ترك مساحة للإطار
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scanWidth = size.width * 0.85;
    final scanHeight = 180.0;

    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, centerY),
          width: scanWidth,
          height: scanHeight,
        ),
        Radius.circular(20),
      ),
    );

    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
