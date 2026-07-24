import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:intl/intl.dart';
import 'support_viewmodel.dart';

class SupportView extends StatelessWidget {
  const SupportView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 800;

    return ViewModelBuilder<SupportViewModel>.reactive(
      viewModelBuilder: () => SupportViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF131517),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Helpdesk & Feedback',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Manage your support tickets and share your system feedback.',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 24),
                _buildTabs(model),
                const SizedBox(height: 20),
                Expanded(
                  child: model.isBusy
                      ? const Center(child: CircularProgressIndicator())
                      : _buildActiveTabContent(context, model, isWide),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabs(SupportViewModel model) {
    return Row(
      children: [
        _buildTabButton(
            model, 0, 'Support Tickets', Icons.confirmation_number_outlined),
        const SizedBox(width: 12),
        _buildTabButton(model, 1, 'Create Ticket', Icons.add_comment_outlined),
        const SizedBox(width: 12),
        _buildTabButton(model, 2, 'Share Feedback', Icons.rate_review_outlined),
      ],
    );
  }

  Widget _buildTabButton(
      SupportViewModel model, int index, String label, IconData icon) {
    final isSelected = model.activeTab == index;
    return InkWell(
      onTap: () {
        model.setActiveTab(index);
        if (index != 0) {
          model.selectTicket(null);
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF9600FF) : const Color(0xFF1E2024),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFF2C2F36),
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? Colors.white : Colors.grey, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTabContent(
      BuildContext context, SupportViewModel model, bool isWide) {
    switch (model.activeTab) {
      case 0:
        return _buildTicketsTab(context, model, isWide);
      case 1:
        return _buildCreateTicketTab(context, model);
      case 2:
        return _buildFeedbackTab(context, model, isWide);
      default:
        return const SizedBox();
    }
  }

  Widget _buildTicketsTab(
      BuildContext context, SupportViewModel model, bool isWide) {
    if (model.tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.confirmation_number_outlined,
                size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No Support Tickets Found',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Need help? Submit a new ticket to contact our support team.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => model.setActiveTab(1),
              icon: const Icon(Icons.add),
              label: const Text('CREATE NEW TICKET'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9600FF)),
            ),
          ],
        ),
      );
    }

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: _buildTicketsList(model),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 3,
            child: TicketDetailPanel(model: model),
          ),
        ],
      );
    } else {
      if (model.selectedTicket != null) {
        return Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => model.selectTicket(null),
                ),
                Text(
                  model.selectedTicket!.ticketNo,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: TicketDetailPanel(model: model)),
          ],
        );
      } else {
        return _buildTicketsList(model);
      }
    }
  }

  Widget _buildTicketsList(SupportViewModel model) {
    return ListView.separated(
      itemCount: model.tickets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final ticket = model.tickets[idx];
        final isSelected = model.selectedTicket?.id == ticket.id;
        final dateStr = DateFormat('MMM dd, yyyy').format(ticket.updatedAt);

        return InkWell(
          onTap: () => model.selectTicket(ticket),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF2C2F36)
                  : const Color(0xFF1E2024),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF9600FF)
                    : const Color(0xFF2C2F36),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ticket.ticketNo,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    _buildPriorityChip(ticket.priority),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatusChip(ticket.status),
                    Text(
                      dateStr,
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }



  Widget _buildPriorityChip(String val) {
    Color labelColor = Colors.grey;
    Color bgColor = Colors.grey.withOpacity(0.1);
    if (val == 'high') {
      labelColor = Colors.redAccent;
      bgColor = Colors.redAccent.withOpacity(0.1);
    } else if (val == 'medium') {
      labelColor = Colors.orangeAccent;
      bgColor = Colors.orangeAccent.withOpacity(0.1);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        val.toUpperCase(),
        style: TextStyle(
            color: labelColor, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color labelColor = Colors.grey;
    Color bgColor = Colors.grey.withOpacity(0.1);
    if (status == 'open') {
      labelColor = Colors.greenAccent;
      bgColor = Colors.greenAccent.withOpacity(0.1);
    } else if (status == 'in_progress') {
      labelColor = Colors.blueAccent;
      bgColor = Colors.blueAccent.withOpacity(0.1);
    } else if (status == 'resolved') {
      labelColor = Colors.purpleAccent;
      bgColor = Colors.purpleAccent.withOpacity(0.1);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
            color: labelColor, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCreateTicketTab(BuildContext context, SupportViewModel model) {
    final subjectController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedPriority = 'medium';

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2024),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2C2F36)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Submit Support Ticket',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Subject',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: subjectController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Brief summary of the issue...',
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFF131517),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Priority Level',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131517),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: const Color(0xFF1E2024),
                    value: selectedPriority,
                    style: const TextStyle(color: Colors.white),
                    items: const [
                      DropdownMenuItem(
                          value: 'low', child: Text('Low Priority')),
                      DropdownMenuItem(
                          value: 'medium', child: Text('Medium Priority')),
                      DropdownMenuItem(
                          value: 'high', child: Text('High Priority')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => selectedPriority = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Describe your problem',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 6),
              Expanded(
                child: TextField(
                  controller: descriptionController,
                  maxLines: 8,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText:
                        'Provide detailed information to help our support team assist you...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF131517),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9600FF)),
                  onPressed: () async {
                    final sub = subjectController.text.trim();
                    final desc = descriptionController.text.trim();
                    if (sub.isEmpty || desc.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill out all fields.')),
                      );
                      return;
                    }
                    await model.createTicket(
                      subject: sub,
                      description: desc,
                      priority: selectedPriority,
                    );
                  },
                  child: const Text('SUBMIT TICKET',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedbackTab(
      BuildContext context, SupportViewModel model, bool isWide) {
    int rating = 5;
    final commentController = TextEditingController();

    final testimonialForm = StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2024),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2C2F36)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Submit System Review',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tell us your experience using the system. Your comments help us improve.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),
              const Text('Rating',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (idx) {
                  final val = idx + 1;
                  final active = rating >= val;
                  return IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      active ? Icons.star : Icons.star_border,
                      color: active ? Colors.amber : Colors.grey,
                      size: 32,
                    ),
                    onPressed: () => setState(() => rating = val),
                  );
                }),
              ),
              const SizedBox(height: 20),
              const Text('Review comment',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: commentController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Share details of your experience...',
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFF131517),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9600FF)),
                  onPressed: () async {
                    final comment = commentController.text.trim();
                    if (comment.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please add a comment.')),
                      );
                      return;
                    }
                    final success = await model.submitFeedback(
                      rating: rating,
                      comment: comment,
                    );
                    if (success) {
                      commentController.clear();
                      setState(() => rating = 5);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Review submitted. Thank you!')),
                      );
                    }
                  },
                  child: const Text('SUBMIT FEEDBACK',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );

    final feedbacksList = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Past Reviews',
            style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: model.feedbacks.isEmpty
                ? const Center(
                    child: Text('No feedback submitted yet.',
                        style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: model.feedbacks.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Color(0xFF2C2F36)),
                    itemBuilder: (context, idx) {
                      final fb = model.feedbacks[idx];
                      final dateStr =
                          DateFormat('MMM dd, yyyy').format(fb.createdAt);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: List.generate(5, (sIdx) {
                                    return Icon(
                                      sIdx < fb.rating
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: sIdx < fb.rating
                                          ? Colors.amber
                                          : Colors.grey,
                                      size: 14,
                                    );
                                  }),
                                ),
                                Text(dateStr,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              fb.comment,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
              flex: 1, child: SingleChildScrollView(child: testimonialForm)),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: feedbacksList),
        ],
      );
    } else {
      return Column(
        children: [
          testimonialForm,
          const SizedBox(height: 24),
          Expanded(child: feedbacksList),
        ],
      );
    }
  }
}

