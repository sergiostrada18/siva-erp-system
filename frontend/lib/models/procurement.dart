import 'package:flutter/material.dart';

// Enums para el módulo de compras
enum PurchaseOrderStatus {
  pending,
  approved,
  ordered,
  delivered,
  cancelled,
}

enum PurchaseRequestStatus {
  pending,
  approved,
  rejected,
  converted,
}

enum PurchaseRequestPriority {
  low,
  medium,
  high,
  urgent,
}

// Modelo para Orden de Compra
// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class PurchaseOrder {
  final String id;
  final int supplierId;
  final String supplierName;
  final DateTime date;
  final double total;
  final PurchaseOrderStatus status;
  final int itemCount;
  final String department;
  final String requestedBy;
  final String? approvedBy;
  final DateTime? approvedDate;
  final DateTime? deliveryDate;
  final String? comments;
  final List<PurchaseOrderItem> items;

  PurchaseOrder({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.date,
    required this.total,
    required this.status,
    required this.itemCount,
    required this.department,
    required this.requestedBy,
    this.approvedBy,
    this.approvedDate,
    this.deliveryDate,
    this.comments,
    required this.items,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['id'],
      supplierId: json['supplier_id'],
      supplierName: json['supplier_name'] ?? '',
      date: DateTime.parse(json['date']),
      total: (json['total'] as num).toDouble(),
      status: _parseOrderStatus(json['status']),
      itemCount: json['item_count'] ?? 0,
      department: json['department'] ?? '',
      requestedBy: json['requested_by'] ?? '',
      approvedBy: json['approved_by'],
      approvedDate: json['approved_date'] != null 
          ? DateTime.parse(json['approved_date']) 
          : null,
      deliveryDate: json['delivery_date'] != null 
          ? DateTime.parse(json['delivery_date']) 
          : null,
      comments: json['comments'],
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => PurchaseOrderItem.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supplier_id': supplierId,
      'supplier_name': supplierName,
      'date': date.toIso8601String(),
      'total': total,
      'status': _orderStatusToString(status),
      'item_count': itemCount,
      'department': department,
      'requested_by': requestedBy,
      'approved_by': approvedBy,
      'approved_date': approvedDate?.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'comments': comments,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  static PurchaseOrderStatus _parseOrderStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return PurchaseOrderStatus.pending;
      case 'approved':
        return PurchaseOrderStatus.approved;
      case 'ordered':
        return PurchaseOrderStatus.ordered;
      case 'delivered':
        return PurchaseOrderStatus.delivered;
      case 'cancelled':
        return PurchaseOrderStatus.cancelled;
      default:
        return PurchaseOrderStatus.pending;
    }
  }

  static String _orderStatusToString(PurchaseOrderStatus status) {
    switch (status) {
      case PurchaseOrderStatus.pending:
        return 'pending';
      case PurchaseOrderStatus.approved:
        return 'approved';
      case PurchaseOrderStatus.ordered:
        return 'ordered';
      case PurchaseOrderStatus.delivered:
        return 'delivered';
      case PurchaseOrderStatus.cancelled:
        return 'cancelled';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case PurchaseOrderStatus.pending:
        return 'Pendiente';
      case PurchaseOrderStatus.approved:
        return 'Aprobada';
      case PurchaseOrderStatus.ordered:
        return 'Ordenada';
      case PurchaseOrderStatus.delivered:
        return 'Entregada';
      case PurchaseOrderStatus.cancelled:
        return 'Cancelada';
    }
  }

  Color get statusColor {
    switch (status) {
      case PurchaseOrderStatus.pending:
        return Colors.orange;
      case PurchaseOrderStatus.approved:
        return Colors.blue;
      case PurchaseOrderStatus.ordered:
        return Colors.purple;
      case PurchaseOrderStatus.delivered:
        return Colors.green;
      case PurchaseOrderStatus.cancelled:
        return Colors.red;
    }
  }
}

// Modelo para Item de Orden de Compra
class PurchaseOrderItem {
  final int? id;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? specifications;

  PurchaseOrderItem({
    this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.specifications,
  });

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderItem(
      id: json['id'],
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
      specifications: json['specifications'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'specifications': specifications,
    };
  }
}

// Modelo para Proveedor
class Supplier {
  final int? id;
  final String name;
  final String contactPerson;
  final String email;
  final String phone;
  final double rating;
  final String category;
  final bool isActive;
  final String? address;
  final String? website;
  final String? taxId;
  final DateTime? createdAt;

