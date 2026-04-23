import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models.dart';
import '../app_state.dart';
import '../widgets/global_app_bar.dart';

class POSScreen extends StatelessWidget {
  const POSScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _POSScreenBody();
  }
}

class _POSScreenBody extends StatefulWidget {
  const _POSScreenBody();

  @override
  State<_POSScreenBody> createState() => _POSScreenBodyState();
}

class _POSScreenBodyState extends State<_POSScreenBody> {
  String? _selectedPcName;
  final Set<String> _expandedBillingIds = {};

  // Member Search State
  final TextEditingController _memberSearchController = TextEditingController();
  AppMember? _selectedMember;
  List<AppMember> _memberSearchResults = [];
  bool _isMemberSearching = false;
  bool _isGuestSelected = true;

  @override
  void dispose() {
    _memberSearchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query, AppState appState) {
    if (query.isEmpty) {
      setState(() {
        _memberSearchResults = [];
        _isMemberSearching = false;
      });
      return;
    }

    setState(() {
      _isMemberSearching = true;
      _memberSearchResults = appState.searchMembers(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cart = appState.cart;
    final shiftActive = appState.isShiftActive;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlobalAppBar(
        title: "NEXUS COMMAND",
        actionIcon: Icons.bar_chart,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 24,
              left: 16,
              right: 16,
              bottom: cart.isNotEmpty ? 300 : 100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShiftOverview(context, appState),
                const SizedBox(height: 24),
                ...appState.recentShifts.map(
                  (shift) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _ShiftRecapCard(
                      key: ValueKey(shift.shiftNumber),
                      shiftData: shift,
                    ),
                  ),
                ),
                if (!shiftActive)
                  _buildShiftNotStartedBanner(context, appState)
                else ...[
                  _buildPendingBilling(context, appState),
                  const SizedBox(height: 24),
                  _buildMenuCatalog(context, appState),
                ],
              ],
            ),
          ),
          if (cart.isNotEmpty && shiftActive)
            _buildTransactionSummaryPanel(context, appState),
        ],
      ),
    );
  }

  Widget _buildShiftNotStartedBanner(BuildContext context, AppState appState) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.access_time_filled,
              color: AppTheme.primary,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'SHIFT BELUM DIMULAI',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.onSurface,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mulai shift untuk membuka POS, rekap transaksi, dan katalog menu.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showStartShiftDialog(context, appState),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('MULAI SHIFT'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              elevation: 8,
              shadowColor: AppTheme.primary.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  void _showStartShiftDialog(BuildContext context, AppState appState) {
    final operatorController = TextEditingController();
    final cashController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.play_arrow_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Text(
              'MULAI SHIFT',
              style: TextStyle(
                color: AppTheme.onSurface,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: operatorController,
              style: const TextStyle(color: AppTheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Nama Operator',
                labelStyle: const TextStyle(color: AppTheme.onSurfaceVariant),
                prefixIcon: const Icon(Icons.person, color: AppTheme.primary),
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: cashController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Uang Awal Shift (Rp)',
                labelStyle: const TextStyle(color: AppTheme.onSurfaceVariant),
                prefixIcon: const Icon(
                  Icons.payments,
                  color: AppTheme.tertiary,
                ),
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppTheme.onSurfaceVariant),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final cash =
                  int.tryParse(
                    cashController.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;
              final operator = operatorController.text.trim().isEmpty
                  ? 'Operator'
                  : operatorController.text.trim();
              appState.startShift(openingCash: cash, operatorName: operator);
              Navigator.pop(ctx);
            },
            icon: const Icon(Icons.check, size: 18),
            label: const Text('MULAI'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftOverview(BuildContext context, AppState appState) {
    final currencyFormat = appState.currencyFormat;
    final shiftData = appState.currentShift;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -8,
                      right: -8,
                      child: Icon(
                        Icons.payments,
                        size: 48,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "SHIFT REVENUE",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shiftData.isActive
                              ? currencyFormat.format(shiftData.totalOmzet)
                              : '—',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -8,
                      right: -8,
                      child: Icon(
                        Icons.receipt,
                        size: 48,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "TRANSAKSI",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shiftData.isActive
                              ? shiftData.totalTransactions.toString()
                              : '—',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.secondary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (shiftData.isActive) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => appState.endShift(),
              icon: const Icon(Icons.stop_circle_outlined, size: 18),
              label: const Text('AKHIRI SHIFT'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: BorderSide(color: AppTheme.error.withOpacity(0.4)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPendingBilling(BuildContext context, AppState appState) {
    final pendings = appState.pendingBillings;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "BILLING MENUNGGU PEMBAYARAN",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  "${pendings.length} ITEMS",
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white10),
          pendings.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      "Tidak ada billing yang menunggu",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: pendings
                        .map(
                          (b) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildPendingBillingItem(
                              context,
                              appState,
                              b,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
        ],
      ),
    );
  }

  // build pending billing item widget
  // params:
  // - context: BuildContext
  // - appState: AppState
  // - billing: PendingBilling
  // returns:
  // - Widget
  Widget _buildPendingBillingItem(
    BuildContext context,
    AppState appState,
    PendingBilling billing,
  ) {
    final cf = appState.currencyFormat;
    final isExpanded = _expandedBillingIds.contains(billing.id);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedBillingIds.remove(billing.id);
                } else {
                  _expandedBillingIds.add(billing.id);
                }
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        border: Border.all(
                          color: AppTheme.primary.withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        billing.pcName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          billing.customerName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurface,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              "${billing.items.length} item(s)",
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 14,
                              color: AppTheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  cf.format(billing.total),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: billing.items
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              cf.format(item.price),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showPaymentConfirmDialog(context, appState, billing),
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text("Konfirmasi"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.tertiary,
                    side: BorderSide(color: AppTheme.tertiary.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _showCancelDialog(context, appState, billing),
                icon: const Icon(Icons.cancel_outlined, size: 16),
                label: const Text("Void"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.error,
                  side: BorderSide(color: AppTheme.error.withOpacity(0.4)),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPaymentConfirmDialog(
    BuildContext context,
    AppState appState,
    PendingBilling billing,
  ) {
    String selectedMethod = 'Tunai';
    final methods = ['Tunai', 'QRIS', 'Transfer', 'Debit'];
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Pembayaran',
            style: TextStyle(
              color: AppTheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total: ${appState.currencyFormat.format(billing.total)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Metode Pembayaran',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: methods.map((m) {
                  final active = m == selectedMethod;
                  return ChoiceChip(
                    label: Text(m),
                    selected: active,
                    onSelected: (_) => setDialogState(() => selectedMethod = m),
                    selectedColor: AppTheme.primary.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: active
                          ? AppTheme.primary
                          : AppTheme.onSurfaceVariant,
                      fontWeight: active ? FontWeight.w800 : FontWeight.normal,
                    ),
                    backgroundColor: AppTheme.surfaceContainerLow,
                    side: BorderSide(
                      color: active
                          ? AppTheme.primary.withOpacity(0.5)
                          : AppTheme.outlineVariant.withOpacity(0.2),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppTheme.onSurfaceVariant),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                appState.confirmPayment(
                  billing.id,
                  paymentMethod: selectedMethod,
                );
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('BAYAR'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(
    BuildContext context,
    AppState appState,
    PendingBilling billing,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Void Transaksi',
          style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Transaksi ini akan dibatalkan dan tidak akan masuk ke rekap shift. Lanjutkan?',
          style: TextStyle(color: AppTheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Kembali',
              style: TextStyle(color: AppTheme.onSurfaceVariant),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              appState.cancelBilling(billing.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('VOID'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCatalog(BuildContext context, AppState appState) {
    final filteredProducts = appState.filteredProducts;
    final categories = appState.availableCategories;
    final selectedCategory = appState.selectedCategory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              "MENU CATALOG",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppTheme.onSurface,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "${filteredProducts.length} ITEM",
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Search Bar (functional)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            onChanged: appState.setSearchQuery,
            style: const TextStyle(color: AppTheme.onSurface, fontSize: 14),
            decoration: const InputDecoration(
              icon: Icon(Icons.search, color: AppTheme.outline),
              hintText: "Search catalog...",
              hintStyle: TextStyle(color: AppTheme.outline, fontSize: 14),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Category filter chips (functional)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories
                .map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => appState.setCategory(cat),
                      child: _buildChip(cat, isActive: cat == selectedCategory),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        // Grid
        filteredProducts.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Tidak ada produk ditemukan',
                    style: TextStyle(
                      color: AppTheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  int columns = constraints.maxWidth > 600 ? 2 : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 3.2,
                    children: filteredProducts
                        .map((p) => _buildProductItem(p, context, appState))
                        .toList(),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildChip(String label, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary : AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.3),
                  blurRadius: 15,
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: isActive
              ? AppTheme.onPrimaryContainer
              : AppTheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildProductItem(
    Product product,
    BuildContext context,
    AppState appState,
  ) {
    final currencyFormat = appState.currencyFormat;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppTheme.surfaceContainerLowest,
            ),
            clipBehavior: Clip.antiAlias,
            child: product.image.isNotEmpty
                ? Image.network(
                    product.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.fastfood, color: AppTheme.outline),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primary.withOpacity(0.5),
                          ),
                        ),
                      );
                    },
                  )
                : const Icon(Icons.fastfood, color: AppTheme.outline),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: product.stockColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "STOK: ${product.stock}",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: product.stockColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      product.tag,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      currencyFormat.format(product.price),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => appState.addToCart(product),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: AppTheme.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionSummaryPanel(
    BuildContext context,
    AppState appState,
  ) {
    final cart = appState.cart;
    final currencyFormat = appState.currencyFormat;
    final totalItems = appState.totalCartItems;
    final totalPrice = appState.totalCartPrice;
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: true,
        top: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF141F38).withOpacity(0.9),
                border: Border(
                  top: BorderSide(
                    color: AppTheme.outlineVariant.withOpacity(0.2),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 40,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Summary
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppTheme.outlineVariant.withOpacity(0.1),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.shopping_cart,
                              color: AppTheme.primary,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Ringkasan Transaksi",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.onSurface,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "${cart.length} baris",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurfaceVariant,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Selected Items List
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "BARANG TERPILIH",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.onSurfaceVariant,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              "$totalItems item",
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // TIPE PELANGGAN
                        const Text(
                          "TIPE PELANGGAN",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurfaceVariant,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Pelanggan Umum Choice (Radio)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isGuestSelected = true;
                              _selectedMember = null;
                              _memberSearchController.clear();
                              _memberSearchResults = [];
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _isGuestSelected
                                  ? AppTheme.primary.withOpacity(0.1)
                                  : AppTheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _isGuestSelected
                                    ? AppTheme.primary
                                    : AppTheme.outlineVariant.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Radio<bool>(
                                    value: true,
                                    groupValue: _isGuestSelected,
                                    activeColor: AppTheme.primary,
                                    onChanged: (val) {
                                      setState(() {
                                        _isGuestSelected = val!;
                                        _selectedMember = null;
                                        _memberSearchController.clear();
                                        _memberSearchResults = [];
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "Pelanggan Umum (Guest)",
                                  style: TextStyle(
                                    color: AppTheme.onSurface,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Member Choice (Radio)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isGuestSelected = false;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: !_isGuestSelected
                                  ? AppTheme.primary.withOpacity(0.1)
                                  : AppTheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: !_isGuestSelected
                                    ? AppTheme.primary
                                    : AppTheme.outlineVariant.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Radio<bool>(
                                    value: false,
                                    groupValue: _isGuestSelected,
                                    activeColor: AppTheme.primary,
                                    onChanged: (val) {
                                      setState(() {
                                        _isGuestSelected = val!;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "Cari Member",
                                  style: TextStyle(
                                    color: AppTheme.onSurface,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (!_isGuestSelected) ...[
                          const SizedBox(height: 12),
                          if (_selectedMember == null) ...[
                            TextField(
                              controller: _memberSearchController,
                              onChanged: (q) => _onSearchChanged(q, appState),
                              style: const TextStyle(
                                color: AppTheme.onSurface,
                                fontSize: 12,
                              ),
                              decoration: InputDecoration(
                                hintText: "Nama, Email, atau No Telp",
                                hintStyle: TextStyle(
                                  color: AppTheme.onSurfaceVariant.withOpacity(
                                    0.5,
                                  ),
                                  fontSize: 12,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppTheme.onSurfaceVariant,
                                  size: 18,
                                ),
                                filled: true,
                                fillColor: AppTheme.surfaceContainerLowest,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppTheme.outlineVariant.withOpacity(
                                      0.3,
                                    ),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppTheme.outlineVariant.withOpacity(
                                      0.3,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppTheme.primary.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                            if (_isMemberSearching &&
                                _memberSearchResults.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.outlineVariant.withOpacity(
                                      0.2,
                                    ),
                                  ),
                                ),
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _memberSearchResults.length,
                                  separatorBuilder: (context, index) => Divider(
                                    height: 1,
                                    color: AppTheme.outlineVariant.withOpacity(
                                      0.1,
                                    ),
                                  ),
                                  itemBuilder: (context, index) {
                                    final member = _memberSearchResults[index];
                                    return ListTile(
                                      visualDensity: VisualDensity.compact,
                                      leading: CircleAvatar(
                                        radius: 14,
                                        backgroundColor: AppTheme.primary
                                            .withOpacity(0.1),
                                        child: Text(
                                          member.name[0],
                                          style: const TextStyle(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        member.name,
                                        style: const TextStyle(
                                          color: AppTheme.onSurface,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      onTap: () {
                                        setState(() {
                                          _selectedMember = member;
                                          _memberSearchResults = [];
                                          _isMemberSearching = false;
                                          _memberSearchController.text =
                                              member.name;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ),
                          ] else
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppTheme.primary.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedMember!.name,
                                          style: const TextStyle(
                                            color: AppTheme.onSurface,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          "${_selectedMember!.type} Member",
                                          style: const TextStyle(
                                            color: AppTheme.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedMember = null;
                                        _memberSearchController.clear();
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: AppTheme.primary,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        const Text(
                          "PC TERKAIT",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.onSurfaceVariant,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.outlineVariant.withOpacity(0.3),
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedPcName,
                              hint: const Text(
                                'Pilih nomor PC...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                              ),
                              dropdownColor: AppTheme.surfaceContainerHigh,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.computer,
                                color: AppTheme.primary,
                                size: 16,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.onSurface,
                              ),
                              selectedItemBuilder: (BuildContext context) {
                                return [
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '— Pilih PC —',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  ...appState.stations.map((s) {
                                    return Align(
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primary
                                                  .withOpacity(0.1),
                                              border: Border.all(
                                                color: AppTheme.primary
                                                    .withOpacity(0.3),
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              "${s.name}",
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                                color: AppTheme.primary,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            "${s.zone}",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: AppTheme.primary,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            "${s.status.name}",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: AppTheme.primary,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ];
                              },
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text(
                                    '— Tidak pilih PC —',
                                    style: TextStyle(
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                ...appState.stations.map((s) {
                                  String statusLabel = '';
                                  Color statusColor = AppTheme.onSurface;

                                  if (s.status == PCStatus.maintenance) {
                                    statusLabel = '  •  Maintenance';
                                    statusColor = AppTheme.error;
                                  } else if (s.status == PCStatus.active) {
                                    statusLabel = '  •  Digunakan';
                                    statusColor = AppTheme.onSurfaceVariant;
                                  } else {
                                    statusLabel = '  •  Tersedia';
                                    statusColor = AppTheme.tertiary;
                                  }

                                  return DropdownMenuItem(
                                    enabled: s.status != PCStatus.maintenance,
                                    value: s.name,
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.1),
                                            border: Border.all(
                                              color: statusColor.withOpacity(
                                                0.3,
                                              ),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            s.name,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              color: statusColor,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${s.zone}$statusLabel',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: statusColor.withOpacity(
                                                0.7,
                                              ),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                              onChanged: (val) =>
                                  setState(() => _selectedPcName = val),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Scrollable list if too many items
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 200),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: cart.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildCartItem(
                                  cart[index],
                                  context,
                                  appState,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bottom Focus Details
                  Container(
                    color: AppTheme.surfaceContainerLowest.withOpacity(0.4),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "FOKUS TRANSAKSI",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primary,
                                  letterSpacing: 2.0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    currencyFormat.format(totalPrice),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    "Rp 0 billing",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "${currencyFormat.format(totalPrice)} barang",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            appState.checkout(
                              paymentMethod: 'Pending',
                              pcName: _selectedPcName ?? '-',
                              customerName: _isGuestSelected
                                  ? 'Pelanggan Umum'
                                  : (_selectedMember?.name ??
                                      'Pelanggan Umum'),
                              memberType: _isGuestSelected ? 'Guest' : 'Member',
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              border: Border.all(
                                color: AppTheme.primary.withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.payments,
                                  color: AppTheme.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "PROSES",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.primary,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(
    CartItem item,
    BuildContext context,
    AppState appState,
  ) {
    final currencyFormat = appState.currencyFormat;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.secondaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.2)),
          ),
          clipBehavior: Clip.antiAlias,
          child: item.product.image.isNotEmpty
              ? Image.network(
                  item.product.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Text(
                    item.product.title.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.secondary,
                    ),
                  ),
                )
              : Text(
                  item.product.title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.secondary,
                  ),
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    Text(
                      item.product.category,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormat.format(item.product.price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.outlineVariant.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              appState.updateCartQuantity(item.product.id, -1),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            color: Colors.transparent,
                            child: const Icon(
                              Icons.remove,
                              size: 14,
                              color: AppTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            "${item.quantity}",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.onSurface,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              appState.updateCartQuantity(item.product.id, 1),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            color: Colors.transparent,
                            child: const Icon(
                              Icons.add,
                              size: 14,
                              color: AppTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => appState.removeFromCart(item.product.id),
                    icon: const Icon(Icons.delete_outline, size: 14),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 0,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecapStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _RecapStat({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: isHighlight
                ? const Color(0xFFCEB9FF)
                : AppTheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isHighlight ? const Color(0xFFCEB9FF) : AppTheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _AccountTransactionTile extends StatefulWidget {
  final FrontlinerShiftSummary summary;
  final String shiftNumber;

  const _AccountTransactionTile({
    required this.summary,
    required this.shiftNumber,
  });

  @override
  State<_AccountTransactionTile> createState() =>
      _AccountTransactionTileState();
}

class _AccountTransactionTileState extends State<_AccountTransactionTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _isExpanded
            ? AppTheme.surfaceContainerLow
            : AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: widget.summary.avatarColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.summary.initials,
                          style: TextStyle(
                            color: widget.summary.textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "#Shift ${widget.shiftNumber} ",
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                widget.summary.name,
                                style: const TextStyle(
                                  color: AppTheme.onSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(widget.summary.totalAmount)} (${widget.summary.transactionCount} Transaksi)",
                            style: const TextStyle(
                              color: AppTheme.onSurfaceVariant,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
              ),
              child: Column(
                children: [
                  ...widget.summary.transactions.map(
                    (tx) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTransactionItem(
                        id: tx.id,
                        date: tx.date,
                        memberType: tx.memberType,
                        paymentMethod: tx.paymentMethod,
                        pcName: tx.pcName,
                        items: tx.items
                            .map(
                              (item) => {
                                "name": item.name,
                                "price": NumberFormat.currency(
                                  locale: 'id_ID',
                                  symbol: 'Rp ',
                                  decimalDigits: 0,
                                ).format(item.price),
                              },
                            )
                            .toList(),
                        total: NumberFormat.currency(
                          locale: 'id_ID',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(tx.total),
                        color: widget.summary.avatarColor,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: AppTheme.primary.withOpacity(0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {},
                      child: const Text(
                        "Load More Transactions",
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem({
    required String id,
    required String date,
    required String memberType,
    required String paymentMethod,
    required List<Map<String, String>> items,
    required String total,
    required Color color,
    required String pcName,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                id,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (pcName == '-' || pcName.toLowerCase() == 'tanpa pc')
                      ? AppTheme.surfaceContainerHighest
                      : AppTheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  (pcName == '-' || pcName.toLowerCase() == 'tanpa pc')
                      ? "TANPA PC"
                      : "PC: $pcName",
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: (pcName == '-' || pcName.toLowerCase() == 'tanpa pc')
                        ? AppTheme.onSurfaceVariant
                        : AppTheme.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppTheme.onSurface),
              const SizedBox(width: 4),
              Text(
                "Shift #${widget.shiftNumber}, $date",
                style: const TextStyle(fontSize: 12, color: AppTheme.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: color.withOpacity(0.3), width: 2),
              ),
            ),
            child: Row(
              children: [
                Text(
                  "$memberType: ",
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  paymentMethod,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item['name']!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    item['price']!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppTheme.outlineVariant.withOpacity(0.2),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  total,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftRecapCard extends StatefulWidget {
  final ShiftData shiftData;

  const _ShiftRecapCard({super.key, required this.shiftData});

  @override
  State<_ShiftRecapCard> createState() => _ShiftRecapCardState();
}

class _ShiftRecapCardState extends State<_ShiftRecapCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currencyFormat = appState.currencyFormat;
    final shiftData = widget.shiftData;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest.withOpacity(0.5),
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.outlineVariant.withOpacity(0.1),
                ),
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shiftData.isNotStarted
                          ? "Rekap transaksi per akun - Belum dimulai"
                          : "Rekap transaksi per akun - shift ${shiftData.shiftNumber}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      shiftData.isNotStarted
                          ? "Menunggu shift dimulai"
                          : "${shiftData.operatorName} • ${shiftData.dateString}",
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                    if (!shiftData.isNotStarted) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 10,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${_formatTime(shiftData.startTime)} - ${_formatTime(shiftData.endTime)}",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: const BoxDecoration(
                              color: AppTheme.onSurfaceVariant,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Durasi: ${_formatDuration(shiftData.workDuration)}",
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                if (shiftData.isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      "LIVE",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _RecapStat(
                      label: "TOTAL TRANSAKSI",
                      value: shiftData.totalTransactions.toString(),
                    ),
                    const _RecapStat(label: "TOTAL SHIFT", value: "1"),
                    _RecapStat(
                      label: "TOTAL AKUN",
                      value: shiftData.totalAccounts.toString(),
                    ),
                    _RecapStat(
                      label: "OMZET SHIFT",
                      value: currencyFormat.format(shiftData.totalOmzet),
                      isHighlight: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ...shiftData.frontliners.map(
                  (frontliner) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _AccountTransactionTile(
                      summary: frontliner,
                      shiftNumber: shiftData.shiftNumber,
                    ),
                  ),
                ),
                if (shiftData.isEnded) ...[
                  const Divider(color: Colors.white10, height: 32),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "REKAP AKHIR SHIFT",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.tertiary,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Icon(
                            _isExpanded ? Icons.expand_less : Icons.expand_more,
                            color: AppTheme.tertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isExpanded) ...[
                    const SizedBox(height: 16),
                    _recapRow(
                      'Mulai',
                      shiftData.startTime != null
                          ? DateFormat(
                              'HH:mm, d MMM',
                            ).format(shiftData.startTime!)
                          : '-',
                    ),
                    _recapRow(
                      'Selesai',
                      shiftData.endTime != null
                          ? DateFormat(
                              'HH:mm, d MMM',
                            ).format(shiftData.endTime!)
                          : '-',
                    ),
                    _recapRow(
                      'Jam Kerja',
                      '${shiftData.workDuration.inHours} jam ${shiftData.workDuration.inMinutes % 60} menit',
                    ),
                    const SizedBox(height: 12),
                    _recapRow(
                      'Uang Awal',
                      currencyFormat.format(shiftData.openingCash),
                      valueColor: AppTheme.onSurface,
                    ),
                    _recapRow(
                      'Total Penjualan',
                      currencyFormat.format(shiftData.totalOmzet),
                      valueColor: AppTheme.tertiary,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: shiftData.cashDifference >= 0
                            ? AppTheme.tertiary.withOpacity(0.1)
                            : AppTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _recapRow(
                        'Selisih',
                        (shiftData.cashDifference >= 0 ? '+' : '') +
                            currencyFormat.format(shiftData.cashDifference),
                        valueColor: shiftData.cashDifference >= 0
                            ? AppTheme.tertiary
                            : AppTheme.error,
                        isBold: true,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recapRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: valueColor ?? AppTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return "Sekarang";
    return DateFormat('HH:mm').format(dt);
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) {
      return "${d.inHours}j ${d.inMinutes % 60}m";
    }
    return "${d.inMinutes}m";
  }
}
