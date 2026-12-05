import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/steam_asset.dart';

class SteamMarketService {
  // simpan cache harga di memori supaya tidak fetch ulang selama app jalan
  static final Map<String, double> _priceCache = {};

  // ambil semua harga item cs2 sekaligus dari csfloat agar bebas rate limit steam
  static Future<Map<String, double>> fetchBulkCs2Prices() async {
    if (_priceCache.isNotEmpty) return _priceCache;
    try {
      // request http get ke endpoint daftar harga csfloat dengan batas waktu 8 detik
      final res = await http
          .get(Uri.parse('https://csfloat.com/api/v1/listings/price-list'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        // ubah string json response menjadi list dynamic
        final list = jsonDecode(res.body) as List;
        for (final entry in list) {
          final name = entry['market_hash_name']?.toString();
          final cents = entry['min_price'];
          if (name != null && cents is num) {
            // bagi 100 karena harga dari csfloat memakai satuan sen usd
            _priceCache[name] = cents / 100.0;
          }
        }
      }
    } catch (e) {
      debugPrint('Bulk price fetch notice: $e');
    }
    return _priceCache;
  }

  // ambil daftar item inventory cs2 milik user dari api resmi steam
  static Future<List<SteamAsset>> fetchSteamInventory(String steamId) async {
    final url =
        'https://steamcommunity.com/inventory/$steamId/730/2?l=english&count=200';
    try {
      // kirim request get ke steam untuk maksimal 200 item cs2
      final res =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];

      // decode json response menjadi map agar field assets dan descriptions bisa dibaca
      final data = jsonDecode(res.body);
      final assets = data['assets'] as List?;
      final descriptions = data['descriptions'] as List?;
      if (assets == null || descriptions == null || assets.isEmpty) return [];

      // index descriptions berdasarkan classid_instanceid agar pencocokan nama dan gambar cepat
      final descMap = <String, Map<String, dynamic>>{};
      for (final d in descriptions) {
        final key = '${d['classid']}_${d['instanceid']}';
        descMap[key] = Map<String, dynamic>.from(d as Map);
      }

      // gabungkan tiap item di assets dengan detailnya di descMap menjadi objek SteamAsset
      final imported = <SteamAsset>[];
      for (final a in assets) {
        final key = '${a['classid']}_${a['instanceid']}';
        final desc = descMap[key];
        if (desc == null) continue;

        final name = desc['name']?.toString() ?? 'Steam Item';
        final type = desc['type']?.toString() ?? 'Steam Asset';
        final hash = desc['market_hash_name']?.toString() ?? name;
        final icon = (desc['icon_url_large'] ?? desc['icon_url'])?.toString();
        // susun url gambar lengkap memakai cdn steamstatic dari kode icon_url
        final imageUrl = (icon != null && icon.isNotEmpty)
            ? 'https://community.steamstatic.com/economy/image/$icon'
            : 'https://community.cloudflare.steamstatic.com/public/images/apps/730/default.png';

        imported.add(
          SteamAsset(
            name: name,
            category: 'Steam / $type',
            marketHashName: hash,
            imageUrl: imageUrl,
            priceUsd: 0.0,
            appId: 730,
            marketable: desc['marketable'] == 1,
          ),
        );
      }
      return imported;
    } catch (e) {
      debugPrint('Steam inventory fetch notice ($url): $e');
      return [];
    }
  }
}
