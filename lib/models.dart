import 'package:flutter/material.dart';

// ============================================================
// USER / AUTH MODELS
// ============================================================

class UserProfile {
  final String id;
  final String name;
  final String role; // "Pemilik", "Operator", "Kasir"
  final String avatarUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.role,
    this.avatarUrl = '',
  });
}

class AppMember {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String type; // "Regular", "Gold", "Diamond"
  final int balance;

  AppMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.type = 'Regular',
    this.balance = 0,
  });
}

// ============================================================
// PRODUCT / POS MODELS
// ============================================================

class Product {
  final String id;
  final String title;
  final String image;
  final int stock;
  final String tag;
  final int price;
  final Color stockColor;
  final String category;

  Product({
    required this.id,
    required this.title,
    required this.image,
    required this.stock,
    required this.tag,
    required this.price,
    required this.stockColor,
    required this.category,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  int get subtotal => product.price * quantity;
}

// ============================================================
// TRANSACTION MODELS
// ============================================================

class TransactionItemRecord {
  final String name;
  final int price;

  TransactionItemRecord({required this.name, required this.price});
}

class TransactionRecord {
  final String id;
  final String date;
  final String memberType;
  final String paymentMethod;
  final List<TransactionItemRecord> items;
  final int total;
  final String pcName;

  TransactionRecord({
    required this.id,
    required this.date,
    required this.memberType,
    required this.paymentMethod,
    required this.items,
    required this.total,
    this.pcName = '-',
  });
}

class FrontlinerShiftSummary {
  final String initials;
  final String name;
  final Color avatarColor;
  final Color textColor;
  final List<TransactionRecord> transactions;

  FrontlinerShiftSummary({
    required this.initials,
    required this.name,
    required this.avatarColor,
    required this.textColor,
    required this.transactions,
  });

  int get totalAmount => transactions.fold(0, (sum, item) => sum + item.total);
  int get transactionCount => transactions.length;
}

class ShiftData {
  final String shiftNumber;
  final String operatorName;
  final String dateString;
  final List<FrontlinerShiftSummary> frontliners;
  final DateTime? startTime; // null = belum dimulai
  DateTime? endTime; // null = masih berlangsung
  final int openingCash; // uang awal (modal kasir) saat shift dimulai

  ShiftData({
    required this.shiftNumber,
    required this.operatorName,
    required this.dateString,
    required this.frontliners,
    this.startTime,
    this.endTime,
    this.openingCash = 0,
  });

  bool get isActive => startTime != null && endTime == null;
  bool get isNotStarted => startTime == null;
  bool get isEnded => endTime != null;

  Duration get workDuration {
    if (startTime == null) return Duration.zero;
    final end = endTime ?? DateTime.now();
    return end.difference(startTime!);
  }

  int get totalOmzet => frontliners.fold(0, (sum, f) => sum + f.totalAmount);
  int get totalTransactions =>
      frontliners.fold(0, (sum, f) => sum + f.transactionCount);
  int get totalAccounts => frontliners.length;

  /// Selisih antara total penjualan dan uang awal shift
  int get cashDifference => totalOmzet - openingCash;
}

// ============================================================
// BILLING MODELS
// ============================================================

enum PCStatus { ready, active, maintenance }

class BillingPackage {
  final String id;
  final String name;
  final String description;
  final int pricePerUnit; // in Rupiah
  final IconData icon;
  final Color color;
  final Duration? duration; // null for regular/hourly billing

  BillingPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerUnit,
    required this.icon,
    required this.color,
    this.duration,
  });
}

class BillingSession {
  final String id;
  final BillingPackage package;
  final DateTime startTime;
  final String customerName;
  final String customerType; // "Member" / "Guest"
  final List<CartItem> orderedItems;

  BillingSession({
    required this.id,
    required this.package,
    required this.startTime,
    this.customerName = 'Pelanggan Umum',
    this.customerType = 'Guest',
    List<CartItem>? orderedItems,
  }) : orderedItems = orderedItems ?? [];

  /// Duration elapsed since session start
  Duration get elapsed => DateTime.now().difference(startTime);

  /// Remaining duration if it's a prepaid package
  Duration? get remaining {
    if (package.duration == null) return null;
    final rem = package.duration! - elapsed;
    return rem.isNegative ? Duration.zero : rem;
  }

  /// Check if this is a duration-based package
  bool get isPrepaid => package.duration != null;

  /// Estimated bill based on elapsed time and ordered POS items
  int get estimatedBill {
    int timeCost = 0;
    if (isPrepaid) {
      timeCost = package.pricePerUnit;
    } else {
      final hours = elapsed.inSeconds / 3600;
      timeCost = (hours * package.pricePerUnit).ceil();
    }

    final itemsCost = orderedItems.fold(0, (sum, item) => sum + item.subtotal);
    return timeCost + itemsCost;
  }
}

class PCStation {
  final String name;
  final String zone; // "VIP" or "VVIP"
  PCStatus status;
  BillingSession? activeSession;

  PCStation({
    required this.name,
    required this.zone,
    this.status = PCStatus.ready,
    this.activeSession,
  });

  bool get isActive => status == PCStatus.active && activeSession != null;
  bool get isReady => status == PCStatus.ready;
  bool get isMaintenance => status == PCStatus.maintenance;
}

// ============================================================
// PENDING BILLING (POS → Kasir, menunggu pembayaran)
// ============================================================

enum PendingBillingStatus { unpaid, paid, cancelled }

class PendingBilling {
  final String id;
  String pcName; // PC yang bertransaksi (misal: "PC-A3")
  String customerName;
  final List<TransactionItemRecord> items;
  int total;
  final DateTime createdAt;
  PendingBillingStatus status;

  PendingBilling({
    required this.id,
    required this.pcName,
    required this.customerName,
    required this.items,
    required this.total,
    required this.createdAt,
    this.status = PendingBillingStatus.unpaid,
  });

  bool get isUnpaid => status == PendingBillingStatus.unpaid;
  bool get isPaid => status == PendingBillingStatus.paid;
  bool get isCancelled => status == PendingBillingStatus.cancelled;
}
