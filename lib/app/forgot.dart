import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app/login.dart';
import 'package:mycapstone_project/app_theme.dart';

class ForgotPassword extends StatefulWidget {
	const ForgotPassword({super.key});

	@override
	State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
	final TextEditingController emailController = TextEditingController();
	bool _isLoading = false;

	Future<void> resetPassword() async {
		final String email = emailController.text.trim();
		if (email.isEmpty) {
			Get.snackbar(
				'Error',
				'Please enter your email address',
				backgroundColor: const Color(0xFFD32F2F),
				colorText: Colors.white,
			);
			return;
		}
		setState(() => _isLoading = true);
		try {
			// Configure ActionCodeSettings to handle the reset link inside the app.
			// Replace the `url` with your app's deep link or continue URL configured
			// in Firebase Dynamic Links or your web handler.
			// Use the Firebase project hosting domain so the link is allowlisted by
			// default if you enable Firebase Hosting, or add this domain to
			// Firebase Console -> Authentication -> Settings -> Authorized domains.
			// Replace with your Dynamic Links domain if you have one (recommended).
			final ActionCodeSettings actionCodeSettings = ActionCodeSettings(
				url: 'https://capstone-c98f9.firebaseapp.com/reset?email=${Uri.encodeComponent(email)}',
				handleCodeInApp: true,
				androidPackageName: 'com.example.mycapstone_project',
				androidInstallApp: true,
				androidMinimumVersion: '21',
				iOSBundleId: 'com.example.mycapstone_project',
			);

			await FirebaseAuth.instance.sendPasswordResetEmail(
				email: email,
				actionCodeSettings: actionCodeSettings,
			);
			Get.snackbar(
				'Success',
				'Password reset link sent. Open the link in this app to complete reset.',
				backgroundColor: const Color(0xFF388E3C),
				colorText: Colors.white,
			);
			Future.delayed(const Duration(seconds: 2), () {
				Get.offAll(() => const Login());
			});
		} on FirebaseAuthException catch (e) {
			final String msg = e.message ?? e.code;
			// If the error indicates an authorized domain / reCAPTCHA issue,
			// attempt a fallback plain reset email (no ActionCodeSettings) to
			// verify basic email deliverability.
			if (msg.toLowerCase().contains('allowlist') ||
			    msg.toLowerCase().contains('domain') ||
			    msg.toLowerCase().contains('recaptcha')) {
				// ignore: avoid_print
				print('ActionCodeSettings send failed: $msg — trying plain send as fallback');
				try {
					await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
					Get.snackbar(
						'Fallback Sent',
						'Password reset email sent (fallback). Check your inbox/spam.',
						backgroundColor: const Color(0xFF388E3C),
						colorText: Colors.white,
					);
					Future.delayed(const Duration(seconds: 2), () {
						Get.offAll(() => const Login());
					});
				} catch (fallbackErr) {
					// ignore: avoid_print
					print('Fallback send failed: $fallbackErr');
					Get.snackbar(
						'Reset Failed',
						fallbackErr.toString(),
						backgroundColor: const Color(0xFFD32F2F),
						colorText: Colors.white,
					);
				}
			} else {
				Get.snackbar(
					'Reset Failed',
					msg,
					backgroundColor: const Color(0xFFD32F2F),
					colorText: Colors.white,
				);
			}
		} catch (e) {
			Get.snackbar(
				'Reset Failed',
				e.toString(),
				backgroundColor: const Color(0xFFD32F2F),
				colorText: Colors.white,
			);
		} finally {
			setState(() => _isLoading = false);
		}
	}

