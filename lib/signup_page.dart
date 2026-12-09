import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_page.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController firstNameController =
  TextEditingController();

  final TextEditingController lastNameController =
  TextEditingController();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
  TextEditingController();

  // =========================================================
  // PASSWORD VISIBILITY
  // =========================================================

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // =========================================================
  // SIGN UP
  // =========================================================

  Future<void> _signUp() async {
    final String firstName = firstNameController.text.trim();
    final String lastName = lastNameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();
    final String confirmPassword =
    confirmPasswordController.text.trim();

    // =======================================================
    // VALIDATION
    // =======================================================

    if (firstName.isEmpty) {
      _showMessage("Please enter your first name.");
      return;
    }

    if (lastName.isEmpty) {
      _showMessage("Please enter your last name.");
      return;
    }

    if (email.isEmpty) {
      _showMessage("Please enter your email.");
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      _showMessage("Please enter a valid email address.");
      return;
    }

    if (password.isEmpty) {
      _showMessage("Please enter a password.");
      return;
    }

    if (password.length < 6) {
      _showMessage("Password must be at least 6 characters.");
      return;
    }

    if (confirmPassword.isEmpty) {
      _showMessage("Please confirm your password.");
      return;
    }

    if (password != confirmPassword) {
      _showMessage("Passwords do not match.");
      return;
    }

    // =======================================================
    // FIREBASE SIGN UP
    // =======================================================

    try {
      // Create account using Firebase Authentication
      final UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;

      if (user == null) {
        _showMessage("Account creation failed.");
        return;
      }

      // =====================================================
      // SAVE USER DETAILS IN FIRESTORE
      // =====================================================

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'name': '$firstName $lastName',
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // =====================================================
      // SUCCESS MESSAGE
      // =====================================================

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Account created successfully! 🌸",
          ),
          duration: Duration(seconds: 2),
        ),
      );

      // =====================================================
      // OPEN HOME PAGE
      // =====================================================

      Future.delayed(
        const Duration(seconds: 1),
            () {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomePage(),
            ),
          );
        },
      );
    }

    // =======================================================
    // FIREBASE AUTH ERRORS
    // =======================================================

    on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = "This email is already registered.";
          break;

        case 'invalid-email':
          message = "Please enter a valid email address.";
          break;

        case 'weak-password':
          message = "Password is too weak.";
          break;

        case 'operation-not-allowed':
          message = "Email/Password sign-up is not enabled.";
          break;

        default:
          message = e.message ?? "Something went wrong.";
      }

      _showMessage(message);
    }

    // =======================================================
    // FIRESTORE / OTHER ERROR
    // =======================================================

    catch (e) {
      _showMessage("Something went wrong: $e");
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // =================================================
          // BACKGROUND IMAGE
          // =================================================

          Positioned.fill(
            child: Image.asset(
              'assets/images/signupp_page.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // =================================================
          // BACKGROUND OVERLAY
          // =================================================

          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.25),
            ),
          ),

          // =================================================
          // SIGNUP CONTENT
          // =================================================

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                ),
                child: Container(
                  width: 380,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  padding: const EdgeInsets.all(30),

                  // =================================================
                  // SIGNUP CARD
                  // =================================================

                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ===========================================
                      // FLOWER LOGO
                      // ===========================================

                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.pink.shade50,
                        child: const Icon(
                          Icons.local_florist,
                          size: 60,
                          color: Colors.pink,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ===========================================
                      // TITLE
                      // ===========================================

                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Join our flower family 🌸",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ===========================================
                      // FIRST NAME
                      // ===========================================

                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: firstNameController,
                          decoration:
                          const InputDecoration(
                            hintText: "First Name",
                            prefixIcon: Icon(
                              Icons.person_outline,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ===========================================
                      // LAST NAME
                      // ===========================================

                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: lastNameController,
                          decoration:
                          const InputDecoration(
                            hintText: "Last Name",
                            prefixIcon: Icon(
                              Icons.person_outline,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ===========================================
                      // EMAIL
                      // ===========================================

                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: emailController,
                          keyboardType:
                          TextInputType.emailAddress,
                          decoration:
                          const InputDecoration(
                            hintText: "Email",
                            prefixIcon: Icon(
                              Icons.email_outlined,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ===========================================
                      // PASSWORD
                      // ===========================================

                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: passwordController,
                          obscureText:
                          !_isPasswordVisible,
                          decoration: InputDecoration(
                            hintText: "Password",
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible =
                                  !_isPasswordVisible;
                                });
                              },
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ===========================================
                      // CONFIRM PASSWORD
                      // ===========================================

                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller:
                          confirmPasswordController,
                          obscureText:
                          !_isConfirmPasswordVisible,
                          decoration: InputDecoration(
                            hintText: "Confirm Password",
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible;
                                });
                              },
                              icon: Icon(
                                _isConfirmPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ===========================================
                      // SIGN UP BUTTON
                      // ===========================================

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _signUp,
                          style:
                          ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "SIGN UP",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ===========================================
                      // LOGIN LINK
                      // ===========================================

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text(
                              "Already have an account? ",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const LoginPage(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize:
                              MaterialTapTargetSize
                                  .shrinkWrap,
                            ),
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                color: Colors.pink,
                                fontSize: 16,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}