import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:buku_kas/models/kategori.dart';
import 'package:buku_kas/pages/form_barang_page.dart';

void main() {
  Widget buildForm() {
    return MaterialApp(
      home: FormBarangPage(
        daftarKategori: [
          Kategori(id: 1, nama: 'Minuman'),
        ],
      ),
    );
  }

  testWidgets('form barang menampilkan HPP dan metode harga jual',
      (tester) async {
    await tester.pumpWidget(buildForm());

    expect(find.text('Total HPP / modal per unit'), findsOneWidget);
    expect(find.text('Metode penentuan harga jual'), findsOneWidget);
    expect(find.text('Harga jual per unit'), findsOneWidget);
    await tester.drag(
      find.byType(ListView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pratinjau penentuan harga'), findsOneWidget);
  });

  testWidgets('pratinjau markup menghitung harga jual dan laba',
      (tester) async {
    await tester.pumpWidget(buildForm());

    await tester.enterText(find.byType(TextFormField).at(1), '10000');
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Markup dari HPP (%)').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(2), '20');
    await tester.pumpAndSettle();

    expect(find.text('Rp 12.000'), findsOneWidget);
    expect(find.text('Rp 2.000'), findsOneWidget);
  });
}
