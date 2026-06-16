import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/utils/image_url.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:intl/intl.dart';
import 'package:netyark/api_service/order_history.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/screens/profile/leave_review.dart';
import 'package:netyark/screens/profile/track_order.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String? selectedStatus;
  String? selectedDateFilter;
  bool isLoading = true;
  List<Map<String, dynamic>> allOrders = [];
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadOrderHistory();
  }

  Future<void> _loadOrderHistory() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final orders = await OrderHistoryService.fetchOrderHistory();
      setState(() {
        allOrders = orders;
      });
    } catch (e) {
      setState(() {
        errorMessage = ErrorMessages.loadData;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get filteredOrders {
    if (isLoading || errorMessage.isNotEmpty) return [];

    List<Map<String, dynamic>> filtered = List.from(allOrders);
    final DateFormat orderDateFormat = DateFormat('MM/dd/yy');

    if (selectedStatus != null) {
      filtered =
          filtered.where((order) => order['status'] == selectedStatus).toList();
    }

    if (selectedDateFilter != null) {
      final now = DateTime.now();

      filtered = filtered.where((order) {
        try {
          final purchaseDate = order['purchaseDate'];
          if (purchaseDate == null) {
            debugPrint(
                'Warning: purchaseDate is null for order ${order['orderNumber']}');
            return false;
          }

          DateTime orderDate;
          if (purchaseDate is String) {
            // Try parsing as ISO 8601 first
            try {
              orderDate = DateTime.parse(purchaseDate);
            } catch (e) {
              // Fallback to MM/dd/yy format
              try {
                orderDate = orderDateFormat.parse(purchaseDate);
              } catch (e) {
                debugPrint(
                    'Error: Failed to parse purchaseDate "$purchaseDate" for order ${order['orderNumber']}');
                return false;
              }
            }
          } else if (purchaseDate is DateTime) {
            orderDate = purchaseDate;
          } else {
            debugPrint(
                'Error: Invalid purchaseDate type ${purchaseDate.runtimeType} for order ${order['orderNumber']}');
            return false;
          }

          switch (selectedDateFilter) {
            case 'Last 3 months':
              return orderDate.isAfter(now.subtract(Duration(days: 90)));
            case 'Last 6 months':
              return orderDate.isAfter(now.subtract(Duration(days: 180)));
            case 'In 2025':
              return orderDate.year == 2025;
            case 'In 2024':
              return orderDate.year == 2024;
            default:
              return true;
          }
        } catch (e) {
          debugPrint('Error filtering order ${order['orderNumber']}: $e');
          return false;
        }
      }).toList();
    }

    debugPrint('Filtered orders count: ${filtered.length}');
    return filtered;
  }

  String _formatPurchaseDate(dynamic purchaseDate) {
    if (purchaseDate == null) return 'Unknown Date';

    try {
      DateTime dateTime;
      if (purchaseDate is String) {
        // Try parsing as ISO 8601 first
        try {
          dateTime = DateTime.parse(purchaseDate);
        } catch (e) {
          // Fallback to MM/dd/yy format
          try {
            dateTime = DateFormat('MM/dd/yy').parse(purchaseDate);
          } catch (e) {
            debugPrint('Error formatting purchaseDate "$purchaseDate": $e');
            return purchaseDate;
          }
        }
      } else if (purchaseDate is DateTime) {
        dateTime = purchaseDate;
      } else {
        debugPrint('Invalid purchaseDate type: ${purchaseDate.runtimeType}');
        return purchaseDate.toString();
      }
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      debugPrint('Error formatting purchaseDate: $e');
      return 'Unknown Date';
    }
  }

  // Fixed product image widget
  Widget _buildProductImage(Map<String, dynamic> order) {
    final productImage = order['productImage'];

    // If no image provided, show default icon
    if (productImage == null || productImage.toString().trim().isEmpty) {
      return Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.shopping_bag_outlined,
          size: 40,
          color: Colors.grey[600],
        ),
      );
    }

    final imageUrl = normalizeBackendImageUrl(productImage);
    final isNetworkImage =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: isNetworkImage
          ? Image.network(
              imageUrl,
              headers: apiAssetRequestHeaders(imageUrl),
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;

                return Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: CircularProgressIndicator.adaptive(
                      strokeWidth: 2,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 40,
                    color: Colors.grey[600],
                  ),
                );
              },
            )
          : Image.asset(
              imageUrl,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 40,
                    color: Colors.grey[600],
                  ),
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return AppScaffoldWithNav(
      currentIndex: 4,
      onTabChange: (index) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainNavigationWrapper(
              startIndex: index,
              isGuest: AuthService.isGuestMode,
            ),
          ),
        );
      },
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            shape: CircleBorder(
              side: BorderSide(
                width: 0.2,
              ),
            ),
          ),
        ),
        title: Text('All orders'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilterChip(
                  showCheckmark: false,
                  label: Text('All'),
                  labelStyle:
                      theme.textTheme.bodyLarge!.copyWith(color: Colors.white),
                  selected: true,
                  selectedColor: colorScheme.primary,
                  onSelected: (_) {
                    setState(() {
                      selectedStatus = null;
                      selectedDateFilter = null;
                    });
                  },
                ),
                FilterChip(
                  label: Row(
                    children: [
                      Text('By date'),
                      SizedBox(width: 5),
                      Icon(
                        Icons.keyboard_arrow_down_outlined,
                      ),
                    ],
                  ),
                  selected: selectedDateFilter != null,
                  onSelected: (_) {
                    showDateFilterModal(context, () {
                      setState(() {});
                    });
                  },
                ),
                FilterChip(
                  label: Text('Returns'),
                  selected: false,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: Row(
                    children: [
                      Text('Status'),
                      SizedBox(width: 5),
                      Icon(Icons.keyboard_arrow_down_outlined),
                    ],
                  ),
                  selected: selectedStatus != null,
                  onSelected: (_) => showStatusFilterModal(context),
                ),
              ],
            ),
          ),
          kVerticalMedSpace,
          // Content section
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator.adaptive())
                : errorMessage.isNotEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_off,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                ErrorMessages.toUserFriendly(errorMessage),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : filteredOrders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'images/order.png',
                                  width: 150,
                                  height: 150,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No orders yet',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Place your first order now',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredOrders.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 0.5,
                              thickness: 5,
                              color: colorScheme.onSecondary,
                            ),
                            itemBuilder: (context, index) {
                              final order = filteredOrders[index];

                              return Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Fixed product image widget
                                        _buildProductImage(order),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      order['orderNumber']
                                                              ?.toString() ??
                                                          'Unknown Order',
                                                      style: theme.textTheme
                                                          .titleMedium,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: _getStatusColor(
                                                          order['status']
                                                                  ?.toString() ??
                                                              'Unknown'),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              50),
                                                    ),
                                                    child: Text(
                                                      order['status']
                                                              ?.toString() ??
                                                          'Unknown',
                                                      style: theme
                                                          .textTheme.bodySmall!
                                                          .copyWith(
                                                        color: _getStatusTextColor(
                                                            order['status']
                                                                    ?.toString() ??
                                                                'Unknown'),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                'Purchased ${_formatPurchaseDate(order['purchaseDate'])}',
                                                style: theme
                                                    .textTheme.bodyMedium!
                                                    .copyWith(
                                                  color: Colors.grey,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                'Items in order: ${order['items']?.toString() ?? '0'}',
                                                style: theme
                                                    .textTheme.bodyMedium!
                                                    .copyWith(
                                                        color: Colors.grey),
                                              ),
                                              SizedBox(height: 8),
                                              SizedBox(
                                                child: OutlinedButton(
                                                  onPressed: () {
                                                    if (order['isDelivered'] ==
                                                        true) {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              LeaveReviewScreen(),
                                                        ),
                                                      );
                                                    } else {
                                                      final orderNumber = order[
                                                                  'orderNumber']
                                                              ?.toString() ??
                                                          'Unknown';
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              TrackOrderScreen(
                                                            orderNumber:
                                                                orderNumber,
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    side: BorderSide(
                                                      color:
                                                          colorScheme.onPrimary,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    order['isDelivered'] == true
                                                        ? 'Leave a review'
                                                        : 'Track Order',
                                                    style: theme
                                                        .textTheme.bodyMedium,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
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
  }

  void showStatusFilterModal(BuildContext context) {
    Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String? tempSelected = selectedStatus;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter order by status',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Options
                  ...['In delivery', 'Pending', 'Delivered'].map((status) {
                    final isSelected = tempSelected == status;
                    return GestureDetector(
                      onTap: () {
                        setModalState(() {
                          tempSelected = status;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.green
                                      : Colors.black87,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                color: isSelected
                                    ? Colors.green
                                    : Colors.transparent,
                              ),
                              child: isSelected
                                  ? Icon(Icons.check,
                                      size: 18, color: Colors.white)
                                  : null,
                            ),
                            SizedBox(width: 12),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  SizedBox(height: 30),

                  AppButton(
                      text: 'See results',
                      onPressed: () {
                        setState(() {
                          selectedStatus = tempSelected;
                        });
                        Navigator.pop(context);
                      }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showDateFilterModal(BuildContext context, VoidCallback onDateSelected) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String? tempSelectedDate = selectedDateFilter;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 40,
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter by date',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: 'All',
                    groupValue: tempSelectedDate ?? 'All',
                    onChanged: (value) {
                      setModalState(() {
                        tempSelectedDate = null;
                      });
                    },
                    activeColor: Colors.black,
                    title: Text(
                      'All',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ),
                  ...[
                    'Last 3 months',
                    'Last 6 months',
                    'In 2025',
                    'In 2024',
                  ].map((option) {
                    return RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: option,
                      groupValue: tempSelectedDate,
                      onChanged: (value) {
                        setModalState(() {
                          tempSelectedDate = value;
                        });
                      },
                      activeColor: Colors.black,
                      title: Text(
                        option,
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    );
                  }),
                  SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        selectedDateFilter = tempSelectedDate;
                      });
                      onDateSelected();
                      Navigator.pop(context);
                    },
                    child: Text(
                      'See results',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

Color _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return Colors.green[100]!;
    case 'in delivery':
      return Colors.blue[100]!;
    case 'pending':
      return Colors.orange[100]!;
    case 'processing':
      return Colors.yellow[100]!;
    case 'cancelled':
      return Colors.red[100]!;
    default:
      return Colors.grey[100]!;
  }
}

Color _getStatusTextColor(String status) {
  switch (status.toLowerCase()) {
    case 'delivered':
      return Color(0xFF176448);
    case 'in delivery':
      return Color(0xFF1565C0);
    case 'pending':
      return Color(0xFF693D11);
    case 'processing':
      return Color(0xFF795548);
    case 'cancelled':
      return Color(0xFFD32F2F);
    default:
      return Color(0xFF424242);
  }
}
