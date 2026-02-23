import 'package:aquatrack/dashboard/listview.dart';
import 'package:aquatrack/models/item.dart';
import 'package:flutter/material.dart';
import 'dart:developer';

import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:wave/wave.dart';
import 'package:wave/config.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    // Start from top-left
    path.lineTo(0, size.height * 0.1);

    // Create the wave
    path.quadraticBezierTo(
      size.width * 0.25, size.height * -0.1, // First control point
      size.width * 0.5, size.height * 0.1, // End of first wave
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.3, // Second control point
      size.width, size.height * 0.1, // End of second wave
    );

    // Draw down the right side
    path.lineTo(size.width, size.height);

    // Draw bottom edge
    path.lineTo(0, size.height);

    // Close the path
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _HomePageState extends State<HomePage> {
  double recommendedIntake = UserProfile.defaultTargetMl;
  List<Item> waterRecords = []; // Today's drinks, newest first
  bool _loading = true;

  double get currentIntake => DailyProgress.total(waterRecords);
  int get currentIntakePercentage =>
      DailyProgress.percent(currentIntake, recommendedIntake);

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Loads the goal and today's drinks. Today's total is worked out from the
  /// drinks logged since midnight, so a new day always starts at zero, even
  /// if the app was left open overnight.
  Future<void> _load() async {
    final repo = context.read<HydrationRepository>();
    try {
      final profile = await repo.loadProfile();
      final records = await repo.loadToday();
      if (!mounted) return;
      setState(() {
        recommendedIntake = profile.targetIntake;
        waterRecords = records;
        _loading = false;
      });
    } catch (e) {
      log("Error loading today's water intake: $e");
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage("Couldn't load today's drinks. Pull down to try again.");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addDrink(String iconPath, int ml) async {
    final repo = context.read<HydrationRepository>();
    final now = DateTime.now();
    final pending = Item(
      time: DateFormat('h:mm a').format(now),
      image: iconPath,
      ml: ml.toDouble(),
      loggedAt: now,
    );
    // Show it straight away, newest at the top, then save it.
    setState(() => waterRecords = [pending, ...waterRecords]);
    try {
      final saved = await repo.addDrink(pending,
          newTotal: currentIntake, target: recommendedIntake);
      if (!mounted) return;
      setState(() {
        waterRecords = [
          for (final r in waterRecords) identical(r, pending) ? saved : r
        ];
      });
    } catch (e) {
      log("Error saving drink: $e");
      if (!mounted) return;
      setState(() => waterRecords =
          waterRecords.where((r) => !identical(r, pending)).toList());
      _showMessage("Couldn't save that drink. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingIntake =
        DailyProgress.remaining(currentIntake, recommendedIntake);
    final theme = Theme.of(context).brightness;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 100),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Circular Progress Bar with Flowing Water Animation
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white
                                      .withOpacity(0.3), // Shadow color
                                  spreadRadius:
                                      5, // How much the shadow spreads
                                  blurRadius: 15, // How blurred the shadow is
                                  offset: const Offset(
                                      0, 4), // Position of the shadow
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: WaveWidget(
                                config: CustomConfig(
                                  gradients: [
                                    [
                                      Colors.blue.shade300,
                                      Colors.blue.shade500
                                    ],
                                    [
                                      Colors.blue.shade500,
                                      Colors.blue.shade700
                                    ],
                                  ],
                                  durations: [3000, 4000],
                                  heightPercentages: [
                                    0.9 - (currentIntakePercentage / 100),
                                    0.9 - (currentIntakePercentage / 100),
                                  ],
                                  blur: const MaskFilter.blur(
                                      BlurStyle.solid, 10),
                                ),
                                waveAmplitude: 20,
                                size: const Size(
                                    double.infinity, double.infinity),
                              ),
                            ),
                          ),
                          // Circular Progress Border with Text in the Center
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${currentIntakePercentage.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(
                                  height:
                                      10), // Space between percentage and remaining target
                              Text(
                                'Remaining Target: ${remainingIntake.toStringAsFixed(0)} ml',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        children: [
                          Text(
                            "Today\'s Records",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: theme == Brightness.dark
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ),
                          SizedBox(width: 5),
                          InkWell(
                            onTap: () {
                              // Open the modal with the water intake buttons
                              _openWaterIntakeModal(context);
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: Image.asset(
                                  "assets/images/plus.png",
                                  height: 50,
                                  width: 50,
                                )),
                          ),
                        ],
                      ),
                    ),
// Display water records
                    SingleChildScrollView(
                      child: Container(
                        height: 300, // Constrained height for the ListView
                        child: ItemListView(
                            items:
                                waterRecords), // Ensure this is the correct data
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }

  void _openWaterIntakeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent, // Ensures no unwanted background color
      builder: (context) {
        return Container(
          child: ClipPath(
            clipper: WaveClipper(),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.grey[800], // Modal background color
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10.0, vertical: 12.0), // Padding inside modal
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 40),
                    // Row 1: Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildWaterButton(
                            iconPath: 'assets/images/water-drop.png',
                            ml: 100,
                            context: context),
                        _buildWaterButton(
                            iconPath: 'assets/images/glass1.png',
                            ml: 250,
                            context: context),
                        _buildWaterButton(
                            iconPath: 'assets/images/bottle.png',
                            ml: 500,
                            context: context),
                      ],
                    ),
                    const SizedBox(height: 20), // Spacing between rows

                    // Row 2: Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildWaterButton(
                            iconPath: 'assets/images/jar.png',
                            ml: 750,
                            context: context),
                        _buildWaterButton(
                            iconPath: 'assets/images/water-bottle.png',
                            ml: 1000,
                            context: context),
                        _buildWaterButton(
                            iconPath: 'assets/images/large.png',
                            ml: 2000,
                            context: context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaterButton({
    required String iconPath,
    required int ml,
    required BuildContext context,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _addDrink(iconPath, ml);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            width: 40,
            height: 40,
          ),
          const SizedBox(height: 5),
          Text(
            '$ml ml',
            style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black
                    : Colors.white,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
