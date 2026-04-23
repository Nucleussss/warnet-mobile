import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../app_state.dart';
import '../models.dart';

class BillingPcReadyScreen extends StatefulWidget {
  final String pcName;
  final String zoneType;

  const BillingPcReadyScreen({
    super.key,
    required this.pcName,
    this.zoneType = 'VIP',
  });

  @override
  State<BillingPcReadyScreen> createState() => _BillingPcReadyScreenState();
}

class _BillingPcReadyScreenState extends State<BillingPcReadyScreen> {
  int _selectedPackageIndex = 2; // Default to Reguler
  final TextEditingController _searchController = TextEditingController();
  AppMember? _selectedMember;
  List<AppMember> _searchResults = [];
  bool _isSearching = false;
  bool _isGuestSelected = false; // Track if Guest option is picked

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query, AppState appState) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults = appState.searchMembers(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final packages = appState.packages;
    final currencyFormat = appState.currencyFormat;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 24,
          left: 16,
          right: 16,
          bottom: 120, // More space for bottom bar
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 24),
            _buildMemberSection(appState),
            const SizedBox(height: 24),
            _buildPackageList(packages, currencyFormat),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(
        context,
        appState,
        packages,
        currencyFormat,
      ),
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
                    "PILIH PAKET & PELANGGAN",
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

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.desktop_windows,
                    color: accentColor,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.pcName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.videogame_asset,
                        color: AppTheme.onSurfaceVariant,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isVvip ? "High-End Rig" : "Standard Rig",
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accentColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.stars, color: accentColor, size: 16),
                const SizedBox(width: 6),
                Text(
                  widget.zoneType,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberSection(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "TIPE PELANGGAN",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),

        // Pelanggan Umum Choice (Radio)
        InkWell(
          onTap: () {
            setState(() {
              _isGuestSelected = true;
              _selectedMember = null;
              _searchController.clear();
              _searchResults = [];
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _isGuestSelected
                  ? AppTheme.primary.withOpacity(0.1)
                  : AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isGuestSelected
                    ? AppTheme.primary
                    : AppTheme.outlineVariant.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Radio<bool>(
                  value: true,
                  groupValue: _isGuestSelected,
                  activeColor: AppTheme.primary,
                  onChanged: (val) {
                    setState(() {
                      _isGuestSelected = val!;
                      _selectedMember = null;
                      _searchController.clear();
                      _searchResults = [];
                    });
                  },
                ),
                const Icon(
                  Icons.person_outline,
                  color: AppTheme.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text(
                  "Pelanggan Umum (Guest)",
                  style: TextStyle(
                    color: AppTheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Member Choice (Radio-like trigger for search)
        InkWell(
          onTap: () {
            setState(() {
              _isGuestSelected = false;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: !_isGuestSelected
                  ? AppTheme.surfaceContainerHighest.withOpacity(0.1)
                  : AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: !_isGuestSelected
                    ? AppTheme.primary.withOpacity(0.5)
                    : AppTheme.outlineVariant.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Radio<bool>(
                  value: false,
                  groupValue: _isGuestSelected,
                  activeColor: AppTheme.primary,
                  onChanged: (val) {
                    setState(() {
                      _isGuestSelected = val!;
                    });
                  },
                ),
                const Icon(
                  Icons.card_membership,
                  color: AppTheme.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text(
                  "Cari Member",
                  style: TextStyle(
                    color: AppTheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (!_isGuestSelected) ...[
          const SizedBox(height: 16),
          if (_selectedMember == null) ...[
            TextField(
              controller: _searchController,
              onChanged: (q) => _onSearchChanged(q, appState),
              style: const TextStyle(color: AppTheme.onSurface),
              decoration: InputDecoration(
                hintText: "Nama, Email, atau No Telp",
                hintStyle: TextStyle(
                  color: AppTheme.onSurfaceVariant.withOpacity(0.5),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppTheme.onSurfaceVariant,
                ),
                filled: true,
                fillColor: AppTheme.surfaceContainerLowest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.outlineVariant.withOpacity(0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.outlineVariant.withOpacity(0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.primary.withOpacity(0.5),
                  ),
                ),
              ),
            ),
            if (_isSearching && _searchResults.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.outlineVariant.withOpacity(0.2),
                  ),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _searchResults.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: AppTheme.outlineVariant.withOpacity(0.1),
                  ),
                  itemBuilder: (context, index) {
                    final member = _searchResults[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primary.withOpacity(0.1),
                        child: Text(
                          member.name[0],
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(
                          color: AppTheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        "${member.type} • ${member.phone}",
                        style: const TextStyle(
                          color: AppTheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedMember = member;
                          _searchResults = [];
                          _isSearching = false;
                          _searchController.text = member.name;
                        });
                      },
                    );
                  },
                ),
              )
            else if (_isSearching && _searchController.text.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    "Member tidak ditemukan",
                    style: TextStyle(
                      color: AppTheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ] else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedMember!.name,
                          style: const TextStyle(
                            color: AppTheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "${_selectedMember!.type} Member • ${_selectedMember!.email}",
                          style: const TextStyle(
                            color: AppTheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedMember = null;
                        _searchController.clear();
                      });
                    },
                    icon: const Icon(
                      Icons.edit,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildPackageList(
    List<BillingPackage> packages,
    NumberFormat currencyFormat,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.local_offer, color: AppTheme.primary, size: 20),
            const SizedBox(width: 8),
            const Text(
              "PAKET TERSEDIA",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: AppTheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: packages.length,
          itemBuilder: (context, index) {
            final pkg = packages[index];
            final isSelected = _selectedPackageIndex == index;

            // Parse info baris dari description
            final infoParts = pkg.description.split(' • ');
            final infoLine1 = infoParts.isNotEmpty ? infoParts[0] : '';
            final infoLine2 = infoParts.length > 1 ? infoParts[1] : '';

            // Warna nama & harga sesuai package
            final nameColor = isSelected ? AppTheme.primary : pkg.color;
            final priceColor = isSelected ? AppTheme.primary : pkg.color;

            return GestureDetector(
              onTap: () => setState(() => _selectedPackageIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.surfaceVariant
                      : AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primary.withOpacity(0.3)
                        : Colors.transparent,
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.primary.withOpacity(0.1),
                            blurRadius: 15,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  children: [
                    // Gradient overlay saat terpilih
                    if (isSelected)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primary.withOpacity(0.05),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Kiri: nama + info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Nama paket + ikon check jika terpilih
                              Row(
                                children: [
                                  Icon(
                                    pkg.icon,
                                    size: 16,
                                    color: nameColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    pkg.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: nameColor,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: AppTheme.primary,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Baris info 1 (durasi/per jam)
                              if (infoLine1.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.update_outlined,
                                      size: 13,
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      infoLine1,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              // Baris info 2 (jadwal/validitas)
                              if (infoLine2.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule_outlined,
                                      size: 13,
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      infoLine2,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Kanan: harga
                        Text(
                          currencyFormat.format(pkg.pricePerUnit),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: priceColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    AppState appState,
    List<BillingPackage> packages,
    NumberFormat currencyFormat,
  ) {
    final selectedPkg = packages[_selectedPackageIndex];
    final isGuest = _isGuestSelected;
    final customerName = isGuest
        ? "Pelanggan Umum"
        : (_selectedMember?.name ?? "");
    final customerType = isGuest ? "Guest" : "Member";
    final canStart = isGuest || _selectedMember != null;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow.withOpacity(0.9),
            border: Border(
              top: BorderSide(color: AppTheme.outlineVariant.withOpacity(0.1)),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        customerName.isEmpty
                            ? "BELUM ADA PELANGGAN"
                            : customerName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: customerName.isEmpty
                              ? AppTheme.error
                              : AppTheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        selectedPkg.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: canStart
                      ? () {
                          appState.startBillingSession(
                            widget.pcName,
                            selectedPkg,
                            customerName: customerName,
                            customerType: customerType,
                          );
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Sesi Billing dimulai untuk $customerName di ${widget.pcName}",
                              ),
                              backgroundColor: AppTheme.primary,
                            ),
                          );
                        }
                      : null, // Disabled if no selection
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.onPrimary,
                    disabledBackgroundColor: AppTheme.surfaceContainerHighest,
                    disabledForegroundColor: AppTheme.onSurfaceVariant
                        .withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: canStart ? 8 : 0,
                    shadowColor: AppTheme.primary.withOpacity(0.5),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.power_settings_new, size: 18),
                      SizedBox(width: 8),
                      Text(
                        "MULAI SESI",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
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
    );
  }
}
