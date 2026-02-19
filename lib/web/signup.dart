import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/web/homepage.dart';
import 'package:mycapstone_project/web/landing.dart';
import 'package:flutter/gestures.dart';
import 'package:mycapstone_project/web/login.dart';
import 'package:mycapstone_project/app_theme.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _agreeToTerms = false;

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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> signUp() async {
    if (nameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all fields',
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
      return;
    }

    if (!_agreeToTerms) {
      Get.snackbar(
        'Error',
        'Please agree to the Terms of Service',
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.snackbar(
        'Success',
        'Account created successfully!',
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
      );
      Get.offAll(() => const HomePage(user: null));
    } catch (e) {
      Get.snackbar(
        'Sign Up Failed',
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

          // Right side - Signup form
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              child: _buildSignupCard(context, primaryColor, isDark, isCompact: false),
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
        _buildSignupCard(context, primaryColor, isDark, isCompact: true),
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

  Widget _buildSignupCard(BuildContext context, Color primaryColor, bool isDark, {required bool isCompact}) {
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
                'Create Account',
                style: TextStyle(
                  fontSize: isCompact ? 28 : 32,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.darkDeepTeal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign up to get started',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white60 : AppTheme.mutedCoolGray,
                ),
              ),
            ],
          ),
          SizedBox(height: isCompact ? 28 : 32),

          // Name Field
          _buildTextField(
            controller: nameController,
            hintText: 'Full Name',
            icon: Icons.person_outline,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          const SizedBox(height: 16),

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
          _buildPasswordField(primaryColor, isDark, isPassword: true),
          const SizedBox(height: 16),

          // Confirm Password Field
          _buildPasswordField(primaryColor, isDark, isPassword: false),
          const SizedBox(height: 16),

          // Terms checkbox
          Row(
            children: [
              Checkbox(
                value: _agreeToTerms,
                onChanged: (value) => setState(() => _agreeToTerms = value ?? false),
                activeColor: primaryColor,
              ),
              Expanded(
                child: Text(
                  'I agree to the Terms of Service and Privacy Policy',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : AppTheme.mutedCoolGray,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Sign Up Button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : signUp,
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
                        const Icon(Icons.person_add, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Sign In Link
          Center(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: isDark ? Colors.white60 : AppTheme.mutedCoolGray, fontSize: 14),
                children: [
                  const TextSpan(text: "Already have an account? "),
                  TextSpan(
                    text: 'Sign In',
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                    recognizer: TapGestureRecognizer()..onTap = () => Get.to(() => const Login()),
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

  Widget _buildPasswordField(Color primaryColor, bool isDark, {required bool isPassword}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: isPassword ? passwordController : confirmPasswordController,
        obscureText: isPassword ? _obscurePassword : _obscureConfirmPassword,
        style: TextStyle(color: isDark ? Colors.white : AppTheme.darkDeepTeal),
        decoration: InputDecoration(
          hintText: isPassword ? 'Create a password' : 'Confirm your password',
          hintStyle: TextStyle(color: AppTheme.mutedCoolGray.withOpacity(0.6)),
          prefixIcon: Icon(Icons.lock_outline_rounded, color: primaryColor, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              (isPassword ? _obscurePassword : _obscureConfirmPassword) 
                  ? Icons.visibility_off_outlined 
                  : Icons.visibility_outlined, 
              color: AppTheme.mutedCoolGray, 
              size: 20
            ),
            onPressed: () => setState(() {
              if (isPassword) {
                _obscurePassword = !_obscurePassword;
              } else {
                _obscureConfirmPassword = !_obscureConfirmPassword;
              }
            }),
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
}
