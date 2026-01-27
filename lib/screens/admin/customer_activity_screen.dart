// screens/customer_activity_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database_helper.dart';
import '../../models/lead.dart' hide Lead;

class CustomerActivityScreen extends StatefulWidget {
  final Lead? selectedLead;
  const CustomerActivityScreen({super.key,this.selectedLead});
  const CustomerActivityScreen.withLead(Lead lead, {super.key})
      : selectedLead = lead;
  @override
  State<CustomerActivityScreen> createState() => _CustomerActivityScreenState();
}

class _CustomerActivityScreenState extends State<CustomerActivityScreen> {
  List<Map<String, dynamic>> _activities = [];
  bool _isLoading = true;
  double _loanBalance = 0.0;
  Map<String, dynamic> _stats = {};
  int _userId = 0;
  List<Lead> _leads = [];
  Lead? _selectedLead;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedLead != null) {
      _selectedLead = widget.selectedLead;
      print('CustomerActivityScreen: Using passed lead: ${_selectedLead!.name}');
    }
    _initializeData();

  }

  Future<void> _initializeData() async {
    await _loadUserId();
    await _loadLeads();
    // Don't call _loadActivities() here - it will be called from _loadLeads()
    // if a lead is selected
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('userId') ?? 1;
    setState(() {
      _userId = userId;
    });
  }

  Future<void> _loadLeads() async {
    try {
      final dbHelper = DatabaseHelper();
      _leads = await dbHelper.getLeadsByUserId(_userId);

      if (_leads.isNotEmpty) {
        setState(() {
          _selectedLead = _leads.first;
        });
        // Now that _selectedLead is set, load activities
        await _loadActivities();
      } else {
        // No leads available
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading leads: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadActivities() async {
    if (_selectedLead == null || _selectedLead!.id == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final dbHelper = DatabaseHelper();
      final activities = await dbHelper.getLeadActivities(_userId, _selectedLead!.id!);
      final balance = await dbHelper.getLoanBalance(_userId, _selectedLead!.id!);
      final stats = await dbHelper.getActivityStats(_userId, _selectedLead!.id!);

      setState(() {
        _activities = activities;
        _loanBalance = balance;
        _stats = stats;
      });
    } catch (e) {
      print('Error loading activities: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'call':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.phone, color: Colors.green, size: 20),
        );
      case 'followup':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.update, color: Colors.orange, size: 20),
        );
      case 'order':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.shopping_cart, color: Colors.blue, size: 20),
        );
      case 'loan':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.money, color: Colors.purple, size: 20),
        );
      case 'payment':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.payments, color: Colors.green, size: 20),
        );
      case 'meeting':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.people, color: Colors.red, size: 20),
        );
      case 'note':
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.note, color: Colors.grey, size: 20),
        );
      default:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.history, color: Colors.blue, size: 20),
        );
    }
  }

  String _getActivityTitle(String type) {
    switch (type.toLowerCase()) {
      case 'call': return '📞 Called customer';
      case 'followup': return '⏰ Follow-up done';
      case 'order': return '📦 Order placed';
      case 'loan': return '💰 Loan given';
      case 'payment': return '💵 Payment received';
      case 'meeting': return '👥 Meeting held';
      case 'note': return '📝 Note added';
      default: return type;
    }
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final date = DateTime.parse(activity['date'] as String);
    final formattedDate = DateFormat('MMM dd, yyyy').format(date);
    final formattedTime = DateFormat('hh:mm a').format(date);
    final type = activity['type'] as String;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildActivityIcon(type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getActivityTitle(type),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity['notes'] as String? ?? 'No description',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$formattedDate • $formattedTime',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (activity['duration'] != null && (activity['duration'] as int) > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.timer,
                                size: 12,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${activity['duration']} min',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (activity['followUpDate'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Colors.orange.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Follow-up: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(activity['followUpDate'] as String))}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerHeader() {
    if (_selectedLead == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: const Center(
          child: Text('No lead selected'),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF0175FF).withOpacity(0.1),
            radius: 30,
            child: Text(
              _selectedLead!.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0175FF),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedLead!.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedLead!.company,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                if (_selectedLead!.phone != null && _selectedLead!.phone!.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        _selectedLead!.phone!,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (_loanBalance > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.shade100),
              ),
              child: Text(
                'Owes: \$${_loanBalance.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    if (_selectedLead == null) {
      return const SizedBox.shrink();
    }

    final total = _stats['totalActivities'] ?? 0;
    final byType = _stats['byType'] ?? {};

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Activity Summary',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Total', total.toString()),
              _buildStatItem('Calls', (byType['call'] ?? 0).toString()),
              _buildStatItem('Follow-ups', (byType['followup'] ?? 0).toString()),
              _buildStatItem('Orders', (byType['order'] ?? 0).toString()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.blue,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.blue.shade700,
          ),
        ),
      ],
    );
  }

  void _showAddActivityDialog() {
    if (_selectedLead == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No lead selected'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return AddActivityBottomSheet(
          lead: _selectedLead!,
          userId: _userId,
          onActivityAdded: _loadActivities,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    if (_selectedLead == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 56, color: Colors.grey),
            SizedBox(height: 16),
            Text('No lead available'),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history,
              size: 56,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Activities Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Start tracking interactions with ${_selectedLead!.name}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _showAddActivityDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add First Activity'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0175FF),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeadSelector() {
    if (_leads.isEmpty) {
      return const ListTile(
        title: Text('No leads available'),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: DropdownButton<Lead>(
        value: _selectedLead,
        isExpanded: true,
        hint: const Text('Select a lead'),
        items: _leads.map((lead) {
          return DropdownMenuItem<Lead>(
            value: lead,
            child: Text('${lead.name} - ${lead.company}'),
          );
        }).toList(),
        onChanged: (Lead? newValue) async {
          if (newValue != null) {
            setState(() {
              _selectedLead = newValue;
              _isLoading = true;
            });
            await _loadActivities();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Activity'),
        backgroundColor: const Color(0xFF0175FF),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadActivities,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildLeadSelector(),
          if (_selectedLead != null) _buildCustomerHeader(),
          if (_selectedLead != null) _buildStatsCard(),
          if (_selectedLead != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Activity Timeline',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Chip(
                    label: Text('${_activities.length} activities'),
                    backgroundColor: Colors.blue.shade50,
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _selectedLead == null
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 56, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Select a lead to view activities'),
                ],
              ),
            )
                : _activities.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadActivities,
              child: ListView.builder(
                itemCount: _activities.length,
                itemBuilder: (context, index) {
                  return _buildActivityItem(_activities[index]);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedLead != null
          ? FloatingActionButton(
        onPressed: _showAddActivityDialog,
        backgroundColor: const Color(0xFF0175FF),
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }
}

// Bottom sheet for adding activities
class AddActivityBottomSheet extends StatefulWidget {
  final Lead lead;
  final int userId;
  final VoidCallback onActivityAdded;

  const AddActivityBottomSheet({
    super.key,
    required this.lead,
    required this.userId,
    required this.onActivityAdded,
  });

  @override
  State<AddActivityBottomSheet> createState() => _AddActivityBottomSheetState();
}

class _AddActivityBottomSheetState extends State<AddActivityBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _activityTypes = [
    'call',
    'followup',
    'order',
    'loan',
    'payment',
    'meeting',
    'note'
  ];

  String _selectedType = 'call';
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  DateTime? _followUpDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _selectFollowUpDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _followUpDate = picked;
      });
    }
  }

  Future<void> _submitActivity() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final dbHelper = DatabaseHelper();

      double? amount;
      if (_amountController.text.isNotEmpty) {
        amount = double.tryParse(_amountController.text);
      }

      int? duration;
      if (_durationController.text.isNotEmpty) {
        duration = int.tryParse(_durationController.text);
      }

      await dbHelper.addCustomerActivity(
        leadId: widget.lead.id!,
        userId: widget.userId,
        type: _selectedType,
        description: _descriptionController.text,
        amount: amount,
        followUpDate: _followUpDate,
        duration: duration,
      );

      widget.onActivityAdded();
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error adding activity: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Activity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),

            // Activity Type
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Activity Type',
                border: OutlineInputBorder(),
              ),
              items: _activityTypes.map((type) {
                String displayText;
                switch (type) {
                  case 'call': displayText = '📞 Call Customer'; break;
                  case 'followup': displayText = '⏰ Follow-up'; break;
                  case 'order': displayText = '📦 Order Placed'; break;
                  case 'loan': displayText = '💰 Loan Given'; break;
                  case 'payment': displayText = '💵 Payment Received'; break;
                  case 'meeting': displayText = '👥 Meeting'; break;
                  case 'note': displayText = '📝 Note'; break;
                  default: displayText = type;
                }

                return DropdownMenuItem(
                  value: type,
                  child: Text(displayText),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select activity type';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                hintText: 'What happened?',
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter description';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Amount (for loan/payment/order)
            if (_selectedType == 'loan' || _selectedType == 'payment' || _selectedType == 'order')
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Amount (${_selectedType == 'loan' ? 'Loan' : _selectedType == 'payment' ? 'Payment' : 'Order'})',
                  border: const OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if ((_selectedType == 'loan' || _selectedType == 'payment') &&
                      (value == null || value.isEmpty)) {
                    return 'Please enter amount';
                  }
                  return null;
                },
              ),

            if (_selectedType == 'loan' || _selectedType == 'payment' || _selectedType == 'order')
              const SizedBox(height: 16),

            // Duration (for call/meeting)
            if (_selectedType == 'call' || _selectedType == 'meeting')
              TextFormField(
                controller: _durationController,
                decoration: InputDecoration(
                  labelText: 'Duration (minutes)',
                  border: const OutlineInputBorder(),
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
              ),

            if (_selectedType == 'call' || _selectedType == 'meeting')
              const SizedBox(height: 16),

            // Follow-up Date
            if (_selectedType == 'followup' || _selectedType == 'call' || _selectedType == 'meeting')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Follow-up Date'),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectFollowUpDate,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _followUpDate == null
                                ? 'Select follow-up date'
                                : DateFormat('MMM dd, yyyy').format(_followUpDate!),
                            style: TextStyle(
                              color: _followUpDate == null
                                  ? Colors.grey.shade600
                                  : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitActivity,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0175FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('Add Activity', style: TextStyle(fontSize: 16)),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}