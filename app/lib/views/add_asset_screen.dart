import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../models/currency.dart';
import '../viewmodels/asset_view_model.dart';
import 'symbol_field.dart';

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

  AssetType _type = AssetType.bist;
  GoldUnit _goldUnit = GoldUnit.gram;
  String _currency = 'USD';
  DateTime _depositStart = DateTime.now();

  @override
  void dispose() {
    // Controllers hold resources; free them when the screen goes away.
    _symbolController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  /// Accepts both "3.5" and "3,5".
  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  void _clearFields() {
    _symbolController.clear();
    _quantityController.clear();
    _priceController.clear();
    _depositStart = DateTime.now();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final asset = Asset(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      symbol: switch (_type) {
        AssetType.bist || AssetType.us || AssetType.crypto =>
          _symbolController.text.trim().toUpperCase(),
        AssetType.gold => 'GOLD',
        AssetType.silver => 'SILVER',
        AssetType.forex => _currency,
        AssetType.deposit => 'TRY',
      },
      quantity: _parse(_quantityController.text)!,
      // A deposit costs its principal: quantity ₺ at ₺1 each.
      purchasePrice: _type == AssetType.deposit
          ? 1
          : _parse(_priceController.text)!,
      goldUnit: _type == AssetType.gold ? _goldUnit : null,
      interestRate: _type == AssetType.deposit
          ? _parse(_priceController.text)! / 100
          : null,
      startDate: _type == AssetType.deposit ? _depositStart : null,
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in AssetType.values)
                    ChoiceChip(
                      label: Text(type.label),
                      selected: _type == type,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _type = type;
                        _clearFields();
                      }),
                    ),
                ],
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
          SymbolField(controller: _symbolController, market: AssetType.bist),
          gap,
          _numberField(_quantityController, 'Quantity (shares)'),
          gap,
          _numberField(_priceController, 'Purchase price per share (₺)'),
        ];
      case AssetType.crypto:
        return [
          SymbolField(controller: _symbolController, market: AssetType.crypto),
          gap,
          _numberField(_quantityController, 'Quantity (coins)'),
          gap,
          _numberField(_priceController, 'Purchase price per coin (\$)'),
          const SizedBox(height: 8),
          _note('Crypto is tracked in dollars. Prices can swing a lot.'),
        ];
      case AssetType.silver:
        return [
          _numberField(_quantityController, 'Quantity (grams)'),
          gap,
          _numberField(_priceController, 'Purchase price per gram (₺)'),
        ];
      case AssetType.deposit:
        return [
          _numberField(_quantityController, 'Amount deposited (₺)'),
          gap,
          _numberField(
            _priceController,
            'Yearly interest rate (%)',
            allowZero: true,
          ),
          gap,
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Start date'),
            child: InkWell(
              onTap: _pickDepositStart,
              child: Row(
                children: [
                  Expanded(child: Text(_formatDate(_depositStart))),
                  const Icon(Icons.calendar_today_outlined, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _note(
            'Interest is added daily: amount × rate × days / 365. Use the '
            'rate after tax to see what you will actually get.',
          ),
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final currency in currencies)
                ChoiceChip(
                  label: Text(currency.code),
                  tooltip: currency.name,
                  selected: _currency == currency.code,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _currency = currency.code),
                ),
            ],
          ),
          gap,
          _numberField(_quantityController, 'Amount ($_currency)'),
          gap,
          _numberField(_priceController, 'Purchase rate (₺ per 1 $_currency)'),
        ];
      case AssetType.us:
        return [
          SymbolField(controller: _symbolController, market: AssetType.us),
          gap,
          _numberField(_quantityController, 'Quantity (shares)'),
          gap,
          _numberField(_priceController, 'Purchase price per share (\$)'),
          const SizedBox(height: 8),
          _note('US stocks are tracked in dollars, so no exchange rate is needed.'),
        ];
    }
  }

  Widget _note(String text) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
  );

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.'
      '${d.month.toString().padLeft(2, '0')}.${d.year}';

  Future<void> _pickDepositStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _depositStart,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _depositStart = picked);
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool allowZero = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final number = _parse(value ?? '');
        if (number == null) return 'Enter a number';
        if (number < 0 || (number == 0 && !allowZero)) {
          return 'Must be greater than 0';
        }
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
