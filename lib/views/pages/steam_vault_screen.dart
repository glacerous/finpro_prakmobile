import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/steam_controller.dart';
import '../../controllers/vault_controller.dart';
import '../../core/constants/typography.dart';
import '../../core/widgets/vault_back_button.dart';

class SteamVaultScreen extends StatelessWidget {
  SteamVaultScreen({super.key});

  // ambil instance controller yang sudah didaftarkan oleh RootBinding
  final SteamController steamController = Get.find<SteamController>();
  final VaultController vaultController = Get.find<VaultController>();

  // tampilkan bottom sheet untuk mengganti dan menyinkronkan steam id baru
  void _showSteamIdSheet(BuildContext context) {
    final ctrl = TextEditingController(text: steamController.steamId.value);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Color(0xFFFFFFFF),
      
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Connect Steam Account', style: VaultTypography.sectionTitle),
            const SizedBox(height: 6),
            Text(
              'Masukkan SteamID64 publik kamu untuk sinkronisasi inventaris CS2 & Steam.',
              style: VaultTypography.cardSub,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'SteamID64 (17 digit)',
                hintText: '76561199089584380',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                // panggil syncAccount dengan steam id baru dari textfield
                steamController.syncAccount(ctrl.text);
              },
              icon: const Icon(Icons.sync_rounded),
              label: const Text('Sync Steam Inventory'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF141413),
                foregroundColor: Color(0xFFFFFFFF),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // warna background halaman steam vault
      backgroundColor: Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFAF9F6),
        elevation: 0,
        leading: const VaultBackButton(),
        title: Text('Steam & Gaming Vault', style: VaultTypography.sectionTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.link_rounded, color: Color(0xFF141413)),
            tooltip: 'Ganti SteamID64',
            onPressed: () => _showSteamIdSheet(context),
          ),
          Obx(
            () => IconButton(
              icon: steamController.isRefreshing.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFC0A85C),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, color: Color(0xFF141413)),
              onPressed: steamController.isRefreshing.value
                  ? null
                  : () => steamController.syncAccount(steamController.steamId.value),
            ),
          ),
        ],
      ),
      // obx otomatis membangun ulang bagian ini saat state di steamController berubah
      body: Obx(
        () => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF141413),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'STEAM ID · ${steamController.steamId.value}',
                          style: VaultTypography.mono(
                            fontSize: 10,
                            letterSpacing: 1.1,
                            color: Color(0xFFC0A85C),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showSteamIdSheet(context),
                          child: Text(
                            'GANTI ID',
                            style: VaultTypography.mono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      vaultController.formatAmount(steamController.totalSteamValue),
                      style: VaultTypography.mono(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      steamController.syncStatus.value,
                      style: VaultTypography.sans(fontSize: 11, color: Color(0xFFA6A49B)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              // listview.builder merender kartu item steam sesuoai jumlah data di controller
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: steamController.assets.length,
                itemBuilder: (context, index) {
                  final item = steamController.assets[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // warna card item steam
                      color: Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Color(0xFFEBE8E0)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          vaultController.formatAmount(item.priceUsd),
                          style: VaultTypography.mono(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: VaultTypography.cardLabel),
                              Text(item.category, style: VaultTypography.cardSub),
                            ],
                          ),
                        ),
                        // konversi harga usd item ke mata uang aktif lewat vaultController
                        Container(
                          
                          
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Color(0xFFF4F3EE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          // tampilkan gambar item dari internet dengan ikon fallback jika gagal muat
                          
                          child: Image.network(
                            item.imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.sports_esports_rounded,
                              color: Color(0xFFC0A85C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
