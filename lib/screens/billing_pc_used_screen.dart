import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../app_state.dart';
import '../models.dart';

class BillingPcUsedScreen extends StatefulWidget {
  final String pcName;
  final String zoneType;

  const BillingPcUsedScreen({
    super.key,
    required this.pcName,
    this.zoneType = 'VIP',
  });

  @override
  State<BillingPcUsedScreen> createState() => _BillingPcUsedScreenState();
}

class _BillingPcUsedScreenState extends State<BillingPcUsedScreen> {
  Timer? _localTimer;

  @override
  void initState() {
    super.initState();
    // Local timer only for UI countdown updates to avoid app-wide rebuilds
    _localTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });

    // Listen to AppState for session termination
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().addListener(_onAppStateChanged);
    });
  }

  void _onAppStateChanged() {
    if (!mounted) return;
    final appState = context.read<AppState>();
    final station = appState.stations.firstWhere(
      (s) => s.name == widget.pcName,
      orElse: () => PCStation(name: widget.pcName, zone: widget.zoneType),
    );

    // If session is gone, pop safely from listener, not from build
    if (station.activeSession == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _localTimer?.cancel();
    // Clean up listener
    context.read<AppState>().removeListener(_onAppStateChanged);
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final station = appState.stations.firstWhere(
      (s) => s.name == widget.pcName,
      orElse: () => PCStation(name: widget.pcName, zone: widget.zoneType),
    );
    final session = station.activeSession;

    // Show empty scaffold if session is null while listener is processing pop
    if (session == null) {
      return const Scaffold();
    }

    final currencyFormat = appState.currencyFormat;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 24,
          left: 16,
          right: 16,
          bottom: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 16),
            _buildBillingTier(),
            const SizedBox(height: 16),
            _buildActivePackage(session, currencyFormat),
            const SizedBox(height: 16),
            _buildCustomerSection(session),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(context, appState),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: const Color(0xFF091328).withOpacity(0.8),
            child: SafeArea(
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.primary),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "SESSION DETAILS",
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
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

  Widget _buildHeaderSection() {
    final isVvip = widget.zoneType == 'VVIP';
    final accentColor = isVvip ? AppTheme.secondary : AppTheme.primary;
    final accentContainer = isVvip
        ? AppTheme.secondaryContainer
        : AppTheme.primaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withOpacity(0.1),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.pcName,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.onSurface,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          widget.zoneType,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.outlineVariant.withOpacity(0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.secondary,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.secondary.withOpacity(0.8),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Status: ",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                    const Text(
                      "pembayaran diproses di kasir",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillingTier() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppTheme.primary, width: 4),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.desktop_mac,
              color: AppTheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "ZONA ASLI SISTEM",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.zoneType,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivePackage(
    BillingSession? session,
    NumberFormat currencyFormat,
  ) {
    final pkg = session?.package;
    final packageName = pkg?.name ?? 'Unknown Package';
    final bill = session?.estimatedBill ?? 0;

    final isVvip = widget.zoneType == 'VVIP';
    final accentColor = isVvip ? AppTheme.secondary : AppTheme.primary;

    // Extract active period from description if exists (e.g. "10:00 - 12:00")
    String activePeriod = "-- : --";
    if (pkg != null && pkg.description.contains("•")) {
      final parts = pkg.description.split("•");
      if (parts.length > 1) activePeriod = parts[1].trim();
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor.withOpacity(0.05), Colors.transparent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Column(
            children: [
              // Package Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer, color: accentColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      packageName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: AppTheme.outlineVariant.withOpacity(0.1),
              ),

              // Bento Grid Section
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    // Main Remaining Time (Hero Metric)
                    _buildHeroMetricCard(
                      session?.isPrepaid == true
                          ? "SISA WAKTU (REMAINING)"
                          : "WAKTU BERJALAN (ELAPSED)",
                      session?.isPrepaid == true
                          ? _formatDuration(session?.remaining ?? Duration.zero)
                          : _formatDuration(session?.elapsed ?? Duration.zero),
                      accentColor,
                    ),
                    const SizedBox(height: 8),

                    // Secondary Metrics Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricBox(
                            "DURASI PAKET",
                            pkg?.duration != null
                                ? "${pkg!.duration!.inHours} jam"
                                : "Per Jam",
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildMetricBox("MASA AKTIF", activePeriod),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Bill Metric (Hero Metric 2)
                    _buildBillHeroCard(
                      "TAGIHAN SEMENTARA",
                      currencyFormat.format(bill),
                      AppTheme.tertiary,
                    ),

                    // POS Items Section
                    if (session != null && session.orderedItems.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildOrderedItemsList(session, currencyFormat),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderedItemsList(
    BillingSession session,
    NumberFormat currencyFormat,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 14,
                color: AppTheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                "PESANAN POS (ITEMS)",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...session.orderedItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${item.quantity}x ${item.product.title}",
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.onSurface,
                    ),
                  ),
                  Text(
                    currencyFormat.format(item.subtotal),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetricCard(String title, String value, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 200,
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, color, Colors.transparent],
                ),
              ),
            ),
          ),
          Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: -1.5,
                  shadows: [
                    Shadow(color: color.withOpacity(0.3), blurRadius: 12),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillHeroCard(String title, String value, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.1),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Rp",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    value.replaceAll("Rp", "").trim(),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: -0.5,
                      shadows: [
                        Shadow(color: color.withOpacity(0.3), blurRadius: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSection(BillingSession? session) {
    final customerName = session?.customerName ?? 'Pelanggan Umum';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "PELANGGAN TERHUBUNG",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    customerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Container(
          //   decoration: BoxDecoration(
          //     color: AppTheme.surfaceContainerHighest,
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: IconButton(
          //     onPressed: () {},
          //     icon: const Icon(
          //       Icons.history,
          //       color: AppTheme.onSurfaceVariant,
          //       size: 20,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, AppState appState) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow.withOpacity(0.95),
        border: Border(
          top: BorderSide(color: AppTheme.outlineVariant.withOpacity(0.1)),
        ),
      ),
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ElevatedButton(
            onPressed: () {
              // Just call the state method, the listener in initState will handle the pop
              appState.endBillingSession(widget.pcName);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: AppTheme.onPrimary,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.point_of_sale, size: 22),
                SizedBox(width: 12),
                Text(
                  "AKHIRI & KIRIM KE KASIR",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
