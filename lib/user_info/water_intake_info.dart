import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/utils/hydration_calculator.dart';
import 'package:flutter/material.dart';

class WaterIntakeInfoPage extends StatefulWidget {
  final ProfileDraft draft;

  const WaterIntakeInfoPage({super.key, required this.draft});

  @override
  State<WaterIntakeInfoPage> createState() => _WaterIntakeInfoPageState();
}

class _WaterIntakeInfoPageState extends State<WaterIntakeInfoPage> {
  late final double recommendedIntake;
  late double targetIntake;

  @override
  void initState() {
    super.initState();
    // Worked out from the answers in step one, so there is no need to wait
    // for (or race against) a Firestore write.
    recommendedIntake = widget.draft.recommendedIntake;
    targetIntake = widget.draft.targetIntake ?? recommendedIntake;
    widget.draft.targetIntake = targetIntake;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Recommended Intake
            Row(
              children: [
                SizedBox(width: 20),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Ideal Water Intake: ",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextSpan(
                        text: "${recommendedIntake.toStringAsFixed(0)} ml",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Glass Image and Vertical Slider
            SizedBox(height: 20),
            Row(
              children: [
                // Glass Image (Left)
                Flexible(
                  flex: 3,
                  child: Image.asset(
                    'assets/images/glass.png',
                    height: 450,
                  ),
                ),

                // Vertical Slider and Target Display
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Set Target Text
                      Text(
                        "Set Target",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 10),

                      // Fancy Vertical Slider
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Custom Background with Tick Marks
                          Container(
                            width: 20,
                            height: 400,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.lightBlue.shade100,
                                  Colors.blue.shade300,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: CustomPaint(
                              painter: TickMarkPainter(),
                            ),
                          ),

                          // Vertical Slider
                          Positioned(
                            top: 0,
                            bottom: 0,
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 0, // Hide default track
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 10,
                                    elevation: 3,
                                    pressedElevation: 6,
                                  ),
                                  thumbColor: Colors.white, // White dragger
                                  overlayShape: SliderComponentShape.noOverlay,
                                ),
                                child: Slider(
                                  value: targetIntake,
                                  min: HydrationCalculator.minGoalMl,
                                  max: HydrationCalculator.maxGoalMl,
                                  // 50 ml steps
                                  divisions: ((HydrationCalculator.maxGoalMl -
                                              HydrationCalculator.minGoalMl) /
                                          50)
                                      .round(),
                                  onChanged: (value) {
                                    // Saved once, when the user taps Finish.
                                    setState(() => targetIntake = value);
                                    widget.draft.targetIntake = value;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10),

                      // Target Display
                      Text(
                        '${targetIntake.toStringAsFixed(0)} ml',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TickMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.shade600
      ..strokeWidth = 2;

    const tickInterval = 40.0; // Adjusted for better alignment
    for (double y = 0; y < size.height; y += tickInterval) {
      canvas.drawLine(
        Offset(size.width * 0.7, y), // Start of tick
        Offset(size.width, y), // End of tick
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
