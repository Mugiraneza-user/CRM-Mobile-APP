import 'package:flutter/material.dart';
import '/components/navigation_bar.dart';
import '/database/database_helper.dart' ;
import '/models/lead.dart' as hide ; // Import Lead model to get phone numbers
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';


import 'customer_activity_screen.dart'; // Add for launching calls/SMS

// Add to pubspec.yaml: url_launcher: ^6.0.0

// Entry point
void main() {
  runApp(const MessageScreen());
}

// Main App
class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        brightness: Brightness.light,
        primaryColor: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: const CommunicationsHub(),
    );
  }
}

// Communications Hub (renamed from ChatPage)
class CommunicationsHub extends StatefulWidget {
  const CommunicationsHub({super.key});

  @override
  State<CommunicationsHub> createState() => _CommunicationsHubState();
}

class _CommunicationsHubState extends State<CommunicationsHub> {
  List<Lead> _leads = []; // Changed from Chat to Lead
  List<Lead> _todaysFollowUp = [];
  List<FollowUpItem> _todaysFollowUps = [];
  bool _isLoading = true;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoadingFollowUps = false;
  int _userId = 1;
  @override
  void initState() {
    super.initState();
    print('🚀 INIT: User ID is $_userId');
    _loadLeads();
    // _loadUserId();
    _loadTodaysFollowUps();
    _debugAndInitialize();
  }