	@override
	void dispose() {
		emailController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: AppTheme.lightOffWhite,
			appBar: AppBar(
				elevation: 0,
				backgroundColor: AppTheme.darkDeepTeal,
				leading: IconButton(
					icon: Icon(Icons.arrow_back, color: AppTheme.lightOffWhite),
					onPressed: () {
						Navigator.of(context).pushReplacement(
							MaterialPageRoute(builder: (context) => const Login()),
						);
					},
				),
				title: Text(
					'Forgot Password',
					style: Theme.of(context).textTheme.headlineMedium?.copyWith(
								color: AppTheme.lightOffWhite,
							),
				),
			),
			body: SingleChildScrollView(
				child: Padding(
					padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
					child: Column(
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							Center(
								child: Container(
									width: 100,
									height: 100,
									decoration: BoxDecoration(
										color: AppTheme.primaryAqua.withOpacity(0.2),
										borderRadius: BorderRadius.circular(20),
										border: Border.all(color: AppTheme.primaryAqua, width: 2),
									),
									child: Icon(
										Icons.lock_reset,
										color: AppTheme.primaryAqua,
										size: 50,
									),
								),
							),
							const SizedBox(height: 32),
							Text(
								'Reset Password',
								style: Theme.of(context).textTheme.displaySmall?.copyWith(
											color: AppTheme.darkDeepTeal,
										),
							),
							const SizedBox(height: 8),
							Text(
								'Enter your email address and we\'ll send you a link to reset your password.',
								style: Theme.of(context).textTheme.bodyLarge?.copyWith(
											color: AppTheme.mutedCoolGray,
										),
							),
							const SizedBox(height: 32),
							Text(
								'Email Address',
								style: Theme.of(context).textTheme.titleMedium?.copyWith(
											color: AppTheme.darkDeepTeal,
										),
							),
							const SizedBox(height: 8),
							TextField(
								controller: emailController,
								keyboardType: TextInputType.emailAddress,
								style: TextStyle(color: AppTheme.darkDeepTeal),
								decoration: InputDecoration(
									hintText: 'you@example.com',
									hintStyle: TextStyle(color: AppTheme.mutedCoolGray),
									prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryAqua),
									border: OutlineInputBorder(
										borderRadius: BorderRadius.circular(12),
										borderSide: BorderSide(color: AppTheme.mutedCoolGray),
									),
									enabledBorder: OutlineInputBorder(
										borderRadius: BorderRadius.circular(12),
										borderSide: BorderSide(color: AppTheme.mutedCoolGray),
									),
									focusedBorder: OutlineInputBorder(
										borderRadius: BorderRadius.circular(12),
										borderSide: BorderSide(color: AppTheme.primaryAqua, width: 2),
									),
									filled: true,
									fillColor: Colors.white,
								),
							),
							const SizedBox(height: 32),
							SizedBox(
								width: double.infinity,
								height: 56,
								child: ElevatedButton(
									onPressed: _isLoading ? null : resetPassword,
									style: ElevatedButton.styleFrom(
										backgroundColor: AppTheme.primaryAqua,
										foregroundColor: AppTheme.darkDeepTeal,
										shape: RoundedRectangleBorder(
											borderRadius: BorderRadius.circular(12),
										),
										elevation: 2,
									),
									child: _isLoading
											? SizedBox(
													height: 24,
													width: 24,
													child: CircularProgressIndicator(
														valueColor: AlwaysStoppedAnimation<Color>(AppTheme.darkDeepTeal),
														strokeWidth: 2.5,
													),
												)
											: Text(
													'Send Reset Link',
													style: Theme.of(context).textTheme.titleLarge?.copyWith(
																color: AppTheme.darkDeepTeal,
															),
												),
								),
							),
							const SizedBox(height: 24),
							Center(
								child: Row(
									mainAxisAlignment: MainAxisAlignment.center,
									children: [
										Text(
											'Remember your password? ',
											style: Theme.of(context).textTheme.bodyMedium?.copyWith(
														color: AppTheme.mutedCoolGray,
													),
										),
										GestureDetector(
											onTap: () {
												Get.offAll(() => const Login());
											},
											child: Text(
												'Sign In',
												style: Theme.of(context).textTheme.titleMedium?.copyWith(
															color: AppTheme.primaryAqua,
															fontWeight: FontWeight.bold,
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
		);
	}
}
