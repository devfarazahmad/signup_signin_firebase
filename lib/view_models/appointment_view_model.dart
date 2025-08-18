import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:login_signup/services/appointment_service.dart';
import 'package:login_signup/view_models/appointment_model.dart';

class AppointmentViewModel with ChangeNotifier {
  final AppointmentService _service;
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<Appointment>>? _appointmentsSubscription;
  bool _isDisposed = false;

  AppointmentViewModel(this._service);

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAppointments(String userId) async {
    try {
      _setLoading(true);
      await _appointmentsSubscription?.cancel();
      
      _appointmentsSubscription = _service.getAppointmentsStream(userId).listen((appointments) {
        if (_isDisposed) return;
        
        _appointments = appointments;
        _scheduleNotifyListeners();
      });
    } catch (e) {
      if (!_isDisposed) {
        _setError('Failed to load appointments');
      }
    } finally {
      if (!_isDisposed) {
        _setLoading(false);
      }
    }
  }

  void _scheduleNotifyListeners() {
    if (_isDisposed) return;
    
    // Schedule the notification for the next frame
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) {
        notifyListeners();
      }
    });
  }

  Future<bool> createAppointment(Appointment appointment) async {
    try {
      _setLoading(true);
      await _service.createAppointment(appointment);
      _setError(null);
      return true;
    } catch (e) {
      _setError('Failed to create appointment');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateAppointment(Appointment appointment) async {
    try {
      _setLoading(true);
      await _service.updateAppointment(appointment);
      _setError(null);
      return true;
    } catch (e) {
      _setError('Failed to update appointment');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteAppointment(String id) async {
    try {
      _setLoading(true);
      await _service.deleteAppointment(id);
      _setError(null);
      return true;
    } catch (e) {
      _setError('Failed to delete appointment');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    if (_isDisposed) return;
    _isLoading = value;
    _scheduleNotifyListeners();
  }

  void _setError(String? error) {
    if (_isDisposed) return;
    _error = error;
    _scheduleNotifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _appointmentsSubscription?.cancel();
    super.dispose();
  }
}