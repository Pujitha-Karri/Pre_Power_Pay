import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/search_filter_widget.dart';
import './widgets/transaction_card_widget.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _allTransactions = [];
  List<Map<String, dynamic>> _filteredTransactions = [];
  Map<String, dynamic> _activeFilters = {};
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isRefreshing = false;
  String _householdId = '';
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserDataAndTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserDataAndTransactions() async {
    User? currentUser = _authService.currentUser;
    if (currentUser != null) {
      // Get household data from mock service
      final household = MockDataService.getHouseholdByUserId(currentUser.uid);
      
      if (household != null) {
        _householdId = household.id;
        await _loadTransactions();
      }
    }
  }

  Future<void> _loadTransactions() async {
    if (_householdId.isEmpty) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Get transactions from mock service instead of Firebase
      List<Map<String, dynamic>> transactions = MockDataService.getTransactionsByHouseholdId(_householdId);
      
      // Format dates for display
      for (var transaction in transactions) {
        if (transaction['timestamp'] is DateTime) {
          transaction['date'] = transaction['timestamp'] as DateTime;
        }
      }

      setState(() {
        _allTransactions.clear();
        _allTransactions.addAll(transactions);
        _filteredTransactions = List.from(_allTransactions);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading transactions: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreTransactions();
    }
  }

  Future<void> _loadMoreTransactions() async {
    // For mock implementation, we'll just return since we load all transactions at once
    if (_isLoading || _householdId.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate loading delay
    await Future.delayed(Duration(milliseconds: 500));

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshTransactions() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    await _loadTransactions();

    setState(() {
      _isRefreshing = false;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _applyFiltersAndSearch();
    });
  }

  void _onFiltersApplied(Map<String, dynamic> filters) {
    setState(() {
      _activeFilters = filters;
      _applyFiltersAndSearch();
    });
  }

  void _applyFiltersAndSearch() {
    List<Map<String, dynamic>> filtered = List.from(_allTransactions);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((transaction) {
        final token = (transaction['token'] ?? '').toString().toLowerCase();
        final amount = (transaction['amount'] ?? '').toString().toLowerCase();
        final date = _formatDate(transaction['date']).toLowerCase();
        final query = _searchQuery.toLowerCase();

        return token.contains(query) ||
            amount.contains(query) ||
            date.contains(query);
      }).toList();
    }

    // Apply date range filter
    if (_activeFilters['dateRange'] != null) {
      final DateTimeRange dateRange =
          _activeFilters['dateRange'] as DateTimeRange;
      filtered = filtered.where((transaction) {
        final transactionDate = transaction['date'] as DateTime;
        return transactionDate
                .isAfter(dateRange.start.subtract(Duration(days: 1))) &&
            transactionDate.isBefore(dateRange.end.add(Duration(days: 1)));
      }).toList();
    }

    // Apply amount range filter
    if (_activeFilters['amountRange'] != null) {
      final RangeValues amountRange =
          _activeFilters['amountRange'] as RangeValues;
      filtered = filtered.where((transaction) {
        final amount = double.tryParse(transaction['amount'] ?? '0') ?? 0;
        return amount >= amountRange.start && amount <= amountRange.end;
      }).toList();
    }

    // Apply status filter
    if (_activeFilters['status'] != null && _activeFilters['status'] != 'all') {
      final String status = _activeFilters['status'] as String;
      filtered = filtered.where((transaction) {
        return (transaction['status'] ?? '').toString().toLowerCase() ==
            status.toLowerCase();
      }).toList();
    }

    setState(() {
      _filteredTransactions = filtered;
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        currentFilters: _activeFilters,
        onFiltersApplied: _onFiltersApplied,
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';

    DateTime dateTime;
    if (date is DateTime) {
      dateTime = date;
    } else if (date is String) {
      dateTime = DateTime.tryParse(date) ?? DateTime.now();
    } else {
      return 'N/A';
    }

    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool hasActiveFilters = _activeFilters.isNotEmpty;
    final bool isSearchActive = _searchQuery.isNotEmpty;
    final bool showEmptyState = _filteredTransactions.isEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Transaction History'),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).appBarTheme.foregroundColor ??
                Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (hasActiveFilters || isSearchActive)
            IconButton(
              icon: Icon(
                Icons.clear_all,
                color: Theme.of(context).appBarTheme.foregroundColor ??
                    Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _activeFilters.clear();
                  _applyFiltersAndSearch();
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          SearchFilterWidget(
            onSearchChanged: _onSearchChanged,
            onFilterTap: _showFilterBottomSheet,
            hasActiveFilters: hasActiveFilters,
          ),

          // Active Filters Indicator
          if (hasActiveFilters) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'filter_alt',
                    color: Theme.of(context).colorScheme.primary,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_activeFilters.length} filter(s) active • ${_filteredTransactions.length} result(s)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Transaction List or Empty State
          Expanded(
            child: showEmptyState
                ? EmptyStateWidget(
                    isSearchResult: isSearchActive || hasActiveFilters,
                    onRechargePressed: () {
                      Navigator.pushNamed(context, '/recharge-screen');
                    },
                  )
                : RefreshIndicator(
                    onRefresh: _refreshTransactions,
                    color: Theme.of(context).colorScheme.primary,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: AlwaysScrollableScrollPhysics(),
                      itemCount:
                          _filteredTransactions.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _filteredTransactions.length) {
                          return Container(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          );
                        }

                        final transaction = _filteredTransactions[index];

                        return Slidable(
                          key: ValueKey(transaction['id']),
                          endActionPane: ActionPane(
                            motion: ScrollMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (context) =>
                                    _copyToken(transaction['id']),
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                icon: Icons.content_copy,
                                label: 'Copy',
                                borderRadius: BorderRadius.circular(12),
                              ),
                              SlidableAction(
                                onPressed: (context) =>
                                    _shareReceipt(transaction),
                                backgroundColor: Theme.of(context).colorScheme.secondary,
                                foregroundColor: Theme.of(context).colorScheme.onSecondary,
                                icon: Icons.share,
                                label: 'Share',
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ],
                          ),
                          child: TransactionCardWidget(
                            transaction: transaction,
                            onTap: () => _showTransactionDetails(transaction),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _copyToken(String? token) {
    if (token != null && token.isNotEmpty) {
      // In a real app, this would use Clipboard.setData
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Token copied to clipboard'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _shareReceipt(Map<String, dynamic> transaction) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Receipt details prepared for sharing'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showTransactionDetails(Map<String, dynamic> transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Transaction Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Date', _formatDate(transaction['timestamp'])),
            _buildDetailRow('Amount', '₹${transaction['amount']}'),
            _buildDetailRow('Units', '${transaction['units']} kWh'),
            _buildDetailRow('Status', transaction['status'] ?? 'N/A'),
            _buildDetailRow('Token', transaction['id'] ?? 'N/A'),
            _buildDetailRow(
                'Transaction ID', transaction['id'] ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          if (transaction['status'] == 'failed')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/recharge-screen');
              },
              child: Text('Retry'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}