import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../viewmodels/asset_view_model.dart';

/// Add Asset tab: a form whose fields change with the asset type.
class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({super.key});

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symbolController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _rateController = TextEditingController();

  AssetType _type = AssetType.bist;
  GoldUnit _goldUnit = GoldUnit.gram;
  String _currency = 'USD';

  @override
  void dispose() {
    // Controllers hold resources; free them when the screen goes away.
    _symbolController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  /// Accepts both "3.5" and "3,5".
  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  void _clearFields() {
    _symbolController.clear();
    _quantityController.clear();
    _priceController.clear();
    _rateController.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final asset = Asset(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      symbol: switch (_type) {
        AssetType.bist => _symbolController.text.trim().toUpperCase(),
        AssetType.gold => 'GOLD',
        AssetType.forex => _currency,
        AssetType.spy => 'SPY',
      },
      quantity: _parse(_quantityController.text)!,
      purchasePrice: _parse(_priceController.text)!,
      goldUnit: _type == AssetType.gold ? _goldUnit : null,
      purchaseUsdTry: _type == AssetType.spy
          ? _parse(_rateController.text)
          : null,
    );

    FocusScope.of(context).unfocus(); // close the keyboard
    await context.read<AssetViewModel>().addAsset(asset);

    // The screen may have closed while we were waiting.
    if (!mounted) return;
    _clearFields();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${asset.displayName} added')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Asset')),
      // iOS number pads have no return key: tapping outside a field or
      // scrolling the form closes the keyboard.
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(24),
            children: [
              const _Label('Asset type'),
              SegmentedButton<AssetType>(
                showSelectedIcon: false,
                segments: [
                  for (final type in AssetType.values)
                    ButtonSegment(value: type, label: Text(type.label)),
                ],
                selected: {_type},
                onSelectionChanged: (selection) => setState(() {
                  _type = selection.first;
                  _clearFields();
                }),
              ),
              const SizedBox(height: 24),
              ..._fieldsForType(),
              const SizedBox(height: 32),
              FilledButton(onPressed: _submit, child: const Text('Add Asset')),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Each asset type asks for slightly different information.
  List<Widget> _fieldsForType() {
    const gap = SizedBox(height: 16);

    switch (_type) {
      case AssetType.bist:
        return [
          _textField(_symbolController, 'Symbol', hint: 'e.g. THYAO'),
          gap,
          _numberField(_quantityController, 'Quantity (shares)'),
          gap,
          _numberField(_priceController, 'Purchase price per share (₺)'),
        ];
      case AssetType.gold:
        final isGram = _goldUnit == GoldUnit.gram;
        return [
          const _Label('Unit'),
          SegmentedButton<GoldUnit>(
            showSelectedIcon: false,
            segments: [
              for (final unit in GoldUnit.values)
                ButtonSegment(value: unit, label: Text(unit.label)),
            ],
            selected: {_goldUnit},
            onSelectionChanged: (selection) =>
                setState(() => _goldUnit = selection.first),
          ),
          gap,
          _numberField(
            _quantityController,
            isGram ? 'Quantity (grams)' : 'Quantity (pieces)',
          ),
          gap,
          _numberField(
            _priceController,
            'Purchase price per ${_goldUnit.label.toLowerCase()} (₺)',
          ),
        ];
      case AssetType.forex:
        return [
          const _Label('Currency'),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'USD', label: Text('USD')),
              ButtonSegment(value: 'EUR', label: Text('EUR')),
            ],
            selected: {_currency},
            onSelectionChanged: (selection) =>
                setState(() => _currency = selection.first),
          ),
          gap,
          _numberField(_quantityController, 'Amount ($_currency)'),
          gap,
          _numberField(_priceController, 'Purchase rate (₺ per 1 $_currency)'),
        ];
      case AssetType.spy:
        return [
          _numberField(_quantityController, 'Quantity (shares)'),
          gap,
          _numberField(_priceController, 'Purchase price per share (\$)'),
          gap,
          _numberField(_rateController, 'USD/TRY rate at purchase'),
        ];
    }
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: (value) =>
          (value == null || value.trim().isEmpty) ? 'Required' : null,
    );
  }

  Widget _numberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final number = _parse(value ?? '');
        if (number == null) return 'Enter a number';
        if (number <= 0) return 'Must be greater than 0';
        return null;
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
