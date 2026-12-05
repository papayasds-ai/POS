import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common_widgets.dart';
import 'pos_home_screen.dart';
import 'kds_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _pinController = TextEditingController();
  String _errorMessage = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _errorMessage = 'Please enter a valid PIN (4-6 digits)');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final dbService = ref.read(databaseServiceProvider);
      final user = await dbService.getUserByPin(pin);

      if (user != null) {
        await dbService.updateLastLogin(user.id);
        ref.read(currentUserProvider.notifier).state = user;

        if (!mounted) return;

        // Navigate based on role
        if (user.role == UserRole.chef) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const KdsScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const PosHomeScreen()),
          );
        }
      } else {
        setState(() => _errorMessage = 'Invalid PIN. Please try again.');
      }
    } catch (e) {
      setState(() => _errorMessage = 'Login failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _addDigit(String digit) {
    if (_pinController.text.length < 6) {
      _pinController.text += digit;
      setState(() {});
    }
  }

  void _removeDigit() {
    if (_pinController.text.isNotEmpty) {
      _pinController.text = _pinController.text.substring(0, _pinController.text.length - 1);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: settings.when(
        data: (settingsData) {
          final restaurantName = settingsData['restaurant_name'] ?? 'Restaurant POS';
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo/Icon
                      Container(
                        width: 120.w,
                        height: 120.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.restaurant_menu,
                          size: 60.w,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                      SizedBox(height: 24.h),

                      // Restaurant Name
                      Text(
                        restaurantName,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),

                      SizedBox(height: 8.h),

                      Text(
                        'Staff Login',
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),

                      SizedBox(height: 40.h),

                      // PIN Display
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 20.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(6, (index) {
                            return Container(
                              width: 40.w,
                              height: 40.w,
                              margin: EdgeInsets.symmetric(horizontal: 8.w),
                              decoration: BoxDecoration(
                                color: index < _pinController.text.length
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: index < _pinController.text.length
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.white.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: index < _pinController.text.length
                                  ? Center(
                                      child: Text(
                                        '●',
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                            );
                          }),
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),

                      if (_errorMessage.isNotEmpty) ...[
                        SizedBox(height: 16.h),
                        Text(
                          _errorMessage,
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            color: Colors.redAccent[100],
                          ),
                          textAlign: TextAlign.center,
                        ).animate().shake().fadeIn(),
                      ],

                      SizedBox(height: 32.h),

                      // Number Pad
                      Column(
                        children: [
                          [1, 2, 3],
                          [4, 5, 6],
                          [7, 8, 9],
                          ['backspace', 0, 'enter'],
                        ].map((row) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: row.map((key) {
                                return _buildKey(key);
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),

                      SizedBox(height: 32.h),

                      // Quick Login Buttons (for demo)
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 12.h,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildQuickLogin('Admin', '1234', UserRole.admin),
                          _buildQuickLogin('Waiter', '1111', UserRole.waiter),
                          _buildQuickLogin('Cashier', '2222', UserRole.cashier),
                          _buildQuickLogin('Chef', '3333', UserRole.chef),
                        ],
                      ).animate().fadeIn(delay: 600.ms),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading settings: $e')),
      ),
    );
  }

  Widget _buildKey(dynamic key) {
    final isBackspace = key == 'backspace';
    final isEnter = key == 'enter';

    return Padding(
      padding: EdgeInsets.all(8.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading
              ? null
              : () {
                  if (isBackspace) {
                    _removeDigit();
                  } else if (isEnter) {
                    _handleLogin();
                  } else {
                    _addDigit(key.toString());
                  }
                },
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: isEnter
                  ? Theme.of(context).colorScheme.secondary
                  : Colors.white.withOpacity(isBackspace ? 0.15 : 0.2),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Center(
              child: isBackspace
                  ? Icon(Icons.backspace, size: 32.w, color: Colors.white)
                  : isEnter
                      ? Icon(Icons.login, size: 32.w, color: Colors.white)
                      : Text(
                          key.toString(),
                          style: GoogleFonts.inter(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickLogin(String label, String pin, UserRole role) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isLoading
            ? null
            : () {
                _pinController.text = pin;
                _handleLogin();
              },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Text(
            '$label ($pin)',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ),
      ),
    );
  }
}