  Supplier({
    this.id,
    required this.name,
    required this.contactPerson,
    required this.email,
    required this.phone,
    this.rating = 0.0,
    required this.category,
    this.isActive = true,
    this.address,
    this.website,
    this.taxId,
    this.createdAt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'] ?? '',
      contactPerson: json['contact_person'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      isActive: json['is_active'] ?? true,
      address: json['address'],
      website: json['website'],
      taxId: json['tax_id'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'contact_person': contactPerson,
      'email': email,
      'phone': phone,
      'rating': rating,
      'category': category,
      'is_active': isActive,
      'address': address,
      'website': website,
      'tax_id': taxId,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  String get statusDisplayName => isActive ? 'Activo' : 'Inactivo';
  Color get statusColor => isActive ? Colors.green : Colors.grey;

  List<Widget> get ratingStars {
    return List.generate(5, (index) => Icon(
      Icons.star,
      size: 16,
      color: index < rating.floor() ? Colors.amber : Colors.grey,
    ));
  }
}

// Modelo para Solicitud de Compra
class PurchaseRequest {
  final String id;
  final String requestedBy;
  final String department;
  final DateTime date;
  final String description;
  final PurchaseRequestPriority priority;
  final PurchaseRequestStatus status;
  final double estimatedCost;
  final String? justification;
  final String? approvedBy;
  final DateTime? approvedDate;
  final String? rejectionReason;
  final String? convertedOrderId;

  PurchaseRequest({
    required this.id,
    required this.requestedBy,
    required this.department,
    required this.date,
    required this.description,
    required this.priority,
    required this.status,
    required this.estimatedCost,
    this.justification,
    this.approvedBy,
    this.approvedDate,
    this.rejectionReason,
    this.convertedOrderId,
  });

  factory PurchaseRequest.fromJson(Map<String, dynamic> json) {
    return PurchaseRequest(
      id: json['id'],
      requestedBy: json['requested_by'] ?? '',
      department: json['department'] ?? '',
      date: DateTime.parse(json['date']),
      description: json['description'] ?? '',
      priority: _parsePriority(json['priority']),
      status: _parseRequestStatus(json['status']),
      estimatedCost: (json['estimated_cost'] as num).toDouble(),
      justification: json['justification'],
      approvedBy: json['approved_by'],
      approvedDate: json['approved_date'] != null 
          ? DateTime.parse(json['approved_date']) 
          : null,
      rejectionReason: json['rejection_reason'],
      convertedOrderId: json['converted_order_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requested_by': requestedBy,
      'department': department,
      'date': date.toIso8601String(),
      'description': description,
      'priority': _priorityToString(priority),
      'status': _requestStatusToString(status),
      'estimated_cost': estimatedCost,
      'justification': justification,
      'approved_by': approvedBy,
      'approved_date': approvedDate?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'converted_order_id': convertedOrderId,
    };
  }

  static PurchaseRequestPriority _parsePriority(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'low':
        return PurchaseRequestPriority.low;
      case 'medium':
        return PurchaseRequestPriority.medium;
      case 'high':
        return PurchaseRequestPriority.high;
      case 'urgent':
        return PurchaseRequestPriority.urgent;
      default:
        return PurchaseRequestPriority.medium;
    }
  }

  static PurchaseRequestStatus _parseRequestStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return PurchaseRequestStatus.pending;
      case 'approved':
        return PurchaseRequestStatus.approved;
      case 'rejected':
        return PurchaseRequestStatus.rejected;
      case 'converted':
        return PurchaseRequestStatus.converted;
      default:
        return PurchaseRequestStatus.pending;
    }
  }

  static String _priorityToString(PurchaseRequestPriority priority) {
    switch (priority) {
      case PurchaseRequestPriority.low:
        return 'low';
      case PurchaseRequestPriority.medium:
        return 'medium';
      case PurchaseRequestPriority.high:
        return 'high';
      case PurchaseRequestPriority.urgent:
        return 'urgent';
    }
  }

  static String _requestStatusToString(PurchaseRequestStatus status) {
    switch (status) {
      case PurchaseRequestStatus.pending:
        return 'pending';
      case PurchaseRequestStatus.approved:
        return 'approved';
      case PurchaseRequestStatus.rejected:
        return 'rejected';
      case PurchaseRequestStatus.converted:
        return 'converted';
    }
  }

  String get priorityDisplayName {
    switch (priority) {
      case PurchaseRequestPriority.low:
        return 'Baja';
      case PurchaseRequestPriority.medium:
        return 'Media';
      case PurchaseRequestPriority.high:
        return 'Alta';
      case PurchaseRequestPriority.urgent:
        return 'Urgente';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case PurchaseRequestStatus.pending:
        return 'Pendiente';
      case PurchaseRequestStatus.approved:
        return 'Aprobada';
      case PurchaseRequestStatus.rejected:
        return 'Rechazada';
      case PurchaseRequestStatus.converted:
        return 'Convertida';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case PurchaseRequestPriority.low:
        return Colors.green;
      case PurchaseRequestPriority.medium:
        return Colors.orange;
      case PurchaseRequestPriority.high:
        return Colors.red;
      case PurchaseRequestPriority.urgent:
        return Colors.purple;
    }
  }

  Color get statusColor {
    switch (status) {
      case PurchaseRequestStatus.pending:
        return Colors.orange;
      case PurchaseRequestStatus.approved:
        return Colors.blue;
      case PurchaseRequestStatus.rejected:
        return Colors.red;
      case PurchaseRequestStatus.converted:
        return Colors.green;
    }
  }

  bool get canBeApproved => status == PurchaseRequestStatus.pending;
  bool get canBeRejected => status == PurchaseRequestStatus.pending;
  bool get canBeConverted => status == PurchaseRequestStatus.approved;
}
