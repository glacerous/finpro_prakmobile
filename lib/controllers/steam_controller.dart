import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/steam_asset.dart';
import '../services/steam_market_service.dart';

class SteamController extends GetxController {
  static const String _steamIdKey = 'vaulted_steam_id';
  static const String _defaultSteamId = '76561199089584380';

  // variabel reaktif (.obs) yang otomatis mengupdate ui obx saat nilainya berubah
  final RxList<SteamAsset> assets = <SteamAsset>[].obs;
  final RxString steamId = ''.obs;
  final RxBool isRefreshing = false.obs;
  final RxString syncStatus = 'Synced'.obs;

  // jalankan inisialisasi steam otomatis saat controller pertama kali dibuat
  @override
  void onInit() {
    super.onInit();
    _initSteam();
  }

  // muat steam id tersimpan dari sharedpreferences lalu langsung sinkronisasi
  Future<void> _initSteam() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_steamIdKey);
    final targetId =
        (saved != null && saved.isNotEmpty) ? saved : _defaultSteamId;
    await syncAccount(targetId);
  }

  // hitung total harga seluruh item steam dalam satuan usd
  double get totalSteamValue =>
      assets.fold(0.0, (sum, item) => sum + item.priceUsd);

  // simpan steam id ke local storage lalu ambil inventory dan harga secara bersamaan
  Future<void> syncAccount(String newSteamId) async {
    final cleanId = newSteamId.trim();
    if (cleanId.isEmpty) return;

    isRefreshing.value = true;
    steamId.value = cleanId;
    syncStatus.value = 'Syncing CS2 inventory...';
    // simpan steam id baru ke sharedpreferences agar tetap ada saat app dibuka lagi
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_steamIdKey, cleanId);

    // jalankan request inventory steam dan harga csfloat secara paralel agar lebih cepat
    final results = await Future.wait([
      SteamMarketService.fetchSteamInventory(cleanId),
      SteamMarketService.fetchBulkCs2Prices(),
    ]);
    final fetched = results[0] as List<SteamAsset>;
    final priceMap = results[1] as Map<String, double>;

    if (fetched.isNotEmpty) {
      // cocokkan tiap item yang bisa dijual dengan harga usd dari csfloat
      final priced = fetched.map((item) {
        if (!item.marketable) return item;
        final usd = priceMap[item.marketHashName];
        return usd != null ? item.copyWith(priceUsd: usd) : item;
      }).toList();
      // perbarui list reaktif sehingga widget obx di layar langsung ter-render ulang
      assets.assignAll(priced);
      syncStatus.value = 'Live CS2 Sync (${priced.length} items)';
    } else {
      // pakai data cadangan jika akun private atau request gagal
      assets.assignAll(initialSteamAssets);
      syncStatus.value = 'Fallback Cache (Web CORS / Private)';
    }

    isRefreshing.value = false;
  }
}
