import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/address.dart';

class BagItem {
  final Product product;
  int quantity;
  BagItem({required this.product, this.quantity = 1});

  double get total => product.price * quantity;
}

class BagProvider extends ChangeNotifier {
  final Map<String, BagItem> _items = {};
  Address? deliveryAddress;

  List<BagItem> get items => _items.values.toList();

  double get subtotal => _items.values.fold(0.0, (s, i) => s + i.total);

  double deliveryFee() {
    if (deliveryAddress == null) return 0.0;
    return deliveryAddress!.deliveryFee(subtotal);
  }

  double get total => subtotal + deliveryFee();

  void add(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = BagItem(product: product);
    }
    notifyListeners();
  }

  void remove(String productId) {
    if (!_items.containsKey(productId)) return;
    _items.remove(productId);
    notifyListeners();
  }

  void changeQuantity(String productId, int qty) {
    if (!_items.containsKey(productId)) return;
    _items[productId]!.quantity = qty;
    if (_items[productId]!.quantity <= 0) _items.remove(productId);
    notifyListeners();
  }

  void setAddress(Address address) {
    deliveryAddress = address;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    deliveryAddress = null;
    notifyListeners();
  }
}

