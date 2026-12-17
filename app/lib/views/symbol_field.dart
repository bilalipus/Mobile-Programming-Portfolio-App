import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/asset.dart';
import '../services/symbol_search_service.dart';

/// Ticker field with suggestions: from the 3rd character on, matching
/// companies are listed right below the field; tapping one fills it in.
class SymbolField extends StatefulWidget {
  const SymbolField({
    super.key,
    required this.controller,
    required this.market,
  });

  final TextEditingController controller;

  /// AssetType.bist, AssetType.us or AssetType.crypto.
  final AssetType market;

  @override
  State<SymbolField> createState() => _SymbolFieldState();
}

class _SymbolFieldState extends State<SymbolField> {
  Timer? _debounce;
  List<SymbolSuggestion> _suggestions = [];
  SymbolSuggestion? _selected;
  bool _searching = false;

  /// Counts searches, so a slow old answer cannot replace a newer one.
  int _searchId = 0;

  @override
  void didUpdateWidget(SymbolField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The market changed, or the form was cleared after adding.
    if (oldWidget.market != widget.market || widget.controller.text.isEmpty) {
      _reset();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _reset() {
    _debounce?.cancel();
    _searchId++;
    _suggestions = [];
    _selected = null;
    _searching = false;
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    setState(() {
      _selected = null;
      if (text.trim().length < SymbolSearchService.minQueryLength) {
        _suggestions = [];
        _searching = false;
      }
    });
    if (text.trim().length < SymbolSearchService.minQueryLength) return;

    // Wait until the user stops typing for a moment.
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(text));
  }

  Future<void> _search(String text) async {
    final id = ++_searchId;
    setState(() => _searching = true);
    final results = await context.read<SymbolSearchService>().search(
      text,
      widget.market,
    );
    if (!mounted || id != _searchId) return;
    setState(() {
      _suggestions = results;
      _searching = false;
    });
  }

  void _pick(SymbolSuggestion suggestion) {
    widget.controller.text = suggestion.symbol;
    widget.controller.selection = TextSelection.collapsed(
      offset: suggestion.symbol.length,
    );
    setState(() {
      _reset();
      _selected = suggestion;
    });
    FocusScope.of(context).nextFocus(); // on to the quantity
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hint = switch (widget.market) {
      AssetType.bist => 'Ticker or company, e.g. THYAO',
      AssetType.crypto => 'Coin or name, e.g. BTC',
      _ => 'Ticker or company, e.g. AAPL',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: widget.controller,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Symbol',
            hintText: hint,
            helperText: _selected?.name,
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.search),
          ),
          onChanged: _onChanged,
          validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Required' : null,
        ),
        if (_suggestions.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                for (final suggestion in _suggestions)
                  ListTile(
                    dense: true,
                    title: Text(
                      suggestion.symbol,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      suggestion.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onTap: () => _pick(suggestion),
                  ),
              ],
            ),
          )
        else if (!_searching &&
            _selected == null &&
            widget.controller.text.trim().length >=
                SymbolSearchService.minQueryLength &&
            !(_debounce?.isActive ?? false))
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              'No matches. You can still add the ticker as typed.',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
