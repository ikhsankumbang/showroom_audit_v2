import 'package:flutter/material.dart';

// Data Model for a Category
class AuditCategory {
  final String id;
  final String title;
  final IconData icon;
  final List<String> questions;

  AuditCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.questions,
  });
}

// Global Data Source
final List<AuditCategory> kAuditCategories = [
  AuditCategory(
    id: 'A',
    title: 'EKSTERIOR & SHOWROOM (SALES)',
    icon: Icons.storefront,
    questions: [
      'Pylon & Sign Shop: Kondisi lampu menyala, tiang bersih',
      'Kebersihan Halaman Parkir: Bebas sampah, puntung rokok',
      'Kebersihan Lantai Showroom: Keramik bersih mengkilap',
      'Unit Display: Unit bersih, ban disemir',
      'Posisi Unit Display: Jarak antar unit rapi/sejajar',
      'Materi Promosi: Brosur penuh, banner update',
      'Meja Dealing: Bersih, ada alat tulis & permen',
      'Kebersihan Toilet Konsumen: Kering, tidak bau',
    ],
  ),
  AuditCategory(
    id: 'B',
    title: 'BENGKEL (SERVICE)',
    icon: Icons.build_circle,
    questions: [
      'Kebersihan Working Bay: Lantai pit bersih, bebas oli',
      'Kelengkapan Tools: Tersusun rapi di shadow board',
      'Kondisi Bike Lift: Berfungsi normal, safety lock aktif',
      'Penanganan Limbah B3: Oli bekas di drum tertutup',
      'Ruang Tunggu Servis: AC dingin, TV, Wi-Fi',
      'Jadwal Booking: Papan jadwal terupdate',
    ],
  ),
  AuditCategory(
    id: 'C',
    title: 'MANPOWER (SDM)',
    icon: Icons.people_alt,
    questions: [
      'Seragam Sales/Counter: Standar, bersih, disetrika',
      'Seragam Mekanik: Wearpack standar, sepatu safety',
      'ID Card: Digunakan di dada kiri/dikalungkan',
      'Grooming: Rambut rapi, kuku bersih',
      'Kehadiran: Tim lengkap sesuai jadwal',
    ],
  ),
  AuditCategory(
    id: 'D',
    title: 'GUDANG UNIT & PART',
    icon: Icons.inventory_2,
    questions: [
      'Penyimpanan Unit: Jarak min 10cm',
      'Perawatan Baterai: Kabel aki unit stok terlepas',
      'Kebersihan Gudang: Bebas atap bocor & debu',
      'Kartu Stok: Update sesuai fisik barang',
      'FIFO Parts: Barang lama di depan',
    ],
  ),
];
