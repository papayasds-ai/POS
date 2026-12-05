import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/ota_service.dart';
import '../providers/app_providers.dart';

// OTA Update Check Provider
final otaServiceProvider = Provider<OtaService>((ref) => OtaService());

final otaUpdateCheckProvider = FutureProvider<OtaUpdateResult>((ref) async {
  final otaService = ref.watch(otaServiceProvider);
  final result = await otaService.checkForUpdates();
  otaService.dispose();
  return result;
});

class OtaUpdateScreen extends ConsumerWidget {
  const OtaUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otaCheckAsync = ref.watch(otaUpdateCheckProvider);

    return Scaffold(
      body: otaCheckAsync.when(
        data: (result) {
          if (!result.hasUpdate) {
            return _buildNoUpdateScreen(context, result.message);
          }
          return _buildUpdateAvailableScreen(context, ref, result);
        },
        loading: () => _buildLoadingScreen(context),
        error: (e, _) => _buildErrorScreen(context, e.toString()),
      ),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: theme.colorScheme.primary),
            SizedBox(height: 16.h),
            Text(
              'Checking for updates...',
              style: GoogleFonts.inter(fontSize: 16.sp, color: theme.colorScheme.onSurface.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoUpdateScreen(BuildContext context, String? message) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64.w, color: Colors.green),
            SizedBox(height: 16.h),
            Text(
              'Up to Date',
              style: GoogleFonts.inter(fontSize: 24.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8.h),
            Text(
              message ?? 'You are running the latest version.',
              style: GoogleFonts.inter(fontSize: 14.sp, color: theme.colorScheme.onSurface.withOpacity(0.6)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: GoogleFonts.inter()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String error) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.w, color: theme.colorScheme.error),
            SizedBox(height: 16.h),
            Text(
              'Update Check Failed',
              style: GoogleFonts.inter(fontSize: 24.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                error,
                style: GoogleFonts.inter(fontSize: 14.sp, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close', style: GoogleFonts.inter()),
                ),
                SizedBox(width: 16.w),
                ElevatedButton(
                  onPressed: () => ref.invalidate(otaUpdateCheckProvider),
                  child: Text('Retry', style: GoogleFonts.inter()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpdateAvailableScreen(BuildContext context, WidgetRef ref, OtaUpdateResult result) {
    final theme = Theme.of(context);
    final info = result.platformInfo!;
    final isMandatory = result.isMandatory;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.1),
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              children: [
                // Update icon
                Container(
                  width: 100.w,
                  height: 100.w,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.system_update_alt,
                    size: 50.w,
                    color: theme.colorScheme.onPrimary,
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                SizedBox(height: 24.h),

                // Title
                Text(
                  isMandatory ? 'Mandatory Update Required' : 'Update Available',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),

                SizedBox(height: 8.h),

                // Version info
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildVersionBadge(context, 'Current', result.currentVersion!, theme.colorScheme.outline),
                    SizedBox(width: 16.w),
                    Icon(Icons.arrow_forward, color: theme.colorScheme.primary),
                    SizedBox(width: 16.w),
                    _buildVersionBadge(context, 'New', result.newVersion!, theme.colorScheme.primary),
                  ],
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),

                SizedBox(height: 32.h),

                // Changelog
                if (result.manifest?.changelog.isNotEmpty == true) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What\'s New',
                          style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          result.manifest!.changelog,
                          style: GoogleFonts.inter(fontSize: 14.sp, height: 1.5),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                  SizedBox(height: 24.h),
                ],

                // Mandatory warning
                if (isMandatory) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: theme.colorScheme.error),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error, size: 24.w),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'This update is mandatory. You must update to continue using the app.',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().shake().fadeIn(delay: 500.ms),
                  SizedBox(height: 24.h),
                ],

                const Spacer(),

                // Action buttons
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.download, size: 24.w),
                        label: Text(
                          'Download & Install ${info.filename}',
                          style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                        ),
                        onPressed: () => _handleUpdate(context, ref, info),
                      ),
                    ),
                    if (!isMandatory) ...[
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: double.infinity,
                        height: 56.h,
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.skip_next, size: 24.w),
                          label: Text(
                            'Skip This Version',
                            style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface.withOpacity(0.7),
                            side: BorderSide(color: theme.colorScheme.outline),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                          ),
                          onPressed: () => _handleSkip(context, ref, result.newVersion!),
                        ),
                      ),
                    ],
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Remind Me Later',
                        style: GoogleFonts.inter(fontSize: 14.sp, color: theme.colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVersionBadge(BuildContext context, String label, String version, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12.sp, color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ),
        SizedBox(height: 4.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color),
          ),
          child: Text(
            version,
            style: GoogleFonts.robotoMono(fontSize: 14.sp, fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    );
  }

  Future<void> _handleUpdate(BuildContext context, WidgetRef ref, OtaPlatformUpdateInfo info) async {
    final otaService = ref.read(otaServiceProvider);

    // Show progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text('Opening download...', style: GoogleFonts.inter()),
            SizedBox(height: 8.h),
            Text(info.installInstructions,
              style: GoogleFonts.inter(fontSize: 12.sp, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    await otaService.launchUpdate(info);
    otaService.dispose();

    if (!context.mounted) return;
    Navigator.pop(context); // Close progress dialog

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Download started. ${info.installInstructions}', style: GoogleFonts.inter()),
        duration: Duration(seconds: 5),
      ),
    );
  }

  Future<void> _handleSkip(BuildContext context, WidgetRef ref, String version) async {
    final otaService = ref.read(otaServiceProvider);
    await otaService.skipVersion(version);
    otaService.dispose();

    if (!context.mounted) return;
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Version $version skipped. You won\'t be notified again.', style: GoogleFonts.inter()),
      ),
    );
  }
}

// Auto-update check widget (can be added to app startup)
class AutoUpdateChecker extends ConsumerStatefulWidget {
  final Widget child;
  final Duration checkInterval;

  const AutoUpdateChecker({
    super.key,
    required this.child,
    this.checkInterval = const Duration(hours: 4),
  });

  @override
  ConsumerState<AutoUpdateChecker> createState() => _AutoUpdateCheckerState();
}

class _AutoUpdateCheckerState extends ConsumerState<AutoUpdateChecker> {
  @override
  void initState() {
    super.initState();
    _scheduleCheck();
  }

  void _scheduleCheck() {
    Future.delayed(widget.checkInterval, () {
      if (mounted) {
        _checkAndShowUpdate();
        _scheduleCheck();
      }
    });
  }

  Future<void> _checkAndShowUpdate() async {
    final otaService = ref.read(otaServiceProvider);
    final result = await otaService.checkForUpdates();
    otaService.dispose();

    if (!mounted) return;

    if (result.hasUpdate && result.isMandatory) {
      // Force show mandatory update
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OtaUpdateScreen()),
      );
    } else if (result.hasUpdate && !result.isMandatory) {
      // Show non-intrusive banner
      _showUpdateBanner(result);
    }
  }

  void _showUpdateBanner(OtaUpdateResult result) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Update ${result.newVersion} available!', style: GoogleFonts.inter()),
        action: SnackBarAction(
          label: 'Update',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OtaUpdateScreen()),
          ),
        ),
        duration: Duration(seconds: 10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}