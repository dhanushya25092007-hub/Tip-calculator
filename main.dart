import 'package:flutter/material.dart';

void main() {
  runApp(const TipCalculatorApp());
}

/// Root widget configuring Material Design 3 theme and launching TipPage.
class TipCalculatorApp extends StatelessWidget {
  const TipCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tip Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F6FA),
        fontFamily: null,
      ),
      home: const TipPage(),
    );
  }
}

/// Main screen for entering bill details, choosing a tip percentage,
/// splitting the bill across people, and viewing live calculation results.
class TipPage extends StatefulWidget {
  const TipPage({super.key});

  @override
  State<TipPage> createState() => _TipPageState();
}

class _TipPageState extends State<TipPage> {
  // Design tokens kept as constants for consistent styling and broad
  // DartPad / Flutter 3.x compatibility.
  static const Color _primaryTeal = Color(0xFF0F766E);
  static const Color _deepTeal = Color(0xFF115E59);
  static const Color _softTeal = Color(0xFFE6F6F4);
  static const Color _tealBorder = Color(0xFF99DDD5);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _cardBorder = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF475569);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _warningBg = Color(0xFFFEF3C7);
  static const Color _warningText = Color(0xFF92400E);
  static const Color _disabledBg = Color(0xFFF1F5F9);
  static const Color _disabledIcon = Color(0xFF94A3B8);

  // Controller to read and reset the bill amount text field.
  final TextEditingController _billController = TextEditingController();

  // State variables updated via setState().
  double _tipPercentage = 10.0; // Default tip: 10% (range 0% - 30%)
  int _people = 1; // Default split count: 1 person (minimum 1)

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  /// Safely parses the entered bill amount using double.tryParse().
  /// Empty, non-numeric, negative, NaN, or infinite values are treated as 0.
  double get billAmount {
    final String rawInput = _billController.text.trim();
    if (rawInput.isEmpty) {
      return 0.0;
    }
    final double? parsed = double.tryParse(rawInput);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return 0.0;
    }
    return parsed;
  }

  /// Checks whether the user has typed non-empty invalid input
  /// (used to display a helpful non-blocking notice).
  bool get hasInvalidBillInput {
    final String rawInput = _billController.text.trim();
    if (rawInput.isEmpty) {
      return false;
    }
    final double? parsed = double.tryParse(rawInput);
    return parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0;
  }

  /// Safeguard ensuring the divisor is never less than 1 to avoid
  /// division by zero.
  int get safePeople => _people < 1 ? 1 : _people;

  /// Tip Amount = Bill Amount * Tip Percentage / 100
  double get tipAmount => billAmount * _tipPercentage / 100;

  /// Total Bill = Bill Amount + Tip Amount
  double get totalBill => billAmount + tipAmount;

  /// Tip Per Person = Tip Amount / Number of People
  double get tipPerPerson => safePeople > 0 ? tipAmount / safePeople : 0.0;

  /// Total Per Person = Total Bill / Number of People
  double get totalPerPerson => safePeople > 0 ? totalBill / safePeople : 0.0;

  /// Formats any numeric amount in Indian Rupees with two decimal places.
  String _formatCurrency(double amount) {
    return '\u20B9${amount.toStringAsFixed(2)}';
  }

  /// Increases the number of people sharing the bill.
  void _incrementPeople() {
    setState(() {
      _people++;
    });
  }

  /// Decreases the number of people, never allowing it to drop below 1.
  void _decrementPeople() {
    if (_people <= 1) return;
    setState(() {
      _people--;
    });
  }

  /// Updates the tip percentage when the slider moves.
  void _updateTipPercentage(double value) {
    setState(() {
      _tipPercentage = value;
    });
  }

  /// Resets all fields back to their default values.
  void _resetCalculator() {
    setState(() {
      _billController.clear();
      _tipPercentage = 10.0;
      _people = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWideScreen = constraints.maxWidth >= 780;
            final double horizontalPadding =
                constraints.maxWidth < 400 ? 14.0 : 20.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20.0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeader(),
                      const SizedBox(height: 18),
                      if (isWideScreen)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              flex: 5,
                              child: _buildInputsColumn(),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 5,
                              child: _buildResultsCard(),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _buildInputsColumn(),
                            const SizedBox(height: 16),
                            _buildResultsCard(),
                          ],
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Builds the stacked input cards (Bill Amount, Tip Slider, People Counter).
  Widget _buildInputsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildBillAmountCard(),
        const SizedBox(height: 16),
        _buildTipPercentageCard(),
        const SizedBox(height: 16),
        _buildPeopleCounterCard(),
      ],
    );
  }

  /// Header section displaying the calculator icon, app title, subtitle,
  /// and a subtle reset action.
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[_primaryTeal, _deepTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.calculate_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tip Calculator',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Calculate and split your bill easily.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Reset all values',
            child: TextButton.icon(
              onPressed: _resetCalculator,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: _primaryTeal,
                backgroundColor: _softTeal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Card 1: Bill Amount input with numeric keyboard and Rupee symbol.
  Widget _buildBillAmountCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildCardHeader(
            icon: Icons.receipt_long_rounded,
            title: 'Enter Bill Amount',
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('billAmountField'),
            controller: _billController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
            decoration: InputDecoration(
              labelText: 'Enter Bill Amount',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              hintText: '0.00',
              hintStyle: const TextStyle(
                color: _disabledIcon,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 16, right: 8),
                child: Text(
                  '\u20B9',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _primaryTeal,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
              suffixIcon: _billController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear bill amount',
                      onPressed: () {
                        setState(() {
                          _billController.clear();
                        });
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: _textMuted,
                        size: 20,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _primaryTeal, width: 2),
              ),
            ),
            onChanged: (String value) {
              // Trigger immediate recalculation on every keystroke.
              setState(() {});
            },
          ),
          if (hasInvalidBillInput) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: _warningText,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Invalid bill amount detected. Treated as \u20B90.00.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: _warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Card 2: Tip Percentage slider (0% to 30%, default 10%).
  Widget _buildTipPercentageCard() {
    final int displayedTip = _tipPercentage.round();

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _buildCardHeader(
                  icon: Icons.percent_rounded,
                  title: 'Select Tip Percentage',
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _softTeal,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _tealBorder),
                ),
                child: Text(
                  '$displayedTip%',
                  key: const Key('tipPercentageValue'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _deepTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: _primaryTeal,
              inactiveTrackColor: const Color(0xFFDBE4EE),
              thumbColor: _primaryTeal,
              overlayColor: const Color(0x240F766E),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
              valueIndicatorColor: _deepTeal,
              valueIndicatorTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Slider(
              key: const Key('tipSlider'),
              value: _tipPercentage,
              min: 0,
              max: 30,
              divisions: 30,
              label: '$displayedTip%',
              onChanged: _updateTipPercentage,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '0%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                  ),
                ),
                Text(
                  '30%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Card 3: People counter with circular minus and plus IconButtons.
  Widget _buildPeopleCounterCard() {
    final bool canDecrease = _people > 1;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildCardHeader(
            icon: Icons.groups_rounded,
            title: 'Split Between People',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _buildCircularCounterButton(
                  buttonKey: const Key('decrementPeopleButton'),
                  icon: Icons.remove_rounded,
                  tooltip: 'Decrease number of people',
                  onPressed: canDecrease ? _decrementPeople : null,
                ),
                Column(
                  children: <Widget>[
                    Text(
                      '$_people',
                      key: const Key('peopleCountValue'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _people == 1 ? 'Person' : 'People',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
                _buildCircularCounterButton(
                  buttonKey: const Key('incrementPeopleButton'),
                  icon: Icons.add_rounded,
                  tooltip: 'Increase number of people',
                  onPressed: _incrementPeople,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Helper building a styled circular IconButton for the people counter.
  Widget _buildCircularCounterButton({
    required Key buttonKey,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    final bool isEnabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: IconButton(
        key: buttonKey,
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          fixedSize: const Size(44, 44),
          backgroundColor: isEnabled ? _primaryTeal : _disabledBg,
          foregroundColor: isEnabled ? Colors.white : _disabledIcon,
          disabledBackgroundColor: _disabledBg,
          disabledForegroundColor: _disabledIcon,
          shape: const CircleBorder(),
        ),
      ),
    );
  }

  /// Card 4: Live calculation results summary with highlighted Total Per Person.
  Widget _buildResultsCard() {
    final int displayedTip = _tipPercentage.round();

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildCardHeader(
            icon: Icons.analytics_rounded,
            title: 'Calculation Results',
          ),
          const SizedBox(height: 16),
          _buildResultRow(
            label: 'Bill Amount',
            value: _formatCurrency(billAmount),
            valueKey: const Key('resultBillAmount'),
            icon: Icons.receipt_rounded,
          ),
          _buildResultDivider(),
          _buildResultRow(
            label: 'Tip Amount ($displayedTip%)',
            value: _formatCurrency(tipAmount),
            valueKey: const Key('resultTipAmount'),
            icon: Icons.volunteer_activism_rounded,
          ),
          _buildResultDivider(),
          _buildResultRow(
            label: 'Total Bill',
            value: _formatCurrency(totalBill),
            valueKey: const Key('resultTotalBill'),
            icon: Icons.account_balance_wallet_rounded,
            isEmphasized: true,
          ),
          _buildResultDivider(),
          _buildResultRow(
            label: 'Number of People',
            value: '$safePeople',
            valueKey: const Key('resultPeopleCount'),
            icon: Icons.person_outline_rounded,
          ),
          _buildResultDivider(),
          _buildResultRow(
            label: 'Tip Per Person',
            value: _formatCurrency(tipPerPerson),
            valueKey: const Key('resultTipPerPerson'),
            icon: Icons.payments_outlined,
          ),
          const SizedBox(height: 18),
          // Highlighted Total Per Person banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[_primaryTeal, _deepTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x330F766E),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.payments_rounded,
                      color: Color(0xFFCCFBF1),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'TOTAL PER PERSON',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Color(0xFFCCFBF1),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _formatCurrency(totalPerPerson),
                    key: const Key('resultTotalPerPerson'),
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  safePeople == 1
                      ? 'Total bill including $displayedTip% tip for 1 person'
                      : 'Split equally among $safePeople people including $displayedTip% tip',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFE6F6F4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Helper building a single labeled row in the Calculation Results card.
  Widget _buildResultRow({
    required String label,
    required String value,
    required Key valueKey,
    required IconData icon,
    bool isEmphasized = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 19,
            color: isEmphasized ? _primaryTeal : _textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: isEmphasized ? FontWeight.w700 : FontWeight.w500,
                color: isEmphasized ? _textPrimary : _textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              fontSize: isEmphasized ? 17 : 15.5,
              fontWeight: isEmphasized ? FontWeight.w800 : FontWeight.w700,
              color: isEmphasized ? _primaryTeal : _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// Subtle divider separating result rows.
  Widget _buildResultDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF1F5F9),
    );
  }

  /// Reusable rounded card container with subtle border and elevation shadow.
  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Reusable card header row with an icon badge and title.
  Widget _buildCardHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _softTeal,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: _primaryTeal),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
