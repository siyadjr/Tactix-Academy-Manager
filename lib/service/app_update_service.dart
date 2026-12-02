import 'package:flutter/material.dart';
import 'package:new_version_plus/model/version_status.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:tactix_academy_manager/Core/Theme/app_colours.dart';
import 'package:tactix_academy_manager/Core/Theme/button_style.dart';
import 'package:url_launcher/url_launcher.dart';

/// Checks the Play Store / App Store for a newer release via [NewVersionPlus]
/// and blocks app entry with a non-dismissible dialog when an update exists.
class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService _instance = AppUpdateService._();

  factory AppUpdateService() => _instance;

  static const String _storeId = 'com.tactixacademy.manager';

  final NewVersionPlus _newVersion = NewVersionPlus(
    androidId: _storeId,
    iOSId: _storeId,
  );

  bool _isChecking = false;
  bool _isDialogVisible = false;

  /// Checks whether a newer store version is available and shows a force-update dialog.
  ///
  /// Returns `true` when an update is available and the dialog is shown (or already
  /// open), allowing startup flows to halt navigation into the app.
  Future<bool> checkAndShowForceUpdate(BuildContext context) async {
    if (_isDialogVisible) {
      debugPrint('[AppUpdateService] Force update dialog is already visible.');
      return true;
    }
    if (_isChecking) {
      debugPrint('[AppUpdateService] Update check already in progress, skipping.');
      return false;
    }

    _isChecking = true;
    debugPrint(
        '[AppUpdateService] Checking store for updates (storeId: $_storeId)...');
    try {
      final VersionStatus? status = await _newVersion
          .getVersionStatus()
          .timeout(const Duration(seconds: 6));

      if (status == null) {
        debugPrint(
            '[AppUpdateService] Store version status returned null (app may not be published or store lookup failed).');
        return false;
      }

      debugPrint(
        '[AppUpdateService] Version status -> local: ${status.localVersion}, '
        'store: ${status.storeVersion} (original: ${status.originalStoreVersion}), '
        'canUpdate: ${status.canUpdate}, storeLink: ${status.appStoreLink}',
      );

      if (status.canUpdate) {
        if (!context.mounted) {
          debugPrint(
              '[AppUpdateService] Update available, but context is not mounted.');
          return false;
        }

        _isDialogVisible = true;
        debugPrint(
            '[AppUpdateService] Showing force update dialog (${status.localVersion} -> ${status.storeVersion}).');

        showDialog<void>(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black.withValues(alpha: 0.78),
          builder: (_) => _ForceUpdateDialog(
            status: status,
            onUpdatePressed: () async {
              debugPrint(
                  '[AppUpdateService] Launching store link: ${status.appStoreLink}');
              await _newVersion.launchAppStore(
                status.appStoreLink,
                launchMode: LaunchMode.externalApplication,
              );
            },
          ),
        );
        return true;
      }

      debugPrint('[AppUpdateService] App is up to date.');
    } catch (e, stackTrace) {
      debugPrint('[AppUpdateService] Force update check failed: $e');
      debugPrint('$stackTrace');
    } finally {
      _isChecking = false;
      debugPrint('[AppUpdateService] Update check finished.');
    }

    return false;
  }
}

class _ForceUpdateDialog extends StatefulWidget {
  const _ForceUpdateDialog({
    required this.status,
    required this.onUpdatePressed,
  });

  final VersionStatus status;
  final Future<void> Function() onUpdatePressed;

  @override
  State<_ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<_ForceUpdateDialog> {
  bool _isLaunching = false;
  String? _errorMessage;

  Future<void> _handleUpdate() async {
    if (_isLaunching) return;
    setState(() {
      _isLaunching = true;
      _errorMessage = null;
    });

    try {
      await widget.onUpdatePressed();
    } catch (e) {
      debugPrint('[AppUpdateService] Failed to open store link: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to open the app store. Please update manually.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLaunching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final releaseNotes = widget.status.releaseNotes?.trim();

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0E153A),
                backGroundColor,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: mainTextColour.withValues(alpha: 0.65),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: mainTextColour.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      mainTextColour,
                      Color(0xFF8E44EC),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: mainTextColour.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.system_update_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Update Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'v${widget.status.localVersion}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: Color(0xFFB388FF),
                      ),
                    ),
                    Text(
                      'v${widget.status.storeVersion}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'A newer version of Tactix Academy Manager is available. Please update to continue using the app.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
              if (releaseNotes != null && releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 110),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      releaseNotes,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12.5,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLaunching ? null : _handleUpdate,
                  style: elevatedButtonStyle,
                  icon: _isLaunching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.download_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                  label: Text(
                    _isLaunching ? 'Opening Store...' : 'Update Now',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
