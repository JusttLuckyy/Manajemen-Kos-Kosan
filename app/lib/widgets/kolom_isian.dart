import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import 'gerak.dart';

/// Label di atas, isian di bawahnya. Label juga dibacakan pembaca layar.
class KolomBerlabel extends StatelessWidget {
  const KolomBerlabel({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        Semantics(
          label: label,
          child: Bergoyang(child: child),
        ),
      ],
    ),
  );
}

class KolomTeks extends StatefulWidget {
  const KolomTeks({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.bantuan,
    this.awalan,
    this.akhiran,
    this.angkaRibuan = false,
    this.keyboard,
    this.kapital = TextCapitalization.none,
    this.saatBerubah,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final String? bantuan;
  final String? awalan;
  final String? akhiran;

  /// Hanya menerima angka dan memberi titik ribuan otomatis.
  final bool angkaRibuan;
  final TextInputType? keyboard;
  final TextCapitalization kapital;
  final ValueChanged<String>? saatBerubah;

  @override
  State<KolomTeks> createState() => _KolomTeksState();
}

class _KolomTeksState extends State<KolomTeks> {
  final _kolom = GlobalKey<FormFieldState<String>>();

  /// Pesan error langsung diperiksa ulang saat isian diperbaiki.
  void _berubah(String isi) {
    if (_kolom.currentState!.hasError) _kolom.currentState!.validate();
    widget.saatBerubah?.call(isi);
  }

  @override
  Widget build(BuildContext context) => KolomBerlabel(
    label: widget.label,
    child: TextFormField(
      key: _kolom,
      controller: widget.controller,
      validator: widget.validator,
      onChanged: _berubah,
      autovalidateMode: AutovalidateMode.onUnfocus,
      keyboardType: widget.angkaRibuan ? TextInputType.number : widget.keyboard,
      textCapitalization: widget.kapital,
      inputFormatters: widget.angkaRibuan ? [FormatRibuan()] : null,
      decoration: InputDecoration(
        helperText: widget.bantuan,
        prefixText: widget.awalan,
        suffixText: widget.akhiran,
      ),
    ),
  );
}

/// Isian tanggal yang membuka kalender saat ditekan.
class KolomTanggal extends StatelessWidget {
  const KolomTanggal({
    super.key,
    required this.label,
    required this.tanggal,
    required this.paling,
    required this.saatDipilih,
    this.bantuan,
  });

  final String label;
  final DateTime tanggal;

  /// Tanggal paling awal dan paling akhir yang boleh dipilih.
  final (DateTime, DateTime) paling;
  final ValueChanged<DateTime> saatDipilih;
  final String? bantuan;

  @override
  Widget build(BuildContext context) => KolomBerlabel(
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final pilihan = await showDatePicker(
          context: context,
          initialDate: tanggal,
          firstDate: paling.$1,
          lastDate: paling.$2,
          helpText: label,
        );
        if (pilihan != null) saatDipilih(pilihan);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          helperText: bantuan,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(tanggalPanjang(tanggal)),
      ),
    ),
  );
}

/// Mengubah "1000000" menjadi "1.000.000" saat diketik. Paling banyak 9 digit.
class FormatRibuan extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final digit = baru.text.replaceAll(RegExp('[^0-9]'), '');
    if (digit.length > 9) return lama;
    final teks = digit.isEmpty ? '' : angka(int.parse(digit));
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}
