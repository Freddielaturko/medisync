import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';
import '../services/local_database_service.dart';
import '../services/connectivity_service.dart';

class MedicationProvider extends ChangeNotifier {

  final FirebaseFirestore      _db           = FirebaseFirestore.instance;
  final FirebaseAuth           _auth         = FirebaseAuth.instance;
  final NotificationService    _notifications = NotificationService();
  final LocalDatabaseService   _localDb      = LocalDatabaseService();
  final ConnectivityService    _connectivity = ConnectivityService();

  List<Medication> _medications  = [];
  bool             _isLoading    = false;
  bool             _isOnline     = true;
  String?          _errorMessage;

  List<Medication> get medications       => _medications;
  bool             get isLoading         => _isLoading;
  bool             get isOnline          => _isOnline;
  String?          get errorMessage      => _errorMessage;
  List<Medication> get activeMedications =>
      _medications.where((m) => m.isActive).toList();

  Future<void> loadMedications() async {
    _isLoading = true;
    notifyListeners();

    _isOnline = await _connectivity.isConnected();

    if (_isOnline) {
      await _loadFromFirestore();
    } else {
      await _loadFromLocal();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromFirestore() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('medications')
          .orderBy('createdAt', descending: true)
          .get();

      _medications = snapshot.docs
          .map((doc) => Medication.fromMap(doc.data()))
          .toList();

      // Lokale de kaydet
      for (final med in _medications) {
        await _localDb.insertMedication(med);
        await _localDb.markAsSynced(med.id);
      }
    } catch (e) {
      _errorMessage = 'Firestore hatası: $e';
      await _loadFromLocal();
    }
  }

  Future<void> _loadFromLocal() async {
    try {
      _medications = await _localDb.getMedications();
    } catch (e) {
      _errorMessage = 'Lokal veritabanı hatası: $e';
    }
  }

  Future<bool> addMedication(Medication med) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Her zaman lokale kaydet
      await _localDb.insertMedication(med);
      _medications.insert(0, med);

      _isOnline = await _connectivity.isConnected();

      if (_isOnline) {
        // Online ise Firestore'a da kaydet
        final uid = _auth.currentUser?.uid;
        if (uid != null) {
          await _db
              .collection('users')
              .doc(uid)
              .collection('medications')
              .doc(med.id)
              .set(med.toMap());
          await _localDb.markAsSynced(med.id);
        }
      }

      // Bildirimleri kur
      for (int i = 0; i < med.times.length; i++) {
        await _notifications.scheduleMedicationReminder(
          id: med.id.hashCode + i,
          medicationName: med.name,
          dosage: med.dosage,
          time: med.times[i],
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'İlaç eklenemedi: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteMedication(String id) async {
    try {
      await _localDb.deleteMedication(id);

      _isOnline = await _connectivity.isConnected();
      if (_isOnline) {
        final uid = _auth.currentUser?.uid;
        if (uid != null) {
          await _db
              .collection('users')
              .doc(uid)
              .collection('medications')
              .doc(id)
              .delete();
        }
      }

      final med = _medications.firstWhere((m) => m.id == id);
      final ids = List.generate(
        med.times.length,
        (i) => med.id.hashCode + i,
      );
      await _notifications.cancelMedicationReminders(ids);

      _medications.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'İlaç silinemedi: $e';
      notifyListeners();
    }
  }

  // İnternet gelince senkronize et
  Future<void> syncUnsyncedMedications() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _isOnline = await _connectivity.isConnected();
    if (!_isOnline) return;

    try {
      final unsynced = await _localDb.getUnsyncedMedications();
      for (final med in unsynced) {
        await _db
            .collection('users')
            .doc(uid)
            .collection('medications')
            .doc(med.id)
            .set(med.toMap());
        await _localDb.markAsSynced(med.id);
      }
    } catch (e) {
      _errorMessage = 'Senkronizasyon hatası: $e';
    }
  }
}