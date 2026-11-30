import 'dart:typed_data';

import 'package:ap_common_flutter_core/ap_common_flutter_core.dart';
import 'package:ap_common_flutter_ui/src/scaffold/ap_app_shell.dart';
import 'package:ap_common_flutter_ui/src/theme/liquid_glass_theme.dart';
import 'package:ap_common_flutter_ui/src/widgets/liquid_glass_surface.dart';
import 'package:ap_common_flutter_ui/src/widgets/page_content_widgets.dart';
import 'package:flutter/material.dart';

/// Account actions and profile summary for apps using the shared AP UI.
class AccountSheet extends StatelessWidget {
  const AccountSheet({
    super.key,
    required this.title,
    required this.viewProfileHint,
    required this.userInfo,
    required this.displayPicture,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onOpenAbout,
    required this.onLogout,
  });

  final String title;
  final String viewProfileHint;
  final UserInfo? userInfo;
  final bool displayPicture;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAbout;
  final VoidCallback onLogout;

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String viewProfileHint,
    required UserInfo? userInfo,
    required bool displayPicture,
    required VoidCallback onOpenProfile,
    required VoidCallback onOpenSettings,
    required VoidCallback onOpenAbout,
    required VoidCallback onLogout,
  }) {
    final bool usesLiquidGlass = ApAppShell.usesLiquidGlass(context);
    const BorderRadius borderRadius = BorderRadius.vertical(
      top: Radius.circular(28),
    );
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      elevation: 0,
      backgroundColor: usesLiquidGlass
          ? Colors.transparent
          : Theme.of(context).colorScheme.surface,
      // The glass blurs the barrier along with the page beneath it.
      barrierColor: usesLiquidGlass && !MediaQuery.highContrastOf(context)
          ? Colors.black12
          : null,
      constraints: const BoxConstraints(maxWidth: 540),
      shape: const RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: usesLiquidGlass ? Clip.none : Clip.antiAlias,
      builder: (BuildContext sheetContext) {
        final Widget sheet = AccountSheet(
          title: title,
          viewProfileHint: viewProfileHint,
          userInfo: userInfo,
          displayPicture: displayPicture,
          onOpenProfile: () {
            Navigator.of(sheetContext).pop();
            onOpenProfile();
          },
          onOpenSettings: () {
            Navigator.of(sheetContext).pop();
            onOpenSettings();
          },
          onOpenAbout: () {
            Navigator.of(sheetContext).pop();
            onOpenAbout();
          },
          onLogout: () {
            Navigator.of(sheetContext).pop();
            onLogout();
          },
        );
        if (!usesLiquidGlass) return sheet;

        return LiquidGlassSurface(
          borderRadius: borderRadius,
          showShadow: false,
          child: Material(type: MaterialType.transparency, child: sheet),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final LiquidGlassTheme glass = LiquidGlassTheme.of(context);
    final Color onSurface = theme.colorScheme.onSurface;
    final String? rawName = userInfo?.name;
    final String name =
        (rawName != null && rawName.isNotEmpty) ? rawName : context.ap.userInfo;
    final String id = userInfo?.id ?? '';
    final String dept = userInfo?.department ?? '';
    final String idAndDept = <String>[
      if (id.isNotEmpty) id,
      if (dept.isNotEmpty) dept,
    ].join(' · ');

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: onSurface.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      ApIcon.cancel,
                      color: onSurface.withValues(alpha: 0.65),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: glass.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: glass.subtleBorderColor),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onOpenProfile,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: <Widget>[
                          _buildProfileAvatar(theme),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: onSurface,
                                  ),
                                ),
                                if (idAndDept.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    idAndDept,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: onSurface.withValues(
                                        alpha: 0.64,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  viewProfileHint,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            ApIcon.chevronRight,
                            color: onSurface.withValues(alpha: 0.38),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppleGroupedSection(
              children: <Widget>[
                AppleGroupedTile(
                  icon: ApIcon.settings,
                  title: context.ap.settings,
                  onTap: onOpenSettings,
                ),
                AppleGroupedTile(
                  icon: ApIcon.face,
                  title: context.ap.about,
                  onTap: onOpenAbout,
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppleGroupedSection(
              children: <Widget>[
                AppleGroupedTile(
                  icon: ApIcon.powerSettingsNew,
                  iconColor: theme.colorScheme.error,
                  title: context.ap.logout,
                  titleColor: theme.colorScheme.error,
                  trailing: const SizedBox.shrink(),
                  onTap: onLogout,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(ThemeData theme) {
    final Uint8List? bytes = displayPicture ? userInfo?.pictureBytes : null;
    final String trimmed = userInfo?.name?.trim() ?? '';
    final String? initial =
        trimmed.isNotEmpty ? trimmed.characters.first : null;

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.colorScheme.primary,
            theme.colorScheme.primary.withValues(alpha: 0.68),
          ],
        ),
      ),
      child: ClipOval(
        child: (bytes != null && bytes.isNotEmpty)
            ? Image.memory(
                bytes,
                fit: BoxFit.cover,
              )
            : Center(
                child: initial != null
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        ApIcon.person,
                        size: 28,
                        color: Colors.white,
                      ),
              ),
      ),
    );
  }
}
