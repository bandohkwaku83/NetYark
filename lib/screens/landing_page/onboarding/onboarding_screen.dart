import 'package:flutter/material.dart';
import 'package:netyark/api_service/token.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/landing_page/create_account.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<String> imageList = [
    'images/onboarding1.png',
    'images/onboarding2.png',
  ];

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: horizontalPadding(context),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'images/yark_logo.png',
                          width: 80,
                        ),
                        kVerticalMedSpace,
                        SizedBox(
                          height: onboardingCarouselHeight(context),
                          child: CarouselSlider(
                            options: CarouselOptions(
                              height: onboardingCarouselHeight(context),
                              autoPlay: true,
                              enlargeCenterPage: true,
                              autoPlayInterval: const Duration(seconds: 3),
                              autoPlayAnimationDuration:
                                  const Duration(milliseconds: 800),
                              autoPlayCurve: Curves.fastOutSlowIn,
                              viewportFraction: 0.9,
                              onPageChanged: (index, reason) {
                                setState(() {
                                  _currentIndex = index;
                                });
                              },
                            ),
                            items: imageList.map((imagePath) {
                              return Builder(
                                builder: (BuildContext context) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: screenWidth(context),
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(imagePath),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        kVerticalMedSpace,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            imageList.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: _currentIndex == index ? 20.0 : 8.0,
                              height: 8.0,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4.0),
                                  color: _currentIndex == index
                                      ? Colors.green
                                      : Colors.grey.withAlpha(50)),
                            ),
                          ),
                        ),
                        kVerticalSpace,
                        kVerticalMedSpace,
                        Text(
                          'Welcome to Netyark: Shop at your own comfort',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineLarge!.copyWith(
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'The all-in-one shopping app designed to simplify your shopping life',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        kVerticalSpace,
                        //kVerticalMedSpace,
                        kVerticalLargeSpace,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AppButton(
                                  text: 'Login',
                                  type: ButtonType.secondary,
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                LoginScreen()));
                                  }),
                            ),
                            kHorizontalMedSpace,
                            Expanded(
                              child: AppButton(
                                  text: 'Sign Up',
                                  type: ButtonType.outlineSecondary,
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                RegisterAccount()));
                                  }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () {
                            AuthService.setGuestMode(true);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MainNavigationWrapper(
                                          startIndex: 0,
                                          isGuest: true,
                                        )));
                          },
                          child: const Text(
                            'Continue as Guest',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const PoweredByMicroma(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
