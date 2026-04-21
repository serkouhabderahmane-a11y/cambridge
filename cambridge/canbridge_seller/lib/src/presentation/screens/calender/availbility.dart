import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  late Map<String, bool> available;
  late Map<String, List<TimeOfDay>> times;

  @override
  void initState() {
    super.initState();
    available = {for (var d in days) d: true};
    times = {
      for (var d in days)
        d: [
          const TimeOfDay(hour: 10, minute: 0),
          const TimeOfDay(hour: 22, minute: 0)
        ]
    };
  }

  Future<void> showTimeBottomSheet(
      BuildContext context, String day, int index) async {
    int selectedHour = times[day]![index].hour;
    int selectedMinute = times[day]![index].minute;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text("Select Time",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(
                            initialItem: selectedHour),
                        onSelectedItemChanged: (val) {
                          selectedHour = val;
                        },
                        children: List.generate(
                            24,
                            (index) => Center(
                                child: Text(index.toString().padLeft(2, '0')))),
                      ),
                    ),
                    const Text(":", style: TextStyle(fontSize: 20)),
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(
                            initialItem: selectedMinute),
                        onSelectedItemChanged: (val) {
                          selectedMinute = val;
                        },
                        children: List.generate(
                            60,
                            (index) => Center(
                                child: Text(index.toString().padLeft(2, '0')))),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    times[day]![index] =
                        TimeOfDay(hour: selectedHour, minute: selectedMinute);
                  });
                  Navigator.pop(context);
                },
                child: const Text("Done"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  String formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ));
    return Scaffold(
        appBar: AppBar(
          title:
              const Text('Availability', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          centerTitle: true,
          elevation: 1,
          leading: const BackButton(color: Colors.black),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        backgroundColor: Colors.white,
        body: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: days.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final isAvailable = available[day]!;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => available[day] = !isAvailable),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isAvailable
                                    ? ColorConstants()
                                        .primaryColor
                                        .withOpacity(0.2)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isAvailable
                                      ? ColorConstants().primaryColor
                                      : Colors.grey.shade400,
                                ),
                              ),
                              width: 24,
                              height: 24,
                              child: isAvailable
                                  ? Icon(Icons.check,
                                      size: 16,
                                      color: ColorConstants().primaryColor)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(day,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w500)),
                          const Spacer(),
                          if (isAvailable)
                            Row(
                              children: List.generate(2, (i) {
                                return GestureDetector(
                                  onTap: () =>
                                      showTimeBottomSheet(context, day, i),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: ColorConstants()
                                          .primaryColor
                                          .withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(formatTime(times[day]![i])),
                                  ),
                                );
                              }),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text("Unavailable",
                                  style: TextStyle(fontSize: 14)),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () {
                    // Save logic here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}
