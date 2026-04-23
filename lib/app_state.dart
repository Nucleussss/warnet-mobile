import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'theme.dart';

/// AppState — Single source of truth for all app data.
///
/// When integrating with a backend, replace the dummy data initialization
/// with API calls inside the `fetch*()` methods. All screens will
/// automatically reflect the new data via `notifyListeners()`.
class AppState extends ChangeNotifier {
  // ============================================================
  // CURRENCY FORMATTER (shared utility)
  // ============================================================
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  AppState() {
    _startGlobalTimer();
  }

  // ============================================================
  // GLOBAL TIMER (Auto-monitor sessions)
  // ============================================================
  Timer? _globalTimer;

  void _startGlobalTimer() {
    _globalTimer?.cancel();
    _globalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkAutoEndSessions();
    });
  }

  void _checkAutoEndSessions() {
    bool sessionEnded = false;
    final List<String> toEnd = [];

    for (final station in _stations) {
      if (station.status == PCStatus.active && station.activeSession != null) {
        final session = station.activeSession!;
        if (session.isPrepaid) {
          final remaining = session.remaining ?? Duration.zero;
          if (remaining <= Duration.zero) {
            toEnd.add(station.name);
          }
        }
      }
    }

    if (toEnd.isNotEmpty) {
      for (final pcName in toEnd) {
        endBillingSession(pcName, notify: false);
      }
      sessionEnded = true;
    }

    // Only notify app-wide if a session actually ended.
    // Individual screens can use local timers for countdowns to save CPU.
    if (sessionEnded) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _globalTimer?.cancel();
    super.dispose();
  }

  // ============================================================
  // USER PROFILE
  // ============================================================
  final UserProfile _currentUser = UserProfile(
    id: 'USR001',
    name: 'Ridho Exceptionist',
    role: 'Pemilik',
    avatarUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuA6_x0kLfUNOIvRB3u13L6CvrH6mJQwrS6ZUYMhcH03foyMTj0PQniRuLKJzQbUkncwJaw3jYxQrlGeqllqiZmT2JV53bG8buKZItJNgqRvDgTY9E967Metvf9DzJ03k76G38iwLQ7BAQ7W84uwqM0pUTplnWm83jT8MHPtkkLgZpaGLHPO97TiRDky-iAAgLakLg3hgq1vOKUJmRXaZrllqs96HWKtYR6j8xv2i2Es7nTteySTzqdEVm38aG1NdNryrZSWce1JDLzW',
  );

  UserProfile get currentUser => _currentUser;

  // ============================================================
  // SHIFT DATA
  // ============================================================
  late ShiftData _currentShift = _buildDummyShiftData();
  final List<ShiftData> _pastShifts = [];

  ShiftData get currentShift => _currentShift;

  /// Returns up to 3 recent shifts (current active/unstarted + up to 2 past shifts)
  List<ShiftData> get recentShifts {
    final recent = <ShiftData>[_currentShift];
    recent.addAll(_pastShifts.take(2));
    return recent;
  }

  // Computed getters from shift
  bool get isShiftActive => _currentShift.isActive;
  int get todayRevenue => _currentShift.totalOmzet;
  int get totalTransactions => _currentShift.totalTransactions;

  /// Start a new shift with an opening cash amount.
  void startShift({
    required int openingCash,
    String operatorName = 'Operator',
  }) {
    final now = DateTime.now();
    final shiftNumber = _nextShiftNumber();

    final initialFrontliner = FrontlinerShiftSummary(
      initials: operatorName.isNotEmpty ? operatorName[0].toUpperCase() : 'O',
      name: operatorName,
      avatarColor: AppTheme.primary,
      textColor: AppTheme.primary,
      transactions: [],
    );

    _currentShift = ShiftData(
      shiftNumber: shiftNumber,
      operatorName: operatorName,
      dateString: DateFormat('d MMM yyyy, HH:mm').format(now),
      frontliners: [initialFrontliner],
      startTime: now,
      openingCash: openingCash,
    );
    notifyListeners();
  }

  String _nextShiftNumber() {
    final n = int.tryParse(_currentShift.shiftNumber) ?? 0;
    return (n + 1).toString().padLeft(3, '0');
  }

  /// End the current shift, mark endTime, save to history, and reset currentShift.
  void endShift() {
    _currentShift.endTime = DateTime.now();
    _pastShifts.insert(0, _currentShift);

    _currentShift = ShiftData(
      shiftNumber: _currentShift.shiftNumber,
      operatorName: '',
      dateString: '',
      frontliners: [],
    );
    notifyListeners();
  }

  // ============================================================
  // PRODUCTS & CATALOG FILTER
  // ============================================================
  late List<Product> _products = _buildDummyProducts();

  List<Product> get products => List.unmodifiable(_products);

  String _searchQuery = '';
  String _selectedCategory = 'ALL';

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<String> get availableCategories {
    final cats = _products.map((p) => p.category).toSet().toList();
    cats.sort();
    return ['ALL', ...cats];
  }

  List<Product> get filteredProducts {
    return _products.where((p) {
      final matchQuery =
          _searchQuery.isEmpty ||
          p.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchCategory =
          _selectedCategory == 'ALL' || p.category == _selectedCategory;
      return matchQuery && matchCategory;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ============================================================
  // CART
  // ============================================================
  final List<CartItem> _cart = [];

  List<CartItem> get cart => List.unmodifiable(_cart);

  int get totalCartItems => _cart.fold(0, (sum, item) => sum + item.quantity);
  int get totalCartPrice => _cart.fold(0, (sum, item) => sum + item.subtotal);

  void addToCart(Product product) {
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cart[index].quantity++;
    } else {
      _cart.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void updateCartQuantity(String productId, int delta) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _cart[index].quantity += delta;
      if (_cart[index].quantity <= 0) {
        _cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  /// Checkout: creates a PendingBilling entry (waiting for cashier to confirm).
  void checkout({
    required String paymentMethod,
    String memberType = 'Guest',
    String pcName = '-',
    String customerName = 'Pelanggan Umum',
  }) {
    if (_cart.isEmpty) return;

    final now = DateTime.now();

    // 1. Merge with existing unpaid billing or create new
    final txId =
        'POS-${DateFormat('yyyyMMddHHmmss').format(now)}-${now.millisecond}';

    final items = _cart
        .map(
          (c) => TransactionItemRecord(
            name: '${c.quantity}x ${c.product.title}',
            price: c.subtotal,
          ),
        )
        .toList();

    // Use helper to merge or add
    final finalCustomerName = (customerName != 'Pelanggan Umum')
        ? customerName
        : (pcName != '-' ? _getCustomerNameForPc(pcName) : customerName);

    _addOrMergePendingBilling(
      PendingBilling(
        id: txId,
        pcName: pcName,
        customerName: finalCustomerName,
        items: items,
        total: totalCartPrice,
        createdAt: now,
      ),
    );

    _cart.clear();
    notifyListeners();
  }

  String _getCustomerNameForPc(String pcName) {
    // Check pending billings first (most recent specific name)
    final existing = _pendingBillings.firstWhere(
      (b) => b.pcName == pcName && b.isUnpaid,
      orElse: () => PendingBilling(
        id: '',
        pcName: '',
        customerName: 'Pelanggan Umum',
        items: [],
        total: 0,
        createdAt: DateTime.now(),
      ),
    );
    if (existing.id.isNotEmpty && existing.customerName != 'Pelanggan Umum') {
      return existing.customerName;
    }

    // Then check active sessions
    final stationIndex = _stations.indexWhere((s) => s.name == pcName);
    if (stationIndex >= 0 && _stations[stationIndex].activeSession != null) {
      return _stations[stationIndex].activeSession!.customerName;
    }

    return 'Pelanggan Umum';
  }


  void _addOrMergePendingBilling(PendingBilling newBilling) {
    // Priority 1: If a specific member is identified, merge all their bills together
    // regardless of which PC was selected.
    if (newBilling.customerName != 'Pelanggan Umum') {
      final index = _pendingBillings.indexWhere(
        (b) => b.customerName == newBilling.customerName && b.isUnpaid,
      );
      if (index >= 0) {
        final existing = _pendingBillings[index];
        existing.items.addAll(newBilling.items);
        existing.total += newBilling.total;
        // Update PC if the existing entry didn't have one
        if (existing.pcName == '-' && newBilling.pcName != '-') {
          existing.pcName = newBilling.pcName;
        }
        return;
      }
    }

    // Priority 2: If same PC, merge regardless of customer name
    if (newBilling.pcName != '-') {
      final index = _pendingBillings.indexWhere(
        (b) => b.pcName == newBilling.pcName && b.isUnpaid,
      );
      if (index >= 0) {
        final existing = _pendingBillings[index];
        existing.items.addAll(newBilling.items);
        existing.total += newBilling.total;
        // Upgrade anonymous billing to a named one
        if (existing.customerName == 'Pelanggan Umum' &&
            newBilling.customerName != 'Pelanggan Umum') {
          existing.customerName = newBilling.customerName;
        }
        return;
      }
    }

    // No match found: create a new entry
    _pendingBillings.add(newBilling);
  }


  /// Kasir confirms payment → move to shift transaction records.
  void confirmPayment(String pendingId, {String paymentMethod = 'Tunai'}) {
    final index = _pendingBillings.indexWhere((b) => b.id == pendingId);
    if (index < 0) return;

    final billing = _pendingBillings[index];
    billing.status = PendingBillingStatus.paid;

    final now = DateTime.now();
    final record = TransactionRecord(
      id: billing.id,
      date: DateFormat('d MMM, HH.mm').format(now),
      memberType: 'Guest',
      paymentMethod: paymentMethod,
      items: billing.items,
      total: billing.total,
      pcName: billing.pcName,
    );

    if (_currentShift.frontliners.isNotEmpty) {
      _currentShift.frontliners.first.transactions.add(record);
    }
    notifyListeners();
  }

  /// Kasir cancels (void) a pending billing.
  void cancelBilling(String pendingId) {
    final index = _pendingBillings.indexWhere((b) => b.id == pendingId);
    if (index >= 0) {
      _pendingBillings[index].status = PendingBillingStatus.cancelled;
      notifyListeners();
    }
  }

  // ============================================================
  // PENDING BILLINGS
  // ============================================================
  final List<PendingBilling> _pendingBillings = [];

  List<PendingBilling> get pendingBillings => List.unmodifiable(
    _pendingBillings
        .where((b) => b.status == PendingBillingStatus.unpaid)
        .toList(),
  );

  // ============================================================
  // PC STATIONS
  // ============================================================
  late List<PCStation> _stations = _buildDummyStations();

  List<PCStation> get stations => List.unmodifiable(_stations);

  List<PCStation> get vipStations =>
      _stations.where((s) => s.zone == 'VIP').toList();
  List<PCStation> get vvipStations =>
      _stations.where((s) => s.zone == 'VVIP').toList();

  int get activeSessionCount =>
      _stations.where((s) => s.status == PCStatus.active).length;
  int get availableStationCount =>
      _stations.where((s) => s.status == PCStatus.ready).length;
  int get maintenanceCount =>
      _stations.where((s) => s.status == PCStatus.maintenance).length;
  int get totalStationCount => _stations.length;
  double get occupancyPercent =>
      totalStationCount > 0 ? activeSessionCount / totalStationCount : 0;

  int get revenuePerHour {
    int total = 0;
    for (final s in _stations) {
      if (s.activeSession != null) {
        total += s.activeSession!.package.pricePerUnit;
      }
    }
    return total;
  }

  void startBillingSession(
    String stationName,
    BillingPackage package, {
    String customerName = 'Pelanggan Umum',
    String customerType = 'Guest',
  }) {
    final index = _stations.indexWhere((s) => s.name == stationName);
    if (index >= 0) {
      _stations[index].status = PCStatus.active;
      _stations[index].activeSession = BillingSession(
        id: 'BIL-${DateFormat('yyyyMMddHHmmss').format(DateTime.now())}-${stationName.replaceAll('-', '')}',
        package: package,
        startTime: DateTime.now(),
        customerName: customerName,
        customerType: customerType,
      );
      notifyListeners();
    }
  }

  void addItemToSession(
    String stationName,
    Product product, {
    bool notify = true,
  }) {
    final index = _stations.indexWhere((s) => s.name == stationName);
    if (index >= 0 && _stations[index].activeSession != null) {
      final session = _stations[index].activeSession!;
      final itemIndex = session.orderedItems.indexWhere(
        (item) => item.product.id == product.id,
      );

      if (itemIndex >= 0) {
        session.orderedItems[itemIndex].quantity++;
      } else {
        session.orderedItems.add(CartItem(product: product));
      }
      if (notify) notifyListeners();
    }
  }

  void endBillingSession(String stationName, {bool notify = true}) {
    final index = _stations.indexWhere((s) => s.name == stationName);
    if (index >= 0 && _stations[index].activeSession != null) {
      final session = _stations[index].activeSession!;
      final totalBill = session.estimatedBill;

      // Create transaction items list
      final items = <TransactionItemRecord>[];

      // Add PC package item
      final timeCost = session.isPrepaid
          ? session.package.pricePerUnit
          : ((session.elapsed.inSeconds / 3600) * session.package.pricePerUnit)
                .ceil();

      items.add(
        TransactionItemRecord(
          name: 'Billing: ${session.package.name}',
          price: timeCost,
        ),
      );

      // Add POS items
      for (final item in session.orderedItems) {
        items.add(
          TransactionItemRecord(
            name: '${item.quantity}x ${item.product.title}',
            price: item.subtotal,
          ),
        );
      }

      // Add to pending billings for cashier (using merge helper)
      _addOrMergePendingBilling(
        PendingBilling(
          id: session.id,
          pcName: stationName,
          customerName: session.customerName,
          items: items,
          total: totalBill,
          createdAt: DateTime.now(),
        ),
      );

      _stations[index].status = PCStatus.ready;
      _stations[index].activeSession = null;
      if (notify) notifyListeners();
    }
  }

  // ============================================================
  // BILLING PACKAGES
  // ============================================================
  late final List<BillingPackage> _packages = _buildDummyPackages();

  List<BillingPackage> get packages => List.unmodifiable(_packages);

  // ============================================================
  // BACKEND INTEGRATION PLACEHOLDERS
  // ============================================================

  Future<void> fetchShiftData() async {
    _currentShift = _buildDummyShiftData();
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _products = _buildDummyProducts();
    notifyListeners();
  }

  Future<void> fetchStations() async {
    _stations = _buildDummyStations();
    notifyListeners();
  }

  // ============================================================
  // MEMBERS
  // ============================================================
  final List<AppMember> _members = [
    AppMember(
      id: 'MBR001',
      name: 'Budi Santoso',
      email: 'budi@gmail.com',
      phone: '081234567890',
      type: 'Gold',
      balance: 50000,
    ),
    AppMember(
      id: 'MBR002',
      name: 'Siti Aminah',
      email: 'siti@yahoo.com',
      phone: '085678901234',
      type: 'Diamond',
      balance: 150000,
    ),
    AppMember(
      id: 'MBR003',
      name: 'Agus Setiawan',
      email: 'agus@outlook.com',
      phone: '082134567812',
      type: 'Regular',
      balance: 10000,
    ),
    AppMember(
      id: 'MBR004',
      name: 'Dewi Lestari',
      email: 'dewi@gmail.com',
      phone: '089876543210',
      type: 'Regular',
      balance: 5000,
    ),
  ];

  List<AppMember> get members => List.unmodifiable(_members);

  List<AppMember> searchMembers(String query) {
    if (query.isEmpty) return [];
    final q = query.toLowerCase();
    return _members.where((AppMember m) {
      return m.name.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.phone.contains(q);
    }).toList();
  }

  /// Fetch all data at once (useful on app start).
  Future<void> fetchAll() async {
    await Future.wait([fetchShiftData(), fetchProducts(), fetchStations()]);
  }

  // ============================================================
  // DUMMY DATA BUILDERS
  // ============================================================

  ShiftData _buildDummyShiftData() {
    return ShiftData(
      shiftNumber: '000',
      operatorName: '',
      dateString: '',
      frontliners: [],
    );
  }

  List<Product> _buildDummyProducts() {
    return [
      Product(
        id: '1',
        title: 'Cyber Burger Max',
        image:
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
        stock: 12,
        tag: 'Bestseller',
        price: 125000,
        stockColor: AppTheme.tertiary,
        category: 'Makanan',
      ),
      Product(
        id: '2',
        title: 'Neon Glow Soda',
        image:
            'https://images.unsplash.com/photo-1622483767028-3f66f34aef97?auto=format&fit=crop&q=80&w=800',
        stock: 48,
        tag: 'Icy Cold',
        price: 45000,
        stockColor: AppTheme.tertiary,
        category: 'Minuman',
      ),
      Product(
        id: '3',
        title: 'Overload Ramen',
        image:
            'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&q=80&w=800',
        stock: 5,
        tag: 'Limited',
        price: 105000,
        stockColor: AppTheme.error,
        category: 'Makanan',
      ),
      Product(
        id: '4',
        title: 'Tisu Mini',
        image: '',
        stock: 99,
        tag: 'Lainnya',
        price: 6000,
        stockColor: AppTheme.tertiary,
        category: 'Lainnya',
      ),
    ];
  }

  List<BillingPackage> _buildDummyPackages() {
    return [
      BillingPackage(
        id: 'PKG01',
        name: 'Paket 10 Jam',
        description: '10 jam • Berlaku saat dipakai',
        pricePerUnit: 45000,
        icon: Icons.schedule,
        color: AppTheme.onSurface,
        duration: const Duration(hours: 10),
      ),
      BillingPackage(
        id: 'PKG02',
        name: 'Paket 5 Jam',
        description: '5 jam • Berlaku saat dipakai',
        pricePerUnit: 25000,
        icon: Icons.schedule,
        color: AppTheme.onSurface,
        duration: const Duration(hours: 5),
      ),
      BillingPackage(
        id: 'PKG03',
        name: 'Reguler',
        description: 'Per jam • 08:00 - 22:00',
        pricePerUnit: 6000,
        icon: Icons.update,
        color: AppTheme.primary,
      ),
      BillingPackage(
        id: 'PKG04',
        name: 'Weekend',
        description: 'Per jam • 08:00 - 23:00',
        pricePerUnit: 8000,
        icon: Icons.update,
        color: AppTheme.onSurface,
      ),
      BillingPackage(
        id: 'PKG05',
        name: 'Night Owl',
        description: 'Per jam • 22:00 - 06:00',
        pricePerUnit: 4000,
        icon: Icons.dark_mode,
        color: const Color(0xFFCEB9FF),
      ),
      BillingPackage(
        id: 'PKG06',
        name: 'Happy Hour',
        description: '1 jam • 10:00 - 12:00',
        pricePerUnit: 3000,
        icon: Icons.celebration,
        color: AppTheme.tertiary,
      ),
      BillingPackage(
        id: 'PKG07',
        name: 'Member Diskon',
        description: 'Per jam • Berlaku saat dipakai',
        pricePerUnit: 5000,
        icon: Icons.workspace_premium,
        color: AppTheme.primary,
      ),
    ];
  }

  List<PCStation> _buildDummyStations() {
    final List<PCStation> result = [];

    for (int i = 1; i <= 10; i++) {
      final name = 'PC-A$i';
      PCStatus status;
      BillingSession? session;

      if (i == 4 || i == 11) {
        status = PCStatus.maintenance;
      } else if (i % 3 == 0 || i % 7 == 0) {
        status = PCStatus.ready;
      } else {
        status = PCStatus.active;
        // Cycle through different packages for testing
        final pkgIndex = (i % 3); // 0: 10H, 1: 5H, 2: Reguler
        session = BillingSession(
          id: 'BIL-VIP-$i',
          package: _buildDummyPackages()[pkgIndex],
          startTime: DateTime.now().subtract(Duration(minutes: 30 + i * 12)),
          customerName: i % 2 == 0 ? 'Member #$i' : 'Pelanggan Umum',
          customerType: i % 2 == 0 ? 'Member' : 'Guest',
        );
      }

      result.add(
        PCStation(
          name: name,
          zone: 'VIP',
          status: status,
          activeSession: session,
        ),
      );
    }

    for (int i = 1; i <= 10; i++) {
      final name = 'PC-V$i';
      PCStatus status;
      BillingSession? session;

      if (i == 4 || i == 11) {
        status = PCStatus.maintenance;
      } else if (i % 3 == 0 || i % 7 == 0) {
        status = PCStatus.ready;
      } else {
        status = PCStatus.active;
        // Use index 0 (10 Jam) for VVIP to show countdown
        session = BillingSession(
          id: 'BIL-VVIP-$i',
          package: _buildDummyPackages()[0],
          startTime: DateTime.now().subtract(Duration(minutes: 45 + i * 8)),
          customerName: i % 2 == 0 ? 'VIP Member #$i' : 'Pelanggan Umum',
          customerType: i % 2 == 0 ? 'Member' : 'Guest',
        );
      }

      result.add(
        PCStation(
          name: name,
          zone: 'VVIP',
          status: status,
          activeSession: session,
        ),
      );
    }

    return result;
  }
}