class TicketDetailPanel extends StatefulWidget {
  final SupportViewModel model;

  const TicketDetailPanel({Key? key, required this.model}) : super(key: key);

  @override
  State<TicketDetailPanel> createState() => _TicketDetailPanelState();
}

class _TicketDetailPanelState extends State<TicketDetailPanel> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void didUpdateWidget(TicketDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.model.selectedTicket?.messages.length !=
        oldWidget.model.selectedTicket?.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.model.selectedTicket;
    if (ticket == null) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E2024),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2C2F36)),
        ),
        child: const Center(
          child: Text(
            'Select a support ticket to view correspondence.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E2024),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C2F36)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF2C2F36))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.subject,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last Active: ${DateFormat('MMM dd, hh:mm a').format(ticket.updatedAt)}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _buildPriorityChip(ticket.priority),
                    const SizedBox(width: 8),
                    _buildStatusChip(ticket.status),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: ticket.messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final msg = ticket.messages[idx];
                final isAdmin = msg.senderType == 'super_admin';
                final bubbleColor =
                    isAdmin ? const Color(0xFF2C2F36) : const Color(0xFF9600FF);
                final timeStr =
                    DateFormat('MMM dd, hh:mm a').format(msg.createdAt);

                return Align(
                  alignment:
                      isAdmin ? Alignment.centerLeft : Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: isAdmin
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            msg.senderName,
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAdmin ? '(Support)' : '',
                            style: const TextStyle(
                                color: Colors.orangeAccent, fontSize: 10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.4),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(12),
                            topRight: const Radius.circular(12),
                            bottomLeft: isAdmin
                                ? Radius.zero
                                : const Radius.circular(12),
                            bottomRight: isAdmin
                                ? const Radius.circular(12)
                                : Radius.zero,
                          ),
                        ),
                        child: Text(
                          msg.message,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timeStr,
                        style: const TextStyle(color: Colors.grey, fontSize: 9),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (ticket.status != 'closed')
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFF2C2F36))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF131517),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF9600FF),
                    radius: 20,
                    child: IconButton(
                      icon:
                          const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: () async {
                        final val = _messageController.text.trim();
                        if (val.isNotEmpty) {
                          final success = await widget.model.sendReply(val);
                          if (success) {
                            _messageController.clear();
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(String val) {
    Color labelColor = Colors.grey;
    Color bgColor = Colors.grey.withOpacity(0.1);
    if (val == 'high') {
      labelColor = Colors.redAccent;
      bgColor = Colors.redAccent.withOpacity(0.1);
    } else if (val == 'medium') {
      labelColor = Colors.orangeAccent;
      bgColor = Colors.orangeAccent.withOpacity(0.1);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        val.toUpperCase(),
        style: TextStyle(
            color: labelColor, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color labelColor = Colors.grey;
    Color bgColor = Colors.grey.withOpacity(0.1);
    if (status == 'open') {
      labelColor = Colors.greenAccent;
      bgColor = Colors.greenAccent.withOpacity(0.1);
    } else if (status == 'in_progress') {
      labelColor = Colors.blueAccent;
      bgColor = Colors.blueAccent.withOpacity(0.1);
    } else if (status == 'resolved') {
      labelColor = Colors.purpleAccent;
      bgColor = Colors.purpleAccent.withOpacity(0.1);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
            color: labelColor, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}
