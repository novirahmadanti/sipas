import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipas_mobile/main.dart';
import 'package:sipas_mobile/features/citizen/citizen_home_screen.dart';
import 'package:sipas_mobile/features/officer/officer_home_screen.dart';

void main() {
  testWidgets('SIPAS App launches to LoginScreen with official title and copyright', (WidgetTester tester) async {
    await tester.pumpWidget(const SipasApp());
    await tester.pumpAndSettle();

    // Verify Title Header
    expect(find.text('SIPAS Kota Bandar Lampung'), findsOneWidget);
    expect(find.text('Sistem Informasi Pengelolaan Sampah Cerdas Berbasis Web & Mobile'), findsOneWidget);

    // Verify Login Elements
    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Masuk Sekarang'), findsOneWidget);

    // Verify Mandatory Academic Footer Text (PRD DoD)
    expect(
      find.text('Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom'),
      findsOneWidget,
    );
  });

  testWidgets('CitizenHomeScreen displays welcome banner and reports list', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: CitizenHomeScreen(),
    ));
    await tester.pumpAndSettle();

    // Verify Citizen Home Elements
    expect(find.text('SIPAS Mobile'), findsOneWidget);
    expect(find.text('Selamat Datang, Andi Pratama'), findsOneWidget);
    expect(find.text('Buat Pengaduan'), findsOneWidget);
    expect(find.text('Riwayat Pengaduan Anda'), findsOneWidget);

    // Verify Reports List Items
    expect(find.text('SWM-2026-0001'), findsOneWidget);
    expect(find.text('SWM-2026-0002'), findsOneWidget);
  });

  testWidgets('OfficerHomeScreen displays officer profile and task list', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: OfficerHomeScreen(),
    ));
    await tester.pumpAndSettle();

    // Verify Officer Header Elements
    expect(find.text('SIPAS Petugas Kebersihan'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Armada: Dump Truck 04'), findsOneWidget);
    expect(find.text('Daftar Penugasan Aktif'), findsOneWidget);

    // Verify Task Action Button
    expect(find.text('Update Progres & Bukti'), findsWidgets);
  });
}

