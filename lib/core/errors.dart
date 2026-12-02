// lib/core/errors.dart
import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns any error into a short message the user understands.
String friendlyError(Object e) {
  final text = e.toString();
  if (e is SocketException || e is TimeoutException ||
      text.contains('SocketException') || text.contains('ClientException') ||
      text.contains('Failed host lookup') || text.contains('Network is unreachable')) {
    return 'No internet connection. Check your network and try again.';
  }
  if (e is AuthException) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return 'Wrong email or password.';
    if (m.contains('already registered')) return 'This email is already registered. Try logging in.';
    if (m.contains('not confirmed')) return 'Please confirm your email first, then log in.';
    return e.message;
  }
  if (e is PostgrestException) {
    final m = e.message;
    if (m.contains('CART_EMPTY')) return 'Your cart is empty. Add items before placing an order.';
    if (m.contains('PRODUCT_UNAVAILABLE')) return 'One or more items in your cart is out of stock.';
    if (m.contains('JWT')) return 'Your session expired. Please log in again.';
    if (e.code == '42501' || m.toLowerCase().contains('permission')) {
      return 'You do not have permission to perform this action.';
    }
    if (e.code == '23505') return 'Already added.';
    return m;
  }
  return 'Something went wrong. Please try again.';
}
