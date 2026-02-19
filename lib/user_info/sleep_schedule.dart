import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SleepSchedulePage extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ProfileDraft draft;

  const SleepSchedulePage(
      {super.key, required this.formKey, required this.draft});

  @override
  State<SleepSchedulePage> createState() => _SleepSchedulePageState();
}

class _SleepSchedulePageState extends State<SleepSchedulePage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
        child: Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wake-Up Time Section
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 28,
                    color: Colors.yellow[700],
                  ),
                  SizedBox(width: 20),
                  Text(
                    "Wake-up Time",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hour Picker for Wake-up Time
                  Expanded(
                    child: SizedBox(
                      height: 150,
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: widget.draft.wakeUpHour,
                        ),
                        itemExtent: 50,
                        onSelectedItemChanged: (int value) {
                          setState(() {
                            widget.draft.wakeUpHour = value;
                          });
                        },
                        children: List<Widget>.generate(24, (int index) {
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(fontSize: 22),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  // Minute Picker for Wake-up Time
                  Expanded(
                    child: SizedBox(
                      height: 150,
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: widget.draft.wakeUpMinute,
                        ),
                        itemExtent: 50,
                        onSelectedItemChanged: (int value) {
                          setState(() {
                            widget.draft.wakeUpMinute = value;
                          });
                        },
                        children: List<Widget>.generate(60, (int index) {
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(fontSize: 22),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 70),

              // Bedtime Section
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.moon_stars,
                    size: 28,
                    color: Colors.white,
                  ),
                  SizedBox(width: 20),
                  Text(
                    "Bedtime",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hour Picker for Bedtime
                  Expanded(
                    child: SizedBox(
                      height: 150,
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: widget.draft.bedtimeHour,
                        ),
                        itemExtent: 50,
                        onSelectedItemChanged: (int value) {
                          setState(() {
                            widget.draft.bedtimeHour = value;
                          });
                        },
                        children: List<Widget>.generate(24, (int index) {
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(fontSize: 22),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  // Minute Picker for Bedtime
                  Expanded(
                    child: SizedBox(
                      height: 150,
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: widget.draft.bedtimeMinute,
                        ),
                        itemExtent: 50,
                        onSelectedItemChanged: (int value) {
                          setState(() {
                            widget.draft.bedtimeMinute = value;
                          });
                        },
                        children: List<Widget>.generate(60, (int index) {
                          return Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: TextStyle(fontSize: 22),
                            ),
                          );
                        }),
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
