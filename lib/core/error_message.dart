import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

// Turns any exception into a short message a user can understand
String friendlyError(Object e) {
  // No internet / DNS failure
  if (e is SocketException || e is TimeoutException) {
    return "You're offline. Check your internet connection and try again.";
  }
  // ignore: avoid_print
print('APP ERROR: ${e.runtimeType} -> $e');

  // Login / signup problems
  if (e is AuthRetryableFetchException) {
    return "You're offline. Check your internet connection and try again.";
  }
  if (e is AuthException) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'Invalid email or password.';
    }
    if (m.contains('already registered') || m.contains('already been registered')) {
      return 'This email is already registered. Try logging in.';
    }
    if (m.contains('password')) {
      return 'Password must be at least 6 characters.';
    }
    if (m.contains('email')) {
      return 'Please enter a valid email address.';
    }
    if (m.contains('rate limit')) {
      return 'Too many attempts. Please wait a bit and try again.';
    }
    return 'Authentication failed. Please try again.';
  }

  // Database / RLS / storage problems
  if (e is PostgrestException) {
    if (e.code == '42501') {
      return "You don't have permission to do that.";
    }
    if (e.code == '23505') return 'This record already exists.';
    return 'Something went wrong while saving. Please try again.';
  }
  if (e is StorageException) {
    return 'Could not upload the file. Please try again.';
  }

  // Fallback: some wrapped network errors only show in the text
  final text = e.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('clientexception')) {
    return "You're offline. Check your internet connection and try again.";
  }

  return 'Something went wrong. Please try again.';
}