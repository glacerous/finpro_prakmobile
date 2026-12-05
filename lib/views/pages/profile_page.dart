import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controllers/steam_controller.dart';
import '../../controllers/vault_controller.dart';
import '../../core/constants/typography.dart';
import '../../core/widgets/valto_mascot.dart';
import '../../models/user.dart';
import '../../routes/app_routes.dart';

class ProfilePage extends StatelessWidget {
  final String nama;

  ProfilePage({super.key, required this.nama});

  final SteamController steamController = Get.find<SteamController>();
  final VaultController vaultController = Get.find<VaultController>();

  static Future<void> _logout() async {
    HapticFeedback.mediumImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loginData', false);
    Get.offAllNamed(AppRoutes.login);
  }

  static void showLogoutSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFFFFFF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Confirm Sign Out',
                style: VaultTypography.sectionTitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Akhiri sesi autentikasi lokal dan kunci brankas VAULTED?',
                style: VaultTypography.cardSub.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEBE8E0)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _logout();
                      },
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: const Text('Sign Out'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Color(0xFF73716A)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: VaultTypography.cardLabel),
          ),
          Text(
            value,
            style: VaultTypography.mono(fontSize: 12, color: Color(0xFF73716A)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // warna background halaman profile
      backgroundColor: Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFAF9F6),
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Profile',
          style: VaultTypography.sans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: Color(0xFF141413),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // 1. Hero Avatar with Gold Ring
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF4F3EE),
                  border: Border.all(color: Color(0xFFC0A85C), width: 2.5),
                ),
                alignment: Alignment.center,
                child: const ValtoMascot(size: 58, mood: ValtoMood.happy),
              ),
              const SizedBox(height: 14),

              // 2. Name, Handle & Session Pill
              Text(
                nama,
                style: VaultTypography.sans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF141413),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '@${user1.username}',
                style: VaultTypography.mono(fontSize: 13, color: Color(0xFF73716A)),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('VERIFIED MEMBER', style: VaultTypography.badgeLabel),
              ),
              const SizedBox(height: 28),

              // 3. Account & Vault Information Card
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ACCOUNT INFORMATION',
                  style: VaultTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF73716A),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Color(0xFFEBE8E0)),
                ),
                child: Column(
                  children: [
                    _infoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Username',
                      value: '@${user1.username}',
                    ),
                    const Divider(height: 1, color: Color(0xFFEBE8E0)),
                    _infoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Wilayah Layanan',
                      value: 'Yogyakarta, ID',
                    ),
                    const Divider(height: 1, color: Color(0xFFEBE8E0)),
                    Obx(
                      () => _infoRow(
                        icon: Icons.lock_outline_rounded,
                        label: 'Warranty Vault',
                        value: '${vaultController.items.length} perangkat',
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFEBE8E0)),
                    Obx(
                      () => _infoRow(
                        icon: Icons.sports_esports_outlined,
                        label: 'Steam Vault',
                        value: '${steamController.assets.length} items',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 4. Logout CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showLogoutSheet(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Lock & Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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
