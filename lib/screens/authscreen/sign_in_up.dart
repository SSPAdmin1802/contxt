import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/screens/authscreen/term_cond.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/auth/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  static const routeName = '/auth-screen';
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool isSignup = true;
  bool resetmail = false;
  String? username;
  String? email;
  String? password;
  bool isloading = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isAnimating = false;
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500), // Increased duration
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.linear, // Changed curve to linear
      ),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.linear, // Changed curve to linear
      ),
    );

    if (!_hasAnimated) {
      _hasAnimated = true;
      startAnimation();
    }
  }

  void startAnimation() {
    if (!_isAnimating) {
      _isAnimating = true;
      _animationController.reset(); // Reset animation controller
      _animationController.forward().then((_) {
        _isAnimating = false;
      });
    }
  }

  void signup() async {
    setState(() {
      isloading = true;
    });
    String res = await ref
        .read(authControllerProvider)
        .signUpUser(context, email!, password!, username!);
    if (res == 'usertaken' || res.contains('Failure')) {
      setState(() {
        isloading = false;
      });
    } else {
      _isAnimating = false;
      _hasAnimated = false;
    }
  }

  void singin() async {
    setState(() {
      isloading = true;
    });
    String signinres =
        await ref.read(authRepositoryProvider).signInUser(email!, password!);
    if (!mounted) return;
    if (signinres.contains('Failure')) {
      // _animationController.reverse().then((_) {
      setState(() {
        isloading = false;
        // isSignup = false;
        // resetmail = true;
      });
      // _animationController.forward();
      // });
      showSnackBar(context: context, content: signinres);
    } else {
      _isAnimating = false;
      _hasAnimated = false;
    }
  }

  void _forgetPassword() async {
    _animationController.reverse().then((_) {
      setState(() {
        resetmail = true;
        isSignup = false;
      });
      _animationController.forward();
    }); // Reset animation controller
  }

  void _resetPassword() async {
    String restrslt =
        await ref.read(authRepositoryProvider).resetPassword(email!);
    if (!mounted) return;
    if (restrslt == 'Success') {
      showSnackBar(context: context, content: 'Password reset email sent');
    } else if (restrslt.contains('failure')) {
      showSnackBar(context: context, content: restrslt);
    }
    _animationController.reverse().then((_) {
      setState(() {
        isloading = false;
        isSignup = false;
        resetmail = false;
      });
      _animationController.forward();
    });
  }

  void _toggleAuthMode() {
    if (isSignup) isloading = false;
    email = null;
    password = null;
    username = null;
    // Reverse animation before switching modes
    _animationController.reverse().then((_) {
      setState(() {
        isSignup = !isSignup;
        resetmail = false;
      });
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final size = MediaQuery.of(context).size;
    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff2c6cbc),
                Color(0xff71c3f7),
                Color(0xfff6f6f6),
              ],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AnimatedOpacity(
                opacity: _isAnimating ? _fadeAnimation.value : 1.0,
                duration: const Duration(milliseconds: 500),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Card(
                    color: const Color(0xffeeeeee),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(13.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                height: 220,
                                width: 220,
                                child: Image.asset(
                                    'assets/images/contxt_logo.png')),
                            const SizedBox(height: 10),
                            // Title
                            Text(
                              resetmail
                                  ? 'Reset password'
                                  : !isSignup
                                      ? 'Login'
                                      : 'Sign Up',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (isSignup && !resetmail)
                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (isSignup && value == null ||
                                      value!.trim().isEmpty) {
                                    return 'Please enter your username';
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  username = value;
                                },
                              ),
                            if (isSignup && !resetmail)
                              const SizedBox(height: 14.0),
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                // Simple email validation
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                    .hasMatch(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                email = value;
                              },
                            ),
                            if (!resetmail) const SizedBox(height: 14.0),
                            if (!resetmail)
                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: 'Password',
                                  border: OutlineInputBorder(),
                                ),
                                obscureText: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  password = value;
                                },
                              ),
                            const SizedBox(height: 10.0),
                            isloading
                                ? const CircularProgressIndicator()
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xfff84b00),
                                            foregroundColor: Colors.white),
                                        onPressed: () {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            _formKey.currentState!.save();
                                            resetmail && !isSignup
                                                ? _resetPassword()
                                                : isSignup && !resetmail
                                                    ? signup()
                                                    : singin();
                                          }
                                        },
                                        child: Text(resetmail
                                            ? 'Reset password'
                                            : isSignup
                                                ? 'Sign Up'
                                                : 'Sign In'),
                                      ),
                                      if (!resetmail)
                                        TextButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xfff84b00),
                                              foregroundColor: Colors.white),
                                          onPressed: _forgetPassword,
                                          child: const Text('Forgot Password?'),
                                        ),
                                    ],
                                  ),
                            if (!isloading)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(isSignup
                                      ? 'Already have account?'
                                      : 'Create new account'),
                                  TextButton(
                                    onPressed: _toggleAuthMode,
                                    //  () => {
                                    //   setState(() {
                                    //     isSignup = !isSignup;
                                    //   })
                                    // },
                                    child: Text(isSignup ? 'Signin' : 'Signup'),
                                  ),
                                ],
                              ),
                            const SizedBox(
                              height: 8,
                            ),
                            if (!resetmail)
                              const Text('By signing up you\'re accepting our'),
                            TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(MaterialPageRoute(
                                    builder: (context) =>
                                        const TermsAndConditionsScreen(),
                                  ));
                                },
                                child: const Text('Terms & Conditions'))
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
    );
  }
}