  Future<void> _debugAndInitialize() async {
    print('=== DEBUG START ===');

    // Check SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print('All SharedPreferences keys: ${prefs.getKeys()}');

    // Check userId specifically
    final userId = prefs.getInt('userId');
    print('Stored userId: $userId');

    // If null or 0, set it to 1
    if (userId == null || userId == 0) {
      print('WARNING: userId is $userId. Setting to 1.');
      await prefs.setInt('userId', 1);
      _userId = 1;
    } else {
      _userId = userId;
    }

    print('Final userId: $_userId');

    // Now load data
    await _loadLeads();
    await _loadTodaysFollowUps();

    print('=== DEBUG END ===');
  }
  // Future<void> _loadUserId() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   int userId = prefs.getInt('userId') ?? 1;
  //   print('DEBUG: Loaded user ID from SharedPreferences: $userId');
  //   setState(() {
  //     _userId = userId;
  //   });
  // }
  Future<void> _loadTodaysFollowUps() async {
    setState(() {
      _isLoadingFollowUps = true;
    });

    try {
      final dbHelper = DatabaseHelper();

      print('Loading follow-ups for user: $_userId');

      // First, get ALL interactions
      final allInteractions = await dbHelper.getInteractionsByUserId(_userId);
      print('Found ${allInteractions.length} total interactions');

      final today = DateTime.now();
      final todayString = DateFormat('yyyy-MM-dd').format(today);
      print('Today is: $todayString');

      // Get all leads for this user
      final allLeads = await dbHelper.getLeadsByUserId(_userId);
      print('Found ${allLeads.length} leads');

      final todayItems = <FollowUpItem>[];

      for (final lead in allLeads) {
        print('Checking lead: ${lead.name} (ID: ${lead.id})');

        // Get interactions for this specific lead
        final leadInteractions = allInteractions.where((interaction) {
          final leadId = interaction['leadId'];
          // Handle different types - convert both to String for comparison
          final interactionLeadId = leadId?.toString();
          final currentLeadId = lead.id?.toString();
          return interactionLeadId == currentLeadId;
        }).toList();

        print('Lead ${lead.name} has ${leadInteractions.length} interactions');

        if (leadInteractions.isEmpty) {
          print('Skipping ${lead.name} - no interactions');
          continue;
        }

        // Find nearest future follow-up or most recent activity
        Map<String, dynamic>? selectedInteraction;
        DateTime? selectedDate;
        bool isFollowUp = false;

        // First, check for today's follow-up or nearest future follow-up
        DateTime? nearestFutureFollowUp;
        Map<String, dynamic>? nearestFutureInteraction;

        for (final interaction in leadInteractions) {
          final followUpDateStr = interaction['followUpDate'] as String?;
          if (followUpDateStr != null) {
            try {
              final followUpDate = DateTime.parse(followUpDateStr);
              final followUpDateFormatted = DateFormat('yyyy-MM-dd').format(followUpDate);

              if (followUpDateFormatted == todayString) {
                // Today's follow-up found
                selectedInteraction = interaction;
                selectedDate = followUpDate;
                isFollowUp = true;
                print('Found TODAY follow-up for ${lead.name}: ${interaction['type']}');
                break;
              } else if (followUpDate.isAfter(today)) {
                // Check if this is the nearest future follow-up
                if (nearestFutureFollowUp == null || followUpDate.isBefore(nearestFutureFollowUp)) {
                  nearestFutureFollowUp = followUpDate;
                  nearestFutureInteraction = interaction;
                }
              }
            } catch (e) {
              print('Error parsing follow-up date for ${lead.name}: $e');
            }
          }
        }

        // If no today's follow-up, use the nearest future follow-up
        if (selectedInteraction == null && nearestFutureInteraction != null) {
          selectedInteraction = nearestFutureInteraction;
          selectedDate = nearestFutureFollowUp;
          isFollowUp = true;
          print('Found FUTURE follow-up for ${lead.name}: ${DateFormat('yyyy-MM-dd').format(selectedDate!)}');
        }

        // If still no follow-up, find the most recent activity
        if (selectedInteraction == null) {
          // Sort interactions by date (newest first)
          leadInteractions.sort((a, b) {
            try {
              final dateA = DateTime.parse(a['date'] as String);
              final dateB = DateTime.parse(b['date'] as String);
              return dateB.compareTo(dateA);
            } catch (e) {
              return 0;
            }
          });

          final mostRecent = leadInteractions.first;
          selectedInteraction = mostRecent;
          isFollowUp = false;

          try {
            final interactionDate = DateTime.parse(mostRecent['date'] as String);
            selectedDate = interactionDate;
            print('Using RECENT activity for ${lead.name}: ${interactionDate}');
          } catch (e) {
            selectedDate = DateTime.now();
          }
        }

        if (selectedInteraction != null && selectedDate != null) {
          todayItems.add(FollowUpItem(
            lead: lead,
            interaction: selectedInteraction,
            followUpDate: selectedDate,
            isFollowUp: isFollowUp,
          ));
          print('Added ${lead.name} to follow-ups (${isFollowUp ? 'follow-up' : 'recent activity'})');
        }
      }

      // Sort: today's follow-ups first, then future follow-ups, then recent activities
      todayItems.sort((a, b) {
        final aDate = a.followUpDate;
        final bDate = b.followUpDate;
        final aIsToday = DateFormat('yyyy-MM-dd').format(aDate) == todayString;
        final bIsToday = DateFormat('yyyy-MM-dd').format(bDate) == todayString;

        if (aIsToday && !bIsToday) return -1;
        if (!aIsToday && bIsToday) return 1;

        // If both are follow-ups or both are recent, sort by date
        if (a.isFollowUp && b.isFollowUp) {
          return aDate.compareTo(bDate); // Earlier dates first
        }

        if (!a.isFollowUp && !b.isFollowUp) {
          return bDate.compareTo(aDate); // Recent activities: newer first
        }

        // Follow-ups come before recent activities
        if (a.isFollowUp && !b.isFollowUp) return -1;
        return 1;
      });

      // Limit to max 5 items for better UI
      final limitedItems = todayItems.take(5).toList();

      print('Total follow-up items found: ${todayItems.length}');
      print('Limited to: ${limitedItems.length} items');

      setState(() {
        _todaysFollowUps = limitedItems;
      });
    } catch (e) {
      print('Error loading follow-ups: $e');
      setState(() {
        _todaysFollowUps = [];
      });
    } finally {
      setState(() {
        _isLoadingFollowUps = false;
      });
    }
  }
  String _getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'call': return '📞';
      case 'followup': return '⏰';
      case 'order': return '📦';
      case 'loan': return '💰';
      case 'payment': return '💵';
      case 'meeting': return '👥';
      case 'note': return '📝';
      default: return '📋';
    }
  }

  String _getActivitySummary(String type, Map<String, dynamic> interaction) {
    final notes = interaction['notes'] as String? ?? '';
    final duration = interaction['duration'] as int?;
    final amount = interaction['amount'] as double?;

    final hasFollowUp = interaction['followUpDate'] != null;

    switch (type.toLowerCase()) {
      case 'call':
        final durationText = duration != null ? ' ($duration min)' : '';
        return hasFollowUp ? 'Follow-up call$durationText' : 'Call$durationText';
      case 'followup':
        return 'Follow-up required';
      case 'order':
        final amountText = amount != null ? ': \$${amount.toStringAsFixed(2)}' : '';
        return 'Order$amountText';
      case 'loan':
        final amountText = amount != null ? ': \$${amount.toStringAsFixed(2)}' : '';
        return 'Loan$amountText';
      case 'payment':
        final amountText = amount != null ? ': \$${amount.toStringAsFixed(2)}' : '';
        return 'Payment$amountText';
      case 'meeting':
        final durationText = duration != null ? ' ($duration min)' : '';
        return hasFollowUp ? 'Follow-up meeting$durationText' : 'Meeting$durationText';
      case 'note':
        return notes.isNotEmpty && notes.length > 30
            ? '${notes.substring(0, 30)}...'
            : notes;
      default:
        return notes.isNotEmpty && notes.length > 30
            ? '${notes.substring(0, 30)}...'
            : notes;
    }
  }
  String _getFollowUpTimeDisplay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final compareDate = DateTime(date.year, date.month, date.day);

    final difference = compareDate.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference > 1 && difference <= 7) {
      return 'In $difference days';
    } else if (difference > 7) {
      final weeks = (difference / 7).floor();
      return 'In $weeks weeks';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference < -1 && difference >= -7) {
      return '${-difference} days ago';
    } else {
      return '${DateFormat('MMM dd').format(date)}';
    }
  }
  Color _getActivityColor(String type) {
    switch (type.toLowerCase()) {
      case 'call': return Colors.green;
      case 'followup': return Colors.orange;
      case 'order': return Colors.blue;
      case 'loan': return Colors.purple;
      case 'payment': return Colors.green;
      case 'meeting': return Colors.red;
      case 'note': return Colors.grey;
      default: return Colors.blue;
    }
  }

  Future<void> _loadLeads() async {
    setState(() => _isLoading = true);

    try {
      final userId = await _getCurrentUserId();

      // Use the SAME approach as your Leads Screen
      final dbHelper = DatabaseHelper();
      _leads = await dbHelper.getLeadsByUserId(userId);

      _todaysFollowUp = _leads.where((lead) => true).toList();

    } catch (e) {
      print('Error loading leads: $e');
      _leads = [];
      _todaysFollowUp = [];
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<int> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId') ?? 1;
  }

  // Launch phone call
  Future<void> _callLead(Lead lead) async {
    if (lead.phone == null || lead.phone!.isEmpty) {
      _showError('No phone number for ${lead.name}');
      return;
    }

    final url = Uri.parse('tel:${lead.phone}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      // After call, you can log it
      _logCommunication(lead, 'call', 'Called ${lead.name}');
    } else {
      _showError('Cannot make call');
    }
  }

  // Launch SMS
  Future<void> _smsLead(Lead lead) async {
    if (lead.phone == null || lead.phone!.isEmpty) {
      _showError('No phone number for ${lead.name}');
      return;
    }

    final url = Uri.parse('sms:${lead.phone}?body=Hi ${lead.name}, ');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      _logCommunication(lead, 'sms', 'Sent SMS to ${lead.name}');
    } else {
      _showError('Cannot send SMS');
    }
  }

  // Launch WhatsApp
  Future<void> _whatsappLead(Lead lead) async {
    if (lead.phone == null || lead.phone!.isEmpty) {
      _showError('No phone number for ${lead.name}');
      return;
    }

    // Clean phone number (remove +, spaces, etc.)
    String cleanPhone = lead.phone!.replaceAll(RegExp(r'[+\s]'), '');
    final url = Uri.parse('https://wa.me/$cleanPhone?text=Hi ${lead.name}, ');

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      _logCommunication(lead, 'whatsapp', 'Sent WhatsApp to ${lead.name}');
    } else {
      _showError('Cannot open WhatsApp');
    }
  }

  // Launch Email
  Future<void> _emailLead(Lead lead) async {
    if (lead.email == null || lead.email!.isEmpty) {
      _showError('No email for ${lead.name}');
      return;
    }

    final url = Uri.parse('mailto:${lead.email}?subject=Hello&body=Hi ${lead.name}, ');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      _logCommunication(lead, 'email', 'Sent email to ${lead.name}');
    } else {
      _showError('Cannot send email');
    }
  }

  // Log communication (simplified - you'll need to add Communication model later)
  Future<void> _logCommunication(Lead lead, String type, String message) async {
    // Show quick log dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log Interaction with ${lead.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You just $type ${lead.name}'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Add notes about this interaction...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Set follow-up:'),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: '3 days',
                  items: ['Tomorrow', '3 days', '1 week', '2 weeks']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (value) {},
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              // Save to database here
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Interaction logged with ${lead.name}')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: const Color(0xFF0175FF),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading communications...',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF0175FF).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline,
              color: Color(0xFF0175FF),
              size: 56,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Leads Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add leads to start communicating',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              // Navigate to add lead screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0175FF),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Add First Lead',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header - Renamed to COMMUNICATIONS
            _buildHeader(),

            // Search Bar
            _buildSearchBar(),

            // Today's Follow-ups Section (NEW)
            if (_todaysFollowUps.isNotEmpty)
              _buildFollowUpSection(),

            // Divider
            Container(
              height: 1,
              color: Colors.grey.shade200,
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),

            // Main content
            Expanded(
              child: _isLoading
                  ? _buildLoadingIndicator()
                  : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // Changed from "Message" to "All Leads"
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "All Leads",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Leads List (instead of Chat Section)
                    if (_leads.isNotEmpty)
                      _buildLeadsSection(),

                    // Empty state if no leads
                    if (_leads.isEmpty)
                      _buildEmptyState(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomNavigationBar(initialIndex: 2),
    );
  }

  // Header - Updated title
  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Communications",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          Row(
            children: [
              Icon(Icons.more_vert, color: Colors.black, size: 24),
            ],
          ),
        ],
      ),
    );
  }

  // Search bar - Updated hint text
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(Icons.search, color: Colors.grey.shade600, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                style: const TextStyle(color: Colors.black, fontSize: 15),
                decoration: InputDecoration(
                  hintText: "Search leads...",
                  hintStyle: TextStyle(color: Colors.grey.shade600),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (query) {
                  _searchLeads(query);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // // Today's Follow-ups Section (NEW)
  // Widget _buildFollowUpSection() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Padding(
  //         padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             const Text(
  //               "Today's Follow-ups",
  //               style: TextStyle(
  //                 fontSize: 16,
  //                 fontWeight: FontWeight.w600,
  //                 color: Colors.black87,
  //               ),
  //             ),
  //             Chip(
  //               label: Text('${_todaysFollowUps.length} leads'),
  //               backgroundColor: const Color(0xFF0175FF).withOpacity(0.1),
  //             ),
  //           ],
  //         ),
  //       ),
  //       SizedBox(
  //         height: 160,
  //         child: ListView.builder(
  //           scrollDirection: Axis.horizontal,
  //           padding: const EdgeInsets.symmetric(horizontal: 20),
  //           itemCount: _todaysFollowUps.length,
  //           itemBuilder: (context, index) {
  //             return _buildFollowUpCard(_todaysFollowUps[index]);
  //           },
  //         ),
  //       ),
  //       const SizedBox(height: 16),
  //     ],
  //   );
  // }
  //
  // Widget _buildFollowUpCard(Lead lead) {
  //   return Container(
  //     width: 200,
  //     margin: const EdgeInsets.only(right: 12),
  //     padding: const EdgeInsets.all(12),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFF0175FF).withOpacity(0.05),
  //       borderRadius: BorderRadius.circular(16),
  //       border: Border.all(
  //         color: const Color(0xFF0175FF).withOpacity(0.2),
  //         width: 1,
  //       ),
  //     ),
  //       child: ClipRRect( // prevents visual overflow
  //         borderRadius: BorderRadius.circular(16),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Text(
  //           lead.name,
  //           style: const TextStyle(
  //             fontSize: 16,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.black87,
  //           ),
  //           maxLines: 1,
  //           overflow: TextOverflow.ellipsis,
  //         ),
  //         if (lead.phone != null) ...[
  //           const SizedBox(height: 4),
  //           Text(
  //             lead.phone!,
  //             maxLines: 1,
  //             overflow: TextOverflow.ellipsis,
  //             style: TextStyle(
  //               fontSize: 14,
  //               color: Colors.grey.shade600,
  //             ),
  //           ),
  //         ],
  //         const SizedBox(height: 8),
  //         Wrap(
  //           spacing: 8,
  //           runSpacing: 4,
  //           children: [
  //             ActionChip(
  //               avatar: const Icon(Icons.phone, size: 16),
  //               label: const Text('Call'),
  //               onPressed: () => _callLead(lead),
  //             ),
  //             ActionChip(
  //               avatar: const Icon(Icons.message, size: 16),
  //               label: const Text('SMS'),
  //               onPressed: () => _smsLead(lead),
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //       ),
  //   );
  // }







  Widget _buildFollowUpCard(FollowUpItem item) {
    final type = item.interaction['type'] as String? ?? 'followup';
    final activityIcon = _getActivityIcon(type);
    final activitySummary = _getActivitySummary(type, item.interaction);
    final activityColor = _getActivityColor(type);
    final timeDisplay = _getFollowUpTimeDisplay(item.followUpDate);
    final isToday = timeDisplay == 'Today';

    return GestureDetector(
      onTap: () {
        // Navigate to customer activity screen for this lead
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>  CustomerActivityScreen.withLead(item.lead),
          ),
        );
      },
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lead Info
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF0175FF).withOpacity(0.1),
                      radius: 20,
                      child: Text(
                        item.lead.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0175FF),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.lead.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            item.lead.company,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Activity Type Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: activityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(activityIcon),
                      const SizedBox(width: 4),
                      Text(
                        type.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: activityColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Activity Summary
                Text(
                  activitySummary,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Date and Status
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM dd, yyyy').format(item.followUpDate),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isToday
                            ? Colors.orange.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        timeDisplay,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isToday ? Colors.orange : Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFollowUpSection() {
    if (_isLoadingFollowUps) {
      return _buildFollowUpLoading();
    }

    if (_todaysFollowUps.isEmpty) {
      return _buildEmptyFollowUpState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Follow-ups",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Chip(
                label: Text('${_todaysFollowUps.length} leads'),
                backgroundColor: const Color(0xFF0175FF).withOpacity(0.1),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180, // Increased slightly for better content
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _todaysFollowUps.length,
            itemBuilder: (context, index) {
              return _buildFollowUpCard(_todaysFollowUps[index]);
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildFollowUpLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 150,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 60,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 12),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.grey,
                              radius: 20,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 100,
                                    height: 16,
                                    child: ColoredBox(color: Colors.grey),
                                  ),
                                  SizedBox(height: 4),
                                  SizedBox(
                                    width: 80,
                                    height: 12,
                                    child: ColoredBox(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildEmptyFollowUpState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Follow-ups",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Chip(
                label: const Text('0 leads'),
                backgroundColor: Colors.grey.shade200,
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Icon(
                Icons.calendar_today,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              const Text(
                'No Follow-ups Scheduled',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Schedule activities with customers to see them here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),

            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // Leads Section (instead of Chat Section)
  Widget _buildLeadsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _leads.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildLeadCard(_leads[index]);
            },
          ),
        ],
      ),
    );
  }

  // Lead Card (instead of Chat Item)
  Widget _buildLeadCard(Lead lead) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Lead Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF0175FF).withOpacity(0.1),
                child: Text(
                  lead.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0175FF),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Lead Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (lead.phone != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        lead.phone!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (lead.company != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        lead.company!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              // Lead Score
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getScoreColor(lead.score).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getScoreColor(lead.score).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Score: ${lead.score.toStringAsFixed(1)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getScoreColor(lead.score),
                  ),
                ),
              ),
            ],
          ),

          // Quick Action Buttons (NEW - THE CORE FUNCTIONALITY)
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: Colors.grey.shade100,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                icon: Icons.phone,
                label: 'Call',
                color: Colors.green,
                onPressed: () => _callLead(lead),
              ),
              _buildActionButton(
                icon: Icons.message,
                label: 'SMS',
                color: Colors.blue,
                onPressed: () => _smsLead(lead),
              ),
              _buildActionButton(
                icon: Icons.chat,
                label: 'WhatsApp',
                color: Colors.green.shade700,
                onPressed: () => _whatsappLead(lead),
              ),
              if (lead.email != null && lead.email!.isNotEmpty)
                _buildActionButton(
                  icon: Icons.email,
                  label: 'Email',
                  color: Colors.red,
                  onPressed: () => _emailLead(lead),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: color, size: 24),
          style: IconButton.styleFrom(
            backgroundColor: color.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 8) return Colors.green;
    if (score >= 6) return Colors.blue;
    if (score >= 4) return Colors.orange;
    return Colors.red;
  }

  Future<void> _searchLeads(String query) async {
    try {
      final userId = await _getCurrentUserId();

      if (query.isEmpty) {
        await _loadLeads();
        return;
      }

      // Get database instance directly
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
      SELECT * FROM leads 
      WHERE userId = ? AND (name LIKE ? OR email LIKE ? OR company LIKE ? OR phone LIKE ?)
      ORDER BY createdAt DESC
    ''', [userId, '%$query%', '%$query%', '%$query%', '%$query%']);

      // Convert using your models/lead.dart Lead.fromMap
      final searchResults = result.map((map) => Lead.fromMap(map)).toList();

      setState(() {
        _leads = searchResults;
        _todaysFollowUp = searchResults.where((lead) => true).toList();
      });
    } catch (e) {
      print('Error searching leads: $e');
    }
  }
}
class FollowUpItem {
  final Lead lead;
  final Map<String, dynamic> interaction;
  final DateTime followUpDate;
  final bool isFollowUp; // true for scheduled follow-ups, false for recent activities

  FollowUpItem({
    required this.lead,
    required this.interaction,
    required this.followUpDate,
    this.isFollowUp = true,
  });
}