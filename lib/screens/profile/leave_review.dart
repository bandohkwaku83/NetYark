import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:dotted_border/dotted_border.dart';

class LeaveReviewScreen extends StatefulWidget {
  const LeaveReviewScreen({super.key});

  @override
  LeaveReviewScreenState createState() => LeaveReviewScreenState();
}

class LeaveReviewScreenState extends State<LeaveReviewScreen> {
  double _rating = 0;
  final TextEditingController _reviewController = TextEditingController();
  final int _maxChars = 200;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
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
          title: Text('Leave a review'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: kPaddingAll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Summary
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: kBorderRadius,
                      child: const Icon(
                        Iconsax.gallery,
                        size: 100,
                      ),
                    ),
                    kHorizontalMedSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Long Adjustable Clothing Rack',
                            style: theme.textTheme.titleMedium,
                          ),
                          Row(
                            children: [
                              Text(
                                'Ghc1,250.00',
                                style: theme.textTheme.bodyLarge!
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 8),
                              Text('Ghc1,555.85',
                                  style: theme.textTheme.bodyLarge!.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: Colors.grey,
                                  )),
                            ],
                          ),
                          kVerticalSpace,
                          Text('Color: black',
                              style: theme.textTheme.bodyLarge),
                          Text('Quantity: 1', style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
                kVerticalSpace,
                kDivider,
                kVerticalDoubleSpace,

                Column(children: [
                  Text(
                    'How is your order ?',
                    style: theme.textTheme.headlineLarge,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please give your rating & also your review',
                    style:
                        theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: RatingBar.builder(
                      initialRating: _rating,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemCount: 5,
                      itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                      itemBuilder: (context, index) {
                        return Icon(
                          Icons.star,
                          color:
                              index < _rating ? Color(0xFFFFBE4C) : Colors.grey,
                        );
                      },
                      onRatingUpdate: (rating) {
                        setState(() {
                          _rating = rating;
                        });
                      },
                    ),
                  ),
                  SizedBox(height: 16),
                  DottedBorder(
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(12),
                    dashPattern: [6, 4],
                    color: Colors.grey,
                    strokeWidth: 1.5,
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFF8FAFB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(Iconsax.cloud),
                            label: const Text("Browse File"),
                            style: OutlinedButton.styleFrom(
                              shape: StadiumBorder(),
                              foregroundColor: Colors.black,
                              side: BorderSide(color: Colors.grey.shade300),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "PNG, JPG (max 5MB)",
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  kVerticalMedSpace,
                  TextField(
                    controller: _reviewController,
                    maxLines: 5,
                    maxLength: _maxChars,
                    decoration: InputDecoration(
                        hintText: 'Enter your honest review...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        fillColor: Color(0xFFF8FAFB),
                        filled: true),
                  ),
                ])

              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.all(defaultPadding(context)),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 4,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(child: CancelButton(text: 'Cancel', onPressed: () {})),
              kHorizontalSpace,
              Expanded(child: AppButton(text: 'Submit', onPressed: () {})),
            ],
          ),
        ),
      );
  }
}
