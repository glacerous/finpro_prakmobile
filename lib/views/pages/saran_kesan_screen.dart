import 'package:flutter/material.dart';
import '../../core/constants/typography.dart';

class SaranKesanScreen extends StatelessWidget {
  const SaranKesanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // warna background halaman saran & kesan
      backgroundColor: Color(0xFFFAF9F6),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'VAULTED',
                    style: VaultTypography.mono(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: Color(0xFF141413),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFFEBE8E0)),
                    ),
                    child: Text(
                      'PAM 2026',
                      style: VaultTypography.mono(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC0A85C),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Saran & Kesan',
                style: VaultTypography.sans(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: Color(0xFF141413),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Refleksi pembelajaran mata kuliah Pemrograman Aplikasi Mobile.',
                style: VaultTypography.sans(fontSize: 13, color: Color(0xFF73716A)),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Color(0xFFEBE8E0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '01',
                          style: VaultTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFC0A85C),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '/',
                          style: VaultTypography.mono(
                            fontSize: 12,
                            color: Color(0xFFEBE8E0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'KESAN PEMBELAJARAN',
                          style: VaultTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: Color(0xFF141413),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Jujur, awalnya kami mengira membuat aplikasi mobile itu mudah kek cuman 6 hari selesai. Tetapi kenyataannya yaitu sangat ribet dan susah selain itu juga kami banyak sekali mendapatkan kendala dan kesusahan membagi waktu tapi justru dari situ kami paham kenapa sebuah fitur bisa jalan atau tidak. Rasanya terharu dan bangga sih ketika aplikasi kami yaitu "Vaulted" akhirnya bisa selesai dan bisa dipakai di hp sendiri, dan itu jadi pengalaman yang paling berkesan buat kami.',
                      style: VaultTypography.sans(
                        fontSize: 13,
                        height: 1.6,
                        color: Color(0xFF52504B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Color(0xFFEBE8E0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '02',
                          style: VaultTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFC0A85C),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '/',
                          style: VaultTypography.mono(
                            fontSize: 12,
                            color: Color(0xFFEBE8E0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'SARAN PENGEMBANGAN',
                          style: VaultTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: Color(0xFF141413),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Untuk pengembangan ke depan, mungkin bisa diberikan contoh proyek sederhana di awal semester sebagai gambaran, sehingga mahasiswa tahu apa yang perlu dipersiapkan sejak awal. Secara keseluruhan, mata kuliah ini membantu kami memahami pembuatan aplikasi mobile.',
                      style: VaultTypography.sans(
                        fontSize: 13,
                        height: 1.6,
                        color: Color(0xFF52504B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
