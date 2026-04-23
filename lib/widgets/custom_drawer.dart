import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class CustomDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const CustomDrawer({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;

    return Drawer(
      backgroundColor: const Color(0xFF091328), // surface-container-low
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header Profile Section
          _buildHeader(user),

          // Navigation List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildGroupHeader("UTAMA"),
                _buildNavItem(
                  context,
                  index: 0,
                  icon: Icons.dashboard_rounded,
                  label: "Pusat Kendali",
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.schedule_rounded,
                  label: "Jadwal Shift",
                ),
                const SizedBox(height: 16),
                _buildGroupHeader("OPERASIONAL"),
                _buildNavItem(
                  context,
                  index: 1,
                  icon: Icons.point_of_sale_rounded,
                  label: "Kasir (POS)",
                ),
                _buildNavItem(
                  context,
                  index: 2,
                  icon: Icons.desktop_windows_rounded,
                  label: "Billing Monitor",
                ),
                _buildNavItem(
                  context,
                  index: 3,
                  icon: Icons.inventory_2_rounded,
                  label: "Persediaan",
                ),
                const SizedBox(height: 16),
                _buildGroupHeader("BISNIS"),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.group_rounded,
                  label: "Pelanggan (CRM)",
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.local_shipping_rounded,
                  label: "Pemasok",
                ),
                const SizedBox(height: 16),
                _buildGroupHeader("KEUANGAN"),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.account_balance_wallet_rounded,
                  label: "Keuangan",
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.receipt_long_rounded,
                  label: "Laporan Operasional",
                ),
                const SizedBox(height: 16),
                _buildGroupHeader("SDM"),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.badge_rounded,
                  label: "Manajemen SDM",
                ),
                const SizedBox(height: 16),
                _buildGroupHeader("SISTEM"),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.notifications_active_rounded,
                  label: "Peringatan",
                  hasNotification: true,
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.support_agent_rounded,
                  label: "Tiket",
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.campaign_rounded,
                  label: "Pengumuman",
                ),
                _buildNavItem(
                  context,
                  index: -1,
                  icon: Icons.settings_rounded,
                  label: "Pengaturan",
                ),
              ],
            ),
          ),

          // Footer Section
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader(user) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.surfaceContainerHighest.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.surfaceContainerHighest,
              border: Border.all(
                color: AppTheme.primary.withOpacity(0.2),
              ),
            ),
            clipBehavior: Clip.hardEdge,
            child: user.avatarUrl.isNotEmpty
                ? Image.network(
                    user.avatarUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.person,
                      color: AppTheme.outline,
                    ),
                  )
                : const Icon(Icons.person, color: AppTheme.outline),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: AppTheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.role.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppTheme.onSurfaceVariant.withOpacity(0.5),
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    bool hasNotification = false,
  }) {
    final bool isActive = currentIndex == index;
    final bool isEnabled = index != -1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: isEnabled
            ? () {
                onItemSelected(index);
                Navigator.pop(context); // Close drawer
              }
            : null,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.surfaceBright.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isActive
                ? Border(
                    left: BorderSide(color: AppTheme.primary, width: 3),
                  )
                : null,
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isActive
                        ? AppTheme.primary
                        : isEnabled
                            ? AppTheme.onSurfaceVariant
                            : AppTheme.onSurfaceVariant.withOpacity(0.3),
                  ),
                  if (hasNotification)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppTheme.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF091328), width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive
                        ? AppTheme.primary
                        : isEnabled
                            ? AppTheme.onSurfaceVariant
                            : AppTheme.onSurfaceVariant.withOpacity(0.3),
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (!isEnabled)
                Text(
                  "SOON",
                  style: TextStyle(
                    color: AppTheme.onSurfaceVariant.withOpacity(0.2),
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppTheme.surfaceContainerHighest.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error.withOpacity(0.1),
              foregroundColor: AppTheme.error,
              elevation: 0,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, size: 20),
                SizedBox(width: 12),
                Text(
                  "Logout System",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "v2.4.0-build.82",
                style: TextStyle(
                  color: AppTheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "NEXUS CORE",
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
