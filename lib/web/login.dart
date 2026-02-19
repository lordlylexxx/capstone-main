import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/web/homepage.dart';
import 'package:mycapstone_project/web/landing.dart';
import 'package:flutter/gestures.dart';
import 'package:mycapstone_project/web/signup.dart';
import 'package:mycapstone_project/web/forgot.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  Future<void> signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.setCustomParameters({'login_hint': 'user@example.com'});

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithPopup(googleProvider);

      if (userCredential.user != null) {
        Get.snackbar(
          'Success',
          'Google sign-in successful!',
          backgroundColor: const Color(0xFF388E3C),
          colorText: Colors.white,
        );
        Get.offAll(() => const HomePage(user: null));
      }
    } catch (e) {
      Get.snackbar(
        'Google Sign-In Failed',
        'Failed to sign in with Google. Please try again.',
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
      print('Google Sign-In Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all fields',
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.snackbar(
        'Success',
        'Login successful!',
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
      );
      Get.offAll(() => const HomePage(user: null));
    } catch (e) {
      Get.snackbar(
        'Login Failed',
        e.toString(),
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWideScreen = size.width > 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Get theme colors directly without GetX
    final primaryColor = AppTheme.getPrimaryColor(isDark ? ThemeMode.dark : ThemeMode.light);
    final secondaryColor = AppTheme.getSecondaryColor(isDark ? ThemeMode.dark : ThemeMode.light);

    return Scaffold(
      backgroundColor: AppTheme.mandatoryBackground,
      body: Stack(
        children: [
          // Animated background
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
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
            right: -100,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [primaryColor.withOpacity(0.15), primaryColor.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -180,
            left: -180,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [secondaryColor.withOpacity(0.1), secondaryColor.withOpacity(0.0)],
                ),
              ),
            ),
          ),

          // Main content
          FadeTransition(
            opacity: _fadeAnimation,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWideScreen ? 0 : 24,
                      vertical: 40,
                    ),
                    child: isWideScreen
                        ? _buildWideScreenLayout(context, primaryColor, isDark)
                        : _buildMobileLayout(context, primaryColor, isDark),
                  ),
                ),
              ),
            ),
          ),

          // Back button
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: isDark ? Colors.white : AppTheme.darkDeepTeal,
                    size: 24,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const LandingPage()),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideScreenLayout(BuildContext context, Color primaryColor, bool isDark) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1100),
      child: Row(
        children: [
          // Left side - Branding (without DSUHIS text)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(50),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(0.7)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/bg2.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.medical_services, color: Colors.white, size: 50);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Smart Health Integration System',
                    style: TextStyle(
                      fontSize: 18,
                      color: isDark ? Colors.white60 : AppTheme.mutedCoolGray,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildFeatureItem(Icons.shield_outlined, 'Secure & Private', primaryColor, isDark),
                  const SizedBox(height: 12),
                  _buildFeatureItem(Icons.analytics_outlined, 'Advanced Analytics', primaryColor, isDark),
                  const SizedBox(height: 12),
                  _buildFeatureItem(Icons.cloud_sync_outlined, 'Cloud Sync', primaryColor, isDark),
                ],
              ),
            ),
          ),

          // Right side - Login form
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              child: _buildLoginCard(context, primaryColor, isDark, isCompact: false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, Color primaryColor, bool isDark) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [primaryColor, primaryColor.withOpacity(0.7)],
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/bg2.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.medical_services, color: Colors.white, size: 50);
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildLoginCard(context, primaryColor, isDark, isCompact: true),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String text, Color primaryColor, bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 22),
        ),
        const SizedBox(width: 14),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : AppTheme.darkDeepTeal,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard(BuildContext context, Color primaryColor, bool isDark, {required bool isCompact}) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 24 : 36),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: isCompact ? 28 : 32,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.darkDeepTeal,
                ),
              ),
              const SizedBox(height: 8),
              // Typing animation description
              _TypingDescriptionText(
                text: 'Sign in to access your healthcare dashboard',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white60 : AppTheme.mutedCoolGray,
                ),
              ),
            ],
          ),
          SizedBox(height: isCompact ? 28 : 32),

          // Email Field
          _buildTextField(
            controller: emailController,
            hintText: 'you@example.com',
            icon: Icons.email_outlined,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // Password Field
          _buildPasswordField(primaryColor, isDark),
          const SizedBox(height: 8),

          // Forgot Password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Get.to(() => const ForgotPassword()),
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Sign In Button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : signIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppTheme.mutedCoolGray.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.login, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Sign In',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Divider
          Row(
            children: [
              Expanded(child: Divider(color: AppTheme.mutedCoolGray.withOpacity(0.2))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'OR',
                  style: TextStyle(color: AppTheme.mutedCoolGray, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(child: Divider(color: AppTheme.mutedCoolGray.withOpacity(0.2))),
            ],
          ),
          const SizedBox(height: 20),

          // Social Login Buttons
          Row(
            children: [
              Expanded(child: _buildSocialButton('Google', Icons.g_mobiledata, const Color(0xFF4285F4), primaryColor, isDark)),
              const SizedBox(width: 12),
              Expanded(child: _buildSocialButton('Facebook', Icons.facebook, const Color(0xFF1877F3), primaryColor, isDark)),
            ],
          ),
          const SizedBox(height: 20),

          // Offline mode
          OutlinedButton.icon(
            icon: const Icon(Icons.cloud_off_outlined, size: 18),
            label: const Text('Continue Offline'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? Colors.white60 : AppTheme.mutedCoolGray,
              side: BorderSide(color: AppTheme.mutedCoolGray.withOpacity(0.3)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              Get.offAll(() => HomePage(user: null), arguments: {'offline': true});
            },
          ),
          const SizedBox(height: 20),

          // Sign Up Link
          Center(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: isDark ? Colors.white60 : AppTheme.mutedCoolGray, fontSize: 14),
                children: [
                  const TextSpan(text: "Don't have an account? "),
                  TextSpan(
                    text: 'Sign Up',
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                    recognizer: TapGestureRecognizer()..onTap = () => Get.to(() => const Signup()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required Color primaryColor,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(color: isDark ? Colors.white : AppTheme.darkDeepTeal),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: AppTheme.mutedCoolGray.withOpacity(0.6)),
          prefixIcon: Icon(icon, color: primaryColor, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppTheme.mutedCoolGray.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryColor, width: 2),
          ),
          filled: true,
          fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPasswordField(Color primaryColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: passwordController,
        obscureText: _obscurePassword,
        style: TextStyle(color: isDark ? Colors.white : AppTheme.darkDeepTeal),
        decoration: InputDecoration(
          hintText: 'Enter your password',
          hintStyle: TextStyle(color: AppTheme.mutedCoolGray.withOpacity(0.6)),
          prefixIcon: Icon(Icons.lock_outline_rounded, color: primaryColor, size: 20),
          suffixIcon: IconButton(
            icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppTheme.mutedCoolGray, size: 20),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppTheme.mutedCoolGray.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryColor, width: 2),
          ),
          filled: true,
          fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildSocialButton(String label, IconData icon, Color color, Color primaryColor, bool isDark) {
    return InkWell(
      onTap: label == 'Google' ? (_isLoading ? null : signInWithGoogle) : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          border: Border.all(color: AppTheme.mutedCoolGray.withOpacity(0.2), width: 1.5),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: isDark ? Colors.white : AppTheme.darkDeepTeal, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// Typing animation description widget
class _TypingDescriptionText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _TypingDescriptionText({
    required this.text,
    required this.style,
  });

  @override
  State<_TypingDescriptionText> createState() => _TypingDescriptionTextState();
}

class _TypingDescriptionTextState extends State<_TypingDescriptionText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _displayedText = '';
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: widget.text.length * 30),
      vsync: this,
    );
    
    _controller.addListener(() {
      final int charCount = (_controller.value * widget.text.length).round();
      if (charCount <= widget.text.length) {
        setState(() {
          _displayedText = widget.text.substring(0, charCount);
        });
      }
    });
    
    // Start typing animation after a short delay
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
    return Row(
      children: [
        Expanded(
          child: Text(
            _displayedText,
            style: widget.style,
          ),
        ),
        // Blinking cursor
        if (_controller.isCompleted || _controller.isAnimating)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, child) {
              return Opacity(
                opacity: value < 0.5 ? 1.0 : 0.0,
                child: Container(
                  width: 8,
                  height: 16,
                  decoration: BoxDecoration(
                    color: widget.style.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            },
            onEnd: () {
              if (mounted) {
                setState(() {});
              }
            },
          ),
      ],
    );
  }
}
