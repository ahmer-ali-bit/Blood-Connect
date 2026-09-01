import 'package:flutter/material.dart';

class NotificationSettingsProvider extends ChangeNotifier {
  // Master
  bool _pushEnabled = true;

  // Alert types
  bool _nearbyRequests = true;
  bool _requestUpdates = true;
  bool _donationReminders = true;
  bool _campaigns = false;
  bool _newDonors = false;

  // Channels
  bool _emailEnabled = true;
  bool _smsEnabled = false;

  bool _isLoading = false;
  bool _hasChanges = false;

  bool get pushEnabled => _pushEnabled;
  bool get nearbyRequests => _nearbyRequests;
  bool get requestUpdates => _requestUpdates;
  bool get donationReminders => _donationReminders;
  bool get campaigns => _campaigns;
  bool get newDonors => _newDonors;
  bool get emailEnabled => _emailEnabled;
  bool get smsEnabled => _smsEnabled;
  bool get isLoading => _isLoading;
  bool get hasChanges => _hasChanges;

  void togglePush(bool value) {
    _pushEnabled = value;

    // Master off → baaki alerts bhi disable feel
    if (!value) {
      _nearbyRequests = false;
      _requestUpdates = false;
      _donationReminders = false;
      _campaigns = false;
      _newDonors = false;
    } else {
      // default sensible on
      _nearbyRequests = true;
      _requestUpdates = true;
      _donationReminders = true;
    }

    _markChanged();
  }

  void toggleNearbyRequests(bool value) {
    if (!_pushEnabled) return;
    _nearbyRequests = value;
    _markChanged();
  }

  void toggleRequestUpdates(bool value) {
    if (!_pushEnabled) return;
    _requestUpdates = value;
    _markChanged();
  }

  void toggleDonationReminders(bool value) {
    if (!_pushEnabled) return;
    _donationReminders = value;
    _markChanged();
  }

  void toggleCampaigns(bool value) {
    if (!_pushEnabled) return;
    _campaigns = value;
    _markChanged();
  }

  void toggleNewDonors(bool value) {
    if (!_pushEnabled) return;
    _newDonors = value;
    _markChanged();
  }

  void toggleEmail(bool value) {
    _emailEnabled = value;
    _markChanged();
  }

  void toggleSms(bool value) {
    _smsEnabled = value;
    _markChanged();
  }

  void _markChanged() {
    _hasChanges = true;
    notifyListeners();
  }

  Future<void> saveSettings(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Backend / Firebase save notification preferences
      // await NotificationService.updateSettings({...});
      await Future.delayed(const Duration(seconds: 1));

      _hasChanges = false;

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification settings saved'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save settings'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
