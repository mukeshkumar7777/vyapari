import 'package:flutter/material.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import 'reminder_model.dart';
import 'reminder_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  List<Reminder> _reminders = [];
  bool _isLoading = true;
  String _error = '';
  String _selectedFilter = 'All'; // 'All', 'Credit', 'Debit'

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await ReminderService.getReminders();
      if (!mounted) return;
      setState(() {
        _reminders = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceAll("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  Future<void> _addReminder(String name, double amount, String type, DateTime dueDate) async {
    try {
      final newReminder = await ReminderService.createReminder(
        name: name,
        amount: amount,
        type: type,
        dueDate: dueDate,
      );
      if (!mounted) return;
      setState(() {
        _reminders.add(newReminder);
        _reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reminder added successfully!"),
          backgroundColor: Color(0xFF062B52),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to add reminder: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _editReminder(String id, String name, double amount, String type, DateTime dueDate) async {
    try {
      final updated = await ReminderService.updateReminder(
        id: id,
        name: name,
        amount: amount,
        type: type,
        dueDate: dueDate,
      );
      if (!mounted) return;
      setState(() {
        final index = _reminders.indexWhere((r) => r.id == id);
        if (index != -1) {
          _reminders[index] = updated;
          _reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reminder updated successfully!"),
          backgroundColor: Color(0xFF062B52),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update reminder: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmDeleteReminder(Reminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Reminder",
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF062B52)),
        ),
        content: Text("Are you sure you want to delete the reminder for \"${reminder.name}\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _deleteReminder(reminder.id);
    }
  }

  Future<void> _deleteReminder(String id) async {
    try {
      await ReminderService.deleteReminder(id);
      if (!mounted) return;
      setState(() {
        _reminders.removeWhere((r) => r.id == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reminder deleted successfully!"),
          backgroundColor: Color(0xFF062B52),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to delete reminder: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatCurrency(double amount) {
    return "₹${amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )}";
  }

  DueDateInfo _getDueDateInfo(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate.isBefore(today)) {
      final daysAgo = today.difference(checkDate).inDays;
      return DueDateInfo(
        label: daysAgo == 1 ? "Overdue (Yesterday)" : "Overdue ($daysAgo days ago)",
        color: Colors.red.shade700,
        bgColor: Colors.red.shade50,
        isOverdue: true,
      );
    } else if (checkDate == today) {
      return DueDateInfo(
        label: "Due Today",
        color: const Color(0xFFFF6B00),
        bgColor: const Color(0xFFFFF3E0),
        isToday: true,
      );
    } else if (checkDate == tomorrow) {
      return DueDateInfo(
        label: "Due Tomorrow",
        color: Colors.blue.shade700,
        bgColor: Colors.blue.shade50,
      );
    } else {
      final months = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
      ];
      return DueDateInfo(
        label: "Due ${date.day} ${months[date.month - 1]}",
        color: const Color(0xFF4A5568),
        bgColor: const Color(0xFFEDF2F7),
      );
    }
  }

  void _showReminderFormSheet({Reminder? existingReminder}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ReminderFormBottomSheet(
        existingReminder: existingReminder,
        onSave: (name, amount, type, dueDate) {
          if (existingReminder != null) {
            _editReminder(existingReminder.id, name, amount, type, dueDate);
          } else {
            _addReminder(name, amount, type, dueDate);
          }
        },
      ),
    );
  }

  List<Reminder> get _filteredReminders {
    if (_selectedFilter == 'Credit') {
      return _reminders.where((r) => r.type == 'Credit').toList();
    } else if (_selectedFilter == 'Debit') {
      return _reminders.where((r) => r.type == 'Debit').toList();
    }
    return _reminders;
  }

  @override
  Widget build(BuildContext context) {
    // Calculate dynamic totals from Atlas data
    double toReceive = 0.0;
    int receivePeople = 0;
    double toPay = 0.0;
    int payPeople = 0;

    for (var reminder in _reminders) {
      if (reminder.type == "Credit") {
        toReceive += reminder.amount;
        receivePeople++;
      } else {
        toPay += reminder.amount;
        payPeople++;
      }
    }

    final filteredList = _filteredReminders;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // App Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                color: Color(0xFF062B52),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: Color(0xFFFF6B00),
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Reminders",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          "Manage Credit & Debit follow-ups",
                          style: TextStyle(
                            color: Color(0xFFB0C4DE),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _loadReminders,
                    tooltip: "Refresh Reminders",
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Content Area
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF6B00)),
                          ),
                          SizedBox(height: 16),
                          Text(
                            "Loading reminders...",
                            style: TextStyle(
                              color: Color(0xFF062B52),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _error.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.cloud_off_rounded,
                                    color: Colors.red.shade600,
                                    size: 44,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  "Unable to Load Reminders",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF062B52),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _error,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  onPressed: _loadReminders,
                                  icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                                  label: const Text(
                                    "Retry Connection",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF062B52),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadReminders,
                          color: const Color(0xFFFF6B00),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Summary Cards
                                Row(
                                  children: [
                                    Expanded(
                                      child: _summaryCard(
                                        title: "To Receive",
                                        amount: _formatCurrency(toReceive),
                                        subtitle: "$receivePeople ${receivePeople == 1 ? 'person' : 'parties'}",
                                        icon: Icons.south_west_rounded,
                                        iconColor: const Color(0xFF10B981),
                                        isSelected: _selectedFilter == 'Credit',
                                        onTap: () {
                                          setState(() {
                                            _selectedFilter = _selectedFilter == 'Credit' ? 'All' : 'Credit';
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _summaryCard(
                                        title: "To Pay",
                                        amount: _formatCurrency(toPay),
                                        subtitle: "$payPeople ${payPeople == 1 ? 'person' : 'parties'}",
                                        icon: Icons.north_east_rounded,
                                        iconColor: const Color(0xFFEF4444),
                                        isSelected: _selectedFilter == 'Debit',
                                        onTap: () {
                                          setState(() {
                                            _selectedFilter = _selectedFilter == 'Debit' ? 'All' : 'Debit';
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                // Filter Tabs & Section Header
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Reminders (${filteredList.length})",
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        _filterChip("All"),
                                        const SizedBox(width: 6),
                                        _filterChip("Credit"),
                                        const SizedBox(width: 6),
                                        _filterChip("Debit"),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Reminder List
                                if (filteredList.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.symmetric(vertical: 20),
                                    padding: const EdgeInsets.all(32),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    alignment: Alignment.center,
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.event_note_rounded,
                                          size: 52,
                                          color: Colors.grey.shade300,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _selectedFilter == 'All'
                                              ? "No reminders scheduled"
                                              : "No $_selectedFilter reminders found",
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Tap the button below to add your first reminder",
                                          style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: filteredList.length,
                                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final item = filteredList[index];
                                      final isCredit = item.type == "Credit";
                                      final dueDateInfo = _getDueDateInfo(item.dueDate);

                                      return _reminderCard(
                                        reminder: item,
                                        isCredit: isCredit,
                                        formattedAmount: _formatCurrency(item.amount),
                                        dueDateInfo: dueDateInfo,
                                        onEdit: () => _showReminderFormSheet(existingReminder: item),
                                        onDelete: () => _confirmDeleteReminder(item),
                                      );
                                    },
                                  ),

                                const SizedBox(height: 24),

                                // Add Reminder Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _showReminderFormSheet(),
                                    icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 22),
                                    label: const Text(
                                      "ADD NEW REMINDER",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF6B00),
                                      elevation: 2,
                                      shadowColor: const Color(0xFFFF6B00).withValues(alpha: 0.4),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentIndex: 2,
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF062B52) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF062B52) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? iconColor : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: iconColor.withValues(alpha: 0.12),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderCard({
    required Reminder reminder,
    required bool isCredit,
    required String formattedAmount,
    required DueDateInfo dueDateInfo,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final themeColor = isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dueDateInfo.isOverdue ? Colors.red.shade200 : const Color(0xFFF1F5F9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: themeColor.withValues(alpha: 0.12),
            child: Icon(
              isCredit ? Icons.person_rounded : Icons.store_rounded,
              color: themeColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: themeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isCredit ? "To Receive" : "To Pay",
                        style: TextStyle(
                          fontSize: 11,
                          color: themeColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: dueDateInfo.bgColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        dueDateInfo.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: dueDateInfo.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formattedAmount,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isCredit ? const Color(0xFF0F172A) : const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(4),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF64748B),
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red.shade400,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DueDateInfo {
  final String label;
  final Color color;
  final Color bgColor;
  final bool isOverdue;
  final bool isToday;

  DueDateInfo({
    required this.label,
    required this.color,
    required this.bgColor,
    this.isOverdue = false,
    this.isToday = false,
  });
}

class _ReminderFormBottomSheet extends StatefulWidget {
  final Reminder? existingReminder;
  final Function(String, double, String, DateTime) onSave;

  const _ReminderFormBottomSheet({
    this.existingReminder,
    required this.onSave,
  });

  @override
  State<_ReminderFormBottomSheet> createState() => _ReminderFormBottomSheetState();
}

class _ReminderFormBottomSheetState extends State<_ReminderFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late String _type;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReminder;
    _nameController = TextEditingController(text: existing?.name ?? "");
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(0) : "",
    );
    _type = existing?.type ?? "Credit";
    _selectedDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF062B52),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingReminder != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? "Edit Reminder" : "Add New Reminder",
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF062B52),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Name Field
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: "Party / Person Name",
                  hintText: "e.g. Ramesh Kumar / Sharma Traders",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter party or person name";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Amount Field
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Amount (₹)",
                  hintText: "e.g. 5000",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter amount";
                  }
                  final amount = double.tryParse(value.trim());
                  if (amount == null || amount <= 0) {
                    return "Please enter a valid amount greater than 0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Transaction Type Selector
              const Text(
                "Transaction Type",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text(
                          "To Receive (Credit)",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      selected: _type == "Credit",
                      selectedColor: const Color(0xFF10B981).withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: _type == "Credit" ? const Color(0xFF047857) : const Color(0xFF64748B),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _type = "Credit";
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text(
                          "To Pay (Debit)",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      selected: _type == "Debit",
                      selectedColor: const Color(0xFFEF4444).withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: _type == "Debit" ? const Color(0xFFB91C1C) : const Color(0xFF64748B),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _type = "Debit";
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Date Picker Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Due Date",
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF062B52),
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => _selectDate(context),
                      icon: const Icon(Icons.calendar_month_rounded, color: Color(0xFFFF6B00)),
                      label: const Text(
                        "Change Date",
                        style: TextStyle(
                          color: Color(0xFFFF6B00),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("CANCEL"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final name = _nameController.text.trim();
                          final amount = double.parse(_amountController.text.trim());
                          widget.onSave(name, amount, _type, _selectedDate);
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B00),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isEditing ? "UPDATE" : "SAVE",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}