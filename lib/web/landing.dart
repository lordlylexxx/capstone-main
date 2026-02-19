import 'package:flutter/material.dart';
import 'package:mycapstone_project/web/login.dart';
import 'package:mycapstone_project/web/signup.dart';
import 'package:mycapstone_project/web/homepage.dart';
import 'package:mycapstone_project/app_theme.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    // Floating animation controller
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _floatAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    
    // Pulse animation controller
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Force dark mode for landing page - use mandatory background from homepage
    final primaryColor = AppTheme.primaryAqua; // Use theme primary color
    final secondaryColor = AppTheme.secondaryIceBlue;
    
    // Use the same mandatory background as homepage
    // Removed AppBar to fix the topbar issue
    return Scaffold(
      backgroundColor: AppTheme.mandatoryBackground,
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
        ),
        child: Stack(
          children: [
            // Animated background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.mandatoryBackground,
                    AppTheme.darkDeepTeal.withOpacity(0.8),
                    const Color(0xFF0F3460),
                  ],
                ),
              ),
            ),
            
            // Decorative circles
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryColor.withOpacity(0.15),
                      primaryColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              right: -150,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      secondaryColor.withOpacity(0.1),
                      secondaryColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            
            // Main content
            Row(
              children: [
                // Left Side - Branding
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Logo - Bigger size with floating animation
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 800),
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value.clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: child,
                                ),
                              );
                            },
                            child: _buildAnimatedLogo(primaryColor, secondaryColor),
                          ),
                          const SizedBox(height: 24),
                          
                          // Subtitle
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 800),
                            curve: const Interval(0.3, 1.0),
                            builder: (context, value, child) {
                              return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                            },
                            child: Text(
                              'Smart Health Integration System',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Features Grid - 2x2 Layout
                          _buildFeaturesGrid(primaryColor),
                          const SizedBox(height: 16),
                          
                          // Description - Made longer with interactive effects
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 800),
                            curve: const Interval(0.4, 1.0),
                            builder: (context, value, child) {
                              return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                            },
                            child: _buildEnhancedDescription(),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              
                // Right Side - Actions
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Welcome text
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: const Interval(0.2, 1.0),
                          builder: (context, value, child) {
                            return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                          },
                          child: Text(
                            'Welcome Back',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Access your healthcare dashboard',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 48),
                        
                        // Login Button
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: const Interval(0.3, 1.0),
                          builder: (context, value, child) {
                            return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                          },
                          child: _buildActionButton(
                            context: context,
                            label: 'Login to Account',
                            icon: Icons.login_rounded,
                            isPrimary: true,
                            primaryColor: primaryColor,
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => const Login()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Sign Up Button
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: const Interval(0.4, 1.0),
                          builder: (context, value, child) {
                            return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                          },
                          child: _buildActionButton(
                            context: context,
                            label: 'Create New Account',
                            icon: Icons.person_add_rounded,
                            isPrimary: false,
                            primaryColor: primaryColor,
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => const Signup()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Divider
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: const Interval(0.5, 1.0),
                          builder: (context, value, child) {
                            return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                          },
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: Colors.white.withOpacity(0.3))),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: Colors.white.withOpacity(0.3))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Offline Mode Button
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: const Interval(0.6, 1.0),
                          builder: (context, value, child) {
                            return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
                          },
                          child: _buildActionButton(
                            context: context,
                            label: 'Continue Offline',
                            icon: Icons.cloud_off_rounded,
                            isPrimary: false,
                            isOutlined: false,
                            backgroundColor: secondaryColor.withOpacity(0.1),
                            textColor: Colors.white,
                            primaryColor: primaryColor,
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => HomePage(user: null)),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 48),
                        
                        // Footer
                        Text(
                          '© 2026 Smart Health Integration System. All rights reserved.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Feature card with enhanced animations - bounce, glow, and slide effects
  Widget _buildFeatureCard(IconData icon, String label, Color primaryColor, int index) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isHovered = false;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 500 + (index * 100)),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: child,
              ),
            );
          },
          child: MouseRegion(
            onEnter: (_) => setState(() => isHovered = true),
            onExit: (_) => setState(() => isHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutExpo,
              transform: Matrix4.identity()
                ..scale(isHovered ? 1.08 : 1.0)
                ..rotateZ(isHovered ? 0.02 : 0),
              transformAlignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: isHovered 
                    ? Colors.white.withOpacity(0.15)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isHovered 
                      ? primaryColor.withOpacity(0.8)
                      : Colors.white.withOpacity(0.1),
                  width: isHovered ? 2 : 1,
                ),
                boxShadow: isHovered 
                    ? [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: primaryColor.withOpacity(0.2),
                          blurRadius: 60,
                          spreadRadius: 5,
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated icon with bounce and glow
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: isHovered ? 1.2 : 1.0),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isHovered 
                                  ? [primaryColor, primaryColor.withOpacity(0.7)]
                                  : [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isHovered 
                                ? [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.5),
                                      blurRadius: 20,
                                      offset: const Offset(0, 5),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            icon, 
                            color: isHovered ? Colors.white : Colors.white70, 
                            size: 36
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  // Animated text with slide
                  TweenAnimationBuilder<Offset>(
                    tween: Tween(begin: const Offset(0, 10), end: Offset.zero),
                    duration: const Duration(milliseconds: 200),
                    builder: (context, offset, child) {
                      return Transform.translate(
                        offset: offset,
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isHovered ? Colors.white : Colors.white70,
                            fontSize: 15,
                            fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Build 2x2 Features Grid with staggered animations
  Widget _buildFeaturesGrid(Color primaryColor) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: const Interval(0.5, 1.0),
      builder: (context, value, child) {
        return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              SizedBox(
                width: 200,
                child: _buildFeatureCard(Icons.health_and_safety_rounded, 'Health Monitoring', primaryColor, 0),
              ),
              SizedBox(
                width: 200,
                child: _buildFeatureCard(Icons.analytics_rounded, 'Advanced Analytics', primaryColor, 1),
              ),
              SizedBox(
                width: 200,
                child: _buildFeatureCard(Icons.security_rounded, 'Secure & Private', primaryColor, 2),
              ),
              SizedBox(
                width: 200,
                child: _buildFeatureCard(Icons.cloud_sync_rounded, 'Cloud Sync', primaryColor, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isPrimary,
    bool isOutlined = true,
    Color? backgroundColor,
    Color? textColor,
    required Color primaryColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: isPrimary
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 22),
              label: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            )
          : isOutlined
              ? OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: Icon(icon, size: 22),
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: BorderSide(color: primaryColor, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: onPressed,
                  icon: Icon(icon, size: 22),
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: backgroundColor,
                    foregroundColor: textColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
    );
  }

  // Enhanced description with single paragraph and smooth typing/fade animation
  Widget _buildEnhancedDescription() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: const Interval(0.4, 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.primaryAqua.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Animated header
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: const Interval(0.2, 0.8),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - value)),
                    child: Row(
                      children: [
                        Icon(
                          Icons.health_and_safety_rounded,
                          color: AppTheme.primaryAqua,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Smart Health Integration System',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Single paragraph - clean and professionally structured
            _AnimatedDescriptionText(),
          ],
        ),
      ),
    );
  }

  // Animated Logo using bg2.png with subtle effects
  Widget _buildAnimatedLogo(Color primaryColor, Color secondaryColor) {
    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedBuilder(
            animation: Listenable.merge([_floatAnimation, _pulseAnimation]),
            builder: (context, child) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeInOut,
                builder: (context, introValue, _) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _isHovered ? 1 : 0),
                    duration: const Duration(milliseconds: 200),
                    builder: (context, hoverValue, _) {
                      // Subtle floating offset
                      final floatOffset = _isHovered ? 0.0 : _floatAnimation.value * 2;
                      
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 120,
                        height: 120,
                        transform: Matrix4.identity()
                          ..translate(0.0, floatOffset - (2.0 * hoverValue))
                          ..scale(1.0 + (0.02 * hoverValue)),
                        transformAlignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.2),
                              blurRadius: 15,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/bg2.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.medical_services_rounded,
                                size: 50,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

// Animated Description Text with fade-in effect for each word
class _AnimatedDescriptionText extends StatefulWidget {
  @override
  State<_AnimatedDescriptionText> createState() => _AnimatedDescriptionTextState();
}

class _AnimatedDescriptionTextState extends State<_AnimatedDescriptionText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  
  final String _description = 
      'A comprehensive healthcare management solution designed for modern medical facilities. '
      'Track patient records efficiently, manage appointments seamlessly, analyze health metrics in real-time, '
      'and provide better patient care through our integrated system. With advanced analytics, intuitive tools, '
      'and secure cloud-based storage, healthcare professionals can make informed decisions and improve overall clinic productivity.';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    // Start animation after a delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Text(
        _description,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.white70,
          height: 1.6,
        ),
      ),
    );
  }
}

