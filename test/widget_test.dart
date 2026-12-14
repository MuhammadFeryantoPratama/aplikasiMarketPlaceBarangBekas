import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:revora/app.dart';

void main() {
  testWidgets('Renders Revora Beranda layout matching reference', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp());

    expect(find.text('Revora'), findsOneWidget);
    expect(find.text('Banjarmasin'), findsOneWidget);
    expect(find.text('Cari laptop, kamera, sepeda...'), findsOneWidget);
    expect(find.text('Rekomendasi untukmu'), findsOneWidget);
    expect(find.text('Lihat semua'), findsOneWidget);
    expect(find.text('Sony WH-1000XM4 Wireless'), findsOneWidget);
    expect(find.text('Rp 2.150.000'), findsOneWidget);
    expect(find.text('Jual barang\ndalam 30 detik'), findsOneWidget);
    expect(find.text('Foto & Jual'), findsOneWidget);
    expect(find.text('Terbaru di sekitarmu'), findsOneWidget);
    expect(find.text('4 barang'), findsOneWidget);

    for (final label in <String>['Beranda', 'Jelajah', 'Jual', 'Chat', 'Profil']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Category chip filters Terbaru di sekitarmu listings', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp());

    expect(find.text('4 barang'), findsOneWidget);

    final hobbyChip = find.text('Hobi & Olahraga');
    await tester.ensureVisible(find.text('Semua'));
    await tester.drag(find.byType(ListView).at(1), const Offset(-160, 0));
    await tester.pump();
    await tester.tap(hobbyChip);
    await tester.pump();

    expect(find.text('1 barang'), findsOneWidget);
    expect(find.text('Sepeda Lipat Polygon Urbano'), findsOneWidget);
    expect(find.text('Kursi Kerja Ergonomis Mesh'), findsNothing);
  });

  testWidgets('Favorite toggle and navigation tabs work properly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const RevoraApp());

    expect(find.byIcon(Icons.favorite), findsNothing);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.text('Foto & Jual'));
    await tester.pump();
    expect(find.text('Jual Barang (Smart Listing)'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pump();
    expect(find.text('Profil'), findsWidgets);
  });
}
