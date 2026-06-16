import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/utils/image_url.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/api_service/order_history_details.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';

class TrackOrderScreen extends StatefulWidget {
  final String orderNumber;

  const TrackOrderScreen({super.key, required this.orderNumber});

  @override
  TrackOrderScreenState createState() => TrackOrderScreenState();
}

class TrackOrderScreenState extends State<TrackOrderScreen> {
  int currentStep = 0;
  bool isLoading = true;
  Map<String, dynamic>? orderData;
  String? errorMessage;

  final List<String> statusMessages = [
    'Order has been received and its pending',
    'Preparing your order',
    'Your order is being delivered',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _fetchOrderData();
  }

  Future<void> _fetchOrderData() async {
    try {
      final response =
          await OrderApiService.getOrderDetails(widget.orderNumber);

      if (response.isSuccess) {
        setState(() {
          orderData = response.data;
          isLoading = false;

          _setCurrentStepFromStatus(orderData!['order_status']);
        });
      } else {
        setState(() {
          errorMessage = response.error ?? 'Failed to load order';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = ErrorMessages.toUserFriendly(e.toString());
        isLoading = false;
      });
    }
  }

  void _setCurrentStepFromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        currentStep = 0;
        break;
      case 'preparing':
        currentStep = 1;
        break;
      case 'shipped':
      case 'in_transit':
        currentStep = 2;
        break;
      case 'delivered':
        currentStep = 3;
        break;
      default:
        currentStep = 0;
    }
  }

  List<Map<String, dynamic>> _buildOrderStatusList() {
    if (orderData == null || orderData!['order_statuses'] == null) return [];

    List<dynamic> apiStatuses = orderData!['order_statuses'];
    List<Map<String, dynamic>> statusList = [];

    for (var status in apiStatuses) {
      statusList.add({
        'date': _formatDate(status['changed_at']),
        'notes': status['notes'] ?? '',
        'isCompleted': true,
      });
    }

    return statusList.reversed.toList();
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      List<String> months = [
        '',
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];

      String weekday = weekdays[date.weekday - 1];
      String day = date.day.toString().padLeft(2, '0');
      String month = months[date.month];
      String year = date.year.toString();

      return '$weekday, $day $month $year';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
        title: Text('Track Order'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator.adaptive())
          : errorMessage != null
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
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              errorMessage = null;
                            });
                            _fetchOrderData();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: kPaddingAll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                            'Order number', orderData!['order_number']),

                        kDivider,
                        kVerticalMedSpace,

                        // Custom Stepper
                        _buildStepper(),
                        kVerticalSmallSpace,
                        _buildCurrentStatus(),

                        kVerticalMedSpace,

                        // What's in your order
                        Text("What's in your order",
                            style: theme.textTheme.titleMedium),
                        kVerticalMedSpace,
                        _buildOrderItems(),

                        SizedBox(height: 16),

                        kDivider,
                        SizedBox(height: 16),

                        // Order Status
                        Text('Order Status',
                            style: theme.textTheme.titleMedium),
                        kVerticalMedSpace,
                        _buildStatusList(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge,
        ),
        Flexible(
          child: Text(
            value,
            style: theme.textTheme.bodyLarge!
                .copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildStepper() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStepIcon(0),
        Expanded(child: _buildDashedLine(0)),
        _buildStepIcon(1),
        Expanded(child: _buildDashedLine(1)),
        _buildStepIcon(2),
        Expanded(child: _buildDashedLine(2)),
        _buildStepIcon(3),
      ],
    );
  }

  Widget _buildCurrentStatus() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary,
          ),
        ),
        SizedBox(width: 8),
        Text(
          statusMessages[currentStep],
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildStepIcon(int index) {
    IconData icon = _getIconForStep(index);
    bool isCurrentStep = index == currentStep;
    bool isCompleted = index <= currentStep;
    bool isCheckCircle = icon == Icons.check;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isCurrentStep
              ? (isCompleted ? Color(0xFFFF9C44) : Colors.grey[300]!)
              : Colors.grey[300]!,
          width: 2,
        ),
      ),
      child: CircleAvatar(
        radius: 20,
        backgroundColor: isCheckCircle ? Color(0xFFFF9C44) : Colors.transparent,
        child: Icon(
          icon,
          color: isCheckCircle
              ? Colors.white
              : (isCompleted ? Color(0xFFFF9C44) : Colors.grey[300]),
          size: 24,
        ),
      ),
    );
  }

  IconData _getIconForStep(int index) {
    if (index < currentStep) {
      return Icons.check;
    }

    switch (index) {
      case 0:
        return Iconsax.receipt;
      case 1:
        return Iconsax.refresh;
      case 2:
        return Iconsax.truck_fast;
      case 3:
        return Iconsax.box_tick;
      default:
        return Icons.check;
    }
  }

  Widget _buildDashedLine(int index) {
    return CustomPaint(
      painter: DashedLinePainter(
        color: index < currentStep ? Color(0xFFFF9C44) : Colors.grey[300]!,
      ),
      child: Container(height: 2),
    );
  }

  Widget _buildOrderItems() {
    List<dynamic> orderItems = orderData!['order_items'];

    return Column(
      children: orderItems.map<Widget>((item) {
        return Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _buildOrderItem(item),
        );
      }).toList(),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> item) {
    final theme = Theme.of(context);
    final product = item['product'] ?? {};
    final variant = item['product_variant'] ?? {};
    final quantity = item['quantity'] ?? 1;
    final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;

    // Get attributes string
    String attributesString = '';
    if (variant['attributes'] != null && variant['attributes'].isNotEmpty) {
      List<String> attrs = [];
      for (var attr in variant['attributes']) {
        attrs.add('${attr['name'] ?? 'Unknown'}: ${attr['value'] ?? 'N/A'}');
      }
      attributesString = attrs.join(', ');
    }

    // Debug image URL
    final imageUrl = normalizeBackendImageUrl(product['image']);
    if (imageUrl.isEmpty) {
      debugPrint(
          'Image URL is empty for product: ${product['name'] ?? 'Unknown'}');
    } else {
      debugPrint('Loading image: $imageUrl');
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: kBorderRadius,
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  headers: apiAssetRequestHeaders(imageUrl),
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(
                        'Failed to load image: $imageUrl, Error: $error');
                    return Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 40,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[200],
                      child: Center(child: CircularProgressIndicator.adaptive()),
                    );
                  },
                )
              : Container(
                  width: 90,
                  height: 90,
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                    size: 40,
                  ),
                ),
        ),
        kHorizontalMedSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product['name']?.toString() ?? 'Unknown Product',
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4),
              Text(
                'Ghc${price.toStringAsFixed(2)}',
                style: theme.textTheme.bodyLarge!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              if (attributesString.isNotEmpty)
                Text(
                  attributesString,
                  style: theme.textTheme.bodyMedium!
                      .copyWith(color: Colors.grey[600]),
                ),
              SizedBox(height: 4),
              Text(
                'Quantity: $quantity',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusList() {
    final statusList = _buildOrderStatusList();

    if (statusList.isEmpty) {
      return Text('No status updates available');
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: statusList.length,
      itemBuilder: (context, index) {
        final status = statusList[index];
        return _buildStatusItem(
          status['date'],
          status['notes'],
          status['isCompleted'],
          index != statusList.length - 1,
        );
      },
    );
  }

  Widget _buildStatusItem(
      String date, String notes, bool isCompleted, bool showLine) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor:
                  isCompleted ? Color(0xFF1DC14B) : Colors.grey[300],
              child: Icon(Icons.check, color: Colors.white, size: 16),
            ),
            if (showLine)
              CustomPaint(
                painter: DashedLinePainter(
                  color: Colors.grey[300]!,
                  isVertical: true,
                ),
                child: SizedBox(width: 2, height: 40),
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date, style: theme.textTheme.bodyLarge),
              if (notes.isNotEmpty)
                Text(notes,
                    style: theme.textTheme.bodyMedium!
                        .copyWith(color: Colors.grey)),
              SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;
  final bool isVertical;

  DashedLinePainter({required this.color, this.isVertical = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 5;
    const dashSpace = 5;
    double start = 0;

    if (isVertical) {
      while (start < size.height) {
        canvas.drawLine(Offset(0, start), Offset(0, start + dashWidth), paint);
        start += dashWidth + dashSpace;
      }
    } else {
      while (start < size.width) {
        canvas.drawLine(Offset(start, 0), Offset(start + dashWidth, 0), paint);
        start += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
