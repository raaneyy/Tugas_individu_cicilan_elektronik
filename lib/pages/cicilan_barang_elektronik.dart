import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstallmentApplicationPage extends StatefulWidget {
  const InstallmentApplicationPage({super.key});

  @override
  State<InstallmentApplicationPage> createState() =>
      _InstallmentApplicationPageState();
}

class _InstallmentApplicationPageState
    extends State<InstallmentApplicationPage> {
  // ===================== [INPUT] State, Controller, FocusNode =====================
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nikController;
  late final TextEditingController _phoneController;
  late final TextEditingController _priceController;
  late final TextEditingController _dpController;

  late final FocusNode _nikFocus;
  late final FocusNode _phoneFocus;
  late final FocusNode _priceFocus;
  late final FocusNode _dpFocus;

  static final RegExp _nikRegex = RegExp(r'^[0-9]{16}$');
  static final RegExp _phoneRegex = RegExp(r'^(\+62|0)8[1-9][0-9]{7,10}$');

  static const int _minPrice = 1000000;
  static const List<int> _tenorOptions = [3, 6, 12];
  static const Color _primary = Color(0xFF02569B);

  int _tenor = 3;

  @override
  void initState() {
    super.initState();
    _nikController = TextEditingController();
    _phoneController = TextEditingController();
    _priceController = TextEditingController();
    _dpController = TextEditingController();
    _nikFocus = FocusNode();
    _phoneFocus = FocusNode();
    _priceFocus = FocusNode();
    _dpFocus = FocusNode();
  }

  @override
  void dispose() {
    _nikController.dispose();
    _phoneController.dispose();
    _priceController.dispose();
    _dpController.dispose();
    _nikFocus.dispose();
    _phoneFocus.dispose();
    _priceFocus.dispose();
    _dpFocus.dispose();
    super.dispose();
  }

  int get _price => int.tryParse(_priceController.text) ?? 0;
  int get _dp => int.tryParse(_dpController.text) ?? 0;

  // 20% dari harga
  int get _minDp => (_price + 4) ~/ 5;

  bool get _canCalculate =>
      _price >= _minPrice && _dp >= _minDp && _dp < _price;

  int get _principal => _price - _dp;

  // Bunga flat 1,5% (15/1000) per bulan dari pokok pinjaman.
  int get _totalInterest => (_principal * 15 * _tenor / 1000).round();

  int get _monthlyInstallment =>
      ((_principal + _totalInterest) / _tenor).round();

  String _rupiah(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp $buffer';
  }

  String? _validateNik(String? val) {
    final text = val?.trim() ?? '';
    if (text.isEmpty) return 'NIK wajib diisi';
    if (!_nikRegex.hasMatch(text)) {
      return 'NIK harus tepat 16 digit (sekarang ${text.length})';
    }
    return null;
  }

  String? _validatePhone(String? val) {
    final text = val?.trim() ?? '';
    if (text.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (!text.startsWith('08') && !text.startsWith('+628')) {
      return 'Nomor harus diawali 08 atau +628';
    }
    if (!_phoneRegex.hasMatch(text)) {
      return 'Format nomor seluler tidak sesuai (contoh: 081234567890)';
    }
    return null;
  }

  String? _validatePrice(String? val) {
    final price = int.tryParse(val ?? '');
    if (price == null) return 'Harga barang wajib diisi';
    if (price < _minPrice) return 'Harga barang minimal ${_rupiah(_minPrice)}';
    return null;
  }

  String? _validateDp(String? val) {
    final dp = int.tryParse(val ?? '');
    if (dp == null) return 'Uang muka wajib diisi';
    if (_price <= 0) return 'Isi harga barang terlebih dahulu';
    if (dp >= _price) return 'DP harus lebih kecil dari harga barang';
    if (dp < _minDp) return 'DP minimal 20% (${_rupiah(_minDp)})';
    return null;
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pengajuan Terkirim'),
        content: SingleChildScrollView(
          child: Text(
            'NIK: ${_nikController.text.trim()}\n'
            'WhatsApp: ${_phoneController.text.trim()}\n'
            'Harga Barang: ${_rupiah(_price)}\n'
            'Uang Muka: ${_rupiah(_dp)}\n'
            'Pokok Pinjaman: ${_rupiah(_principal)}\n'
            'Tenor: $_tenor bulan\n'
            'Total Bunga: ${_rupiah(_totalInterest)}\n'
            'Cicilan per Bulan: ${_rupiah(_monthlyInstallment)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    required FormFieldValidator<String> validator,
    required List<TextInputFormatter> formatters,
    FocusNode? nextFocus,
    TextInputType keyboardType = TextInputType.number,
    AutovalidateMode autovalidateMode = AutovalidateMode.onUserInteraction,
    String? helperText,
    String? prefixText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        textInputAction:
            nextFocus != null ? TextInputAction.next : TextInputAction.done,
        autovalidateMode: autovalidateMode,
        scrollPadding: const EdgeInsets.only(bottom: 150),
        // Rebuild agar ringkasan dan validasi silang ikut diperbarui.
        onChanged: (_) => setState(() {}),
        onFieldSubmitted: (_) {
          if (nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          } else {
            focusNode.unfocus();
          }
        },
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          prefixText: prefixText,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          errorMaxLines: 2,
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: highlight ? 17 : 14,
                fontWeight: FontWeight.bold,
                color: highlight ? _primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];
    final moneyFormatters = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(12),
    ];

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pengajuan Cicilan Elektronik'),
          backgroundColor: _primary,
          foregroundColor: Colors.white,
        ),
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildField(
                    controller: _nikController,
                    focusNode: _nikFocus,
                    nextFocus: _phoneFocus,
                    label: 'Nomor Induk Kependudukan (NIK)',
                    icon: Icons.badge_outlined,
                    formatters: digitsOnly,
                    validator: _validateNik,
                  ),
                  _buildField(
                    controller: _phoneController,
                    focusNode: _phoneFocus,
                    nextFocus: _priceFocus,
                    label: 'Nomor WhatsApp Aktif',
                    icon: Icons.phone_android,
                    keyboardType: TextInputType.phone,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    ],
                    validator: _validatePhone,
                  ),
                  _buildField(
                    controller: _priceController,
                    focusNode: _priceFocus,
                    nextFocus: _dpFocus,
                    label: 'Harga Barang',
                    icon: Icons.devices_other,
                    prefixText: 'Rp ',
                    formatters: moneyFormatters,
                    validator: _validatePrice,
                  ),
                  _buildField(
                    controller: _dpController,
                    focusNode: _dpFocus,
                    label: 'Uang Muka (DP)',
                    icon: Icons.payments_outlined,
                    prefixText: 'Rp ',
                    helperText: _price >= _minPrice
                        ? 'Minimal ${_rupiah(_minDp)}'
                        : 'Minimal 20% dari harga barang',
                    formatters: moneyFormatters,
                    // Setelah DP terisi, selalu validasi ulang saat harga berubah.
                    autovalidateMode: _dpController.text.isNotEmpty
                        ? AutovalidateMode.always
                        : AutovalidateMode.onUserInteraction,
                    validator: _validateDp,
                  ),
                  const Text(
                    'Tenor Cicilan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in _tenorOptions)
                        ChoiceChip(
                          label: Text('$option bulan'),
                          selected: _tenor == option,
                          onSelected: (_) => setState(() => _tenor = option),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _summaryRow('Pokok Pinjaman',
                              _canCalculate ? _rupiah(_principal) : '-'),
                          _summaryRow('Total Bunga (1,5% x $_tenor bulan)',
                              _canCalculate ? _rupiah(_totalInterest) : '-'),
                          const Divider(),
                          _summaryRow(
                            'Cicilan per Bulan',
                            _canCalculate ? _rupiah(_monthlyInstallment) : '-',
                            highlight: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _handleSubmit,
                    child: const Text('Ajukan Cicilan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}