import 'dart:async';
import 'package:stacked/stacked.dart';
import 'package:saas_user/app/app.locator.dart';
import 'package:saas_user/repositories/support_repository.dart';
import 'package:saas_user/services/api_client.dart';
import 'package:saas_user/services/auth_service.dart';
import 'package:stacked_services/stacked_services.dart';

class SupportViewModel extends BaseViewModel {
  final _supportRepo = locator<SupportRepository>();
  final _dialogService = locator<DialogService>();
  final _apiClient = locator<ApiClient>();
  final _authService = locator<AuthService>();

  StreamSubscription<SupportTicket>? _eventsSubscription;
  bool _isDisposed = false;

  List<SupportTicket> _tickets = [];
  List<SupportTicket> get tickets => _tickets;

  List<FeedbackModel> _feedbacks = [];
  List<FeedbackModel> get feedbacks => _feedbacks;

  SupportTicket? _selectedTicket;
  SupportTicket? get selectedTicket => _selectedTicket;

  int _activeTab = 0; // 0: Tickets, 1: Create Ticket, 2: Testimonials
  int get activeTab => _activeTab;

  void setActiveTab(int tab) {
    _activeTab = tab;
    notifyListeners();
  }

  Future<void> init() async {
    setBusy(true);
    await Future.wait([
      fetchTickets(),
      fetchFeedbacks(),
    ]);
    setBusy(false);
    _startListeningToSupportEvents();
  }

  void _startListeningToSupportEvents() {
    _eventsSubscription?.cancel();
    _eventsSubscription = _supportRepo.listenToTicketEvents().listen(
      (updatedTicket) {
        final idx = _tickets.indexWhere((t) => t.id == updatedTicket.id);
        if (idx >= 0) {
          _tickets[idx] = updatedTicket;
        } else {
          _tickets.insert(0, updatedTicket);
        }

        if (_selectedTicket?.id == updatedTicket.id) {
          _selectedTicket = updatedTicket;
        }

        notifyListeners();
      },
      onError: (e) {
        Future.delayed(const Duration(seconds: 5), () {
          if (!_isDisposed) {
            _startListeningToSupportEvents();
          }
        });
      },
      cancelOnError: true,
    );
  }

  Future<void> fetchTickets() async {
    try {
      _tickets = await _supportRepo.getTickets();
      if (_selectedTicket != null) {
        final updated = _tickets.firstWhere(
          (t) => t.id == _selectedTicket!.id,
          orElse: () => _selectedTicket!,
        );
        _selectedTicket = updated;
      }
      notifyListeners();
    } catch (e) {
      // Handle silently
    }
  }

  Future<void> fetchFeedbacks() async {
    try {
      _feedbacks = await _supportRepo.getFeedbacks();
      notifyListeners();
    } catch (e) {
      // Handle silently
    }
  }

  void selectTicket(SupportTicket? ticket) {
    _selectedTicket = ticket;
    notifyListeners();
  }

  Future<bool> createTicket({
    required String subject,
    required String description,
    required String priority,
  }) async {
    setBusy(true);
    try {
      final t = await _supportRepo.createTicket(
        subject: subject,
        description: description,
        priority: priority,
      );
      _tickets.insert(0, t);
      _activeTab = 0; // Switch to list view
      selectTicket(t); // Select the newly created ticket
      setBusy(false);
      return true;
    } catch (e) {
      setBusy(false);
      _dialogService.showDialog(
        title: 'Error Creating Ticket',
        description: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> sendReply(String message) async {
    if (_selectedTicket == null || message.trim().isEmpty) return false;
    try {
      final updated =
          await _supportRepo.replyToTicket(_selectedTicket!.id, message);

      final idx = _tickets.indexWhere((t) => t.id == updated.id);
      if (idx >= 0) {
        _tickets[idx] = updated;
      }
      _selectedTicket = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _dialogService.showDialog(
        title: 'Failed to Send Reply',
        description: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> submitFeedback({
    required int rating,
    required String comment,
  }) async {
    setBusy(true);
    try {
      final fb = await _supportRepo.submitFeedback(
        rating: rating,
        comment: comment,
      );
      _feedbacks.insert(0, fb);
      _activeTab = 2; // Switch to testimonials view
      setBusy(false);
      return true;
    } catch (e) {
      setBusy(false);
      _dialogService.showDialog(
        title: 'Error Submitting Review',
        description: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _eventsSubscription?.cancel();
    super.dispose();
  }
}
