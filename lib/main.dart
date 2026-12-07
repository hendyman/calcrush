import 'package:flutter/material.dart';
import 'screens/setup_screen.dart';
void main() {
  runApp(const CalCrushApp());
}

// ------------------------------------------------------------
// CalCrush MVP
// ------------------------------------------------------------

class CalCrushApp extends StatelessWidget {
  const CalCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalCrush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const SetupScreen(),
      //home: const CalCrushHomePage(), (*removed on 06.11.2026)
    );
  }
}

// ------------------------------------------------------------
// Data model for daily entries
// ------------------------------------------------------------

class DayEntry {
  final DateTime dateTime;
  final double burnedCalories;
  final double intakeCalories;

  DayEntry({
    required this.dateTime,
    required this.burnedCalories,
    required this.intakeCalories,
  });
}

// ------------------------------------------------------------
// Main screen
// ------------------------------------------------------------

class CalCrushHomePage extends StatefulWidget {
  const CalCrushHomePage({super.key});

  @override
  State<CalCrushHomePage> createState() => _CalCrushHomePageState();
}

class _CalCrushHomePageState extends State<CalCrushHomePage> {
  // ------------------------------------------------------------
  // Controllers
  // ------------------------------------------------------------

  final TextEditingController targetWeightController =
  TextEditingController(text: '10');

  final TextEditingController ageController =
  TextEditingController(text: '40');

  final TextEditingController weightController =
  TextEditingController(text: '110');

  final TextEditingController heightController =
  TextEditingController(text: '180');

  final TextEditingController burnedController = TextEditingController();

  final TextEditingController intakeController = TextEditingController();

  // ------------------------------------------------------------
  // User setup values
  // ------------------------------------------------------------

  String selectedUnit = 'Kg - Kilograms';
  String selectedGender = 'M - Male';

  DateTime? targetDate;


  double selectedActivityFactor = 1.2;

  final Map<String, double> activityFactors = {
    'Sedentary - little/no exercise': 1.2,
    'Lightly Active - 1-3 days/week': 1.375,
    'Moderately Active - 3-5 days/week': 1.55,
    'Very Active - 6-7 days/week': 1.725,
    'Super Active - hard training': 1.9,
  };

  // ------------------------------------------------------------
  // Logs
  // ------------------------------------------------------------

  final List<DayEntry> entries = [];

  // ------------------------------------------------------------
  // Calculation helpers
  // ------------------------------------------------------------

  double parseNumber(TextEditingController controller) {
    return double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;
  }

  double get targetWeightLoss {
    return parseNumber(targetWeightController);
  }

  double get age {
    return parseNumber(ageController);
  }

  double get weight {
    return parseNumber(weightController);
  }

  double get height {
    return parseNumber(heightController);
  }

  double get targetWeightLossInKg {
    if (selectedUnit == 'Lbs - Pounds') {
      return targetWeightLoss * 0.45359237;
    }
    return targetWeightLoss;
  }

  double get calorieGoal {
    return targetWeightLossInKg * 7700;
  }

  double get totalBurnedCalories {
    return entries.fold(0, (sum, entry) => sum + entry.burnedCalories);
  }

  double get totalIntakeCalories {
    return entries.fold(0, (sum, entry) => sum + entry.intakeCalories);
  }

  double get netCalories {
    return totalBurnedCalories - totalIntakeCalories;
  }

  double get progress {
    if (calorieGoal <= 0) return 0;
    return (netCalories / calorieGoal).clamp(0.0, 1.0);
  }

  double get remainingCalories {
    return (calorieGoal - netCalories).clamp(0.0, calorieGoal);
  }

  String get weightUnitLabel {
    if (selectedUnit == 'Lbs - Pounds') {
      return 'lbs';
    }
    return 'kg';
  }

  double get burnedWeight {
    final burnedInKg = netCalories / 7700;

    if (selectedUnit == 'Lbs - Pounds') {
      return burnedInKg * 2.20462;
    }

    return burnedInKg;
  }

  double get bmr {
    if (selectedGender == 'M - Male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  double get dailyMaintenanceCalories {
    return bmr * selectedActivityFactor;
  }

  // ------------------------------------------------------------
  // Actions
  // ------------------------------------------------------------

  void saveEntry() {
    final burned = double.tryParse(burnedController.text.replaceAll(',', '.'));
    final intake = double.tryParse(intakeController.text.replaceAll(',', '.'));

    final burnedValue = burned ?? 0;
    final intakeValue = intake ?? 0;

    if (burnedValue <= 0 && intakeValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter burned calories or intake calories.'),
        ),
      );
      return;
    }

    setState(() {
      entries.insert(
        0,
        DayEntry(
          dateTime: DateTime.now(),
          burnedCalories: burnedValue,
          intakeCalories: intakeValue,
        ),
      );

      burnedController.clear();
      intakeController.clear();
    });
  }

  void resetLog() {
    setState(() {
      entries.clear();
    });
  }

  // ------------------------------------------------------------
  // UI helpers
  // ------------------------------------------------------------

  Widget buildNumberField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget buildInfoCard({
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // Build
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CalCrush MVP'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: resetLog,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Reset log',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Setup',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedUnit,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Kg - Kilograms',
                  child: Text('Kg - Kilograms'),
                ),
                DropdownMenuItem(
                  value: 'Lbs - Pounds',
                  child: Text('Lbs - Pounds'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedUnit = value!;
                });
              },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedGender,
              decoration: const InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'M - Male',
                  child: Text('M - Male'),
                ),
                DropdownMenuItem(
                  value: 'F - Female',
                  child: Text('F - Female'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGender = value!;
                });
              },
            ),

            const SizedBox(height: 12),

            buildNumberField(
              label: 'Target weight loss (KG)',
              controller: targetWeightController,
            ),

            const SizedBox(height: 12),

            buildNumberField(
              label: 'Age',
              controller: ageController,
            ),

            const SizedBox(height: 12),

            buildNumberField(
              label: 'Weight',
              controller: weightController,
            ),

            const SizedBox(height: 12),

            buildNumberField(
              label: 'Height in cm',
              controller: heightController,
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<double>(
              value: selectedActivityFactor,
              decoration: const InputDecoration(
                labelText: 'Activity factor',
                border: OutlineInputBorder(),
              ),
              items: activityFactors.entries.map((entry) {
                return DropdownMenuItem<double>(
                  value: entry.value,
                  child: Text('${entry.key} (${entry.value})'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedActivityFactor = value!;
                });
              },
            ),

            const SizedBox(height: 28),

            const Text(
              'Daily Input',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: burnedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories burned',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: intakeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories intake',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: saveEntry,
              icon: const Icon(Icons.save),
              label: const Text('Save Entry'),
            ),

            const SizedBox(height: 28),

            const Text(
              'Progress',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: progress,
              minHeight: 18,
            ),

            const SizedBox(height: 10),

            Text(
              '${(progress * 100).toStringAsFixed(1)} % completed',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 18),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.55,
              children: [
                buildInfoCard(
                  title: 'Calorie goal',
                  value: '${calorieGoal.toStringAsFixed(0)} kcal',
                ),
                buildInfoCard(
                  title: 'Net calories',
                  value: '${netCalories.toStringAsFixed(0)} kcal',
                ),
                buildInfoCard(
                  title: 'Remaining',
                  value: '${remainingCalories.toStringAsFixed(0)} kcal',
                ),
                buildInfoCard(
                  title: 'Burned $weightUnitLabel',
                  value: '${burnedWeight.toStringAsFixed(2)} $weightUnitLabel',
                ),
                buildInfoCard(
                  title: 'BMR',
                  value: '${bmr.toStringAsFixed(0)} kcal',
                ),
                buildInfoCard(
                  title: 'Daily maintenance',
                  value: '${dailyMaintenanceCalories.toStringAsFixed(0)} kcal',
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Log',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (entries.isEmpty)
              const Text(
                'No entries yet.',
                textAlign: TextAlign.center,
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.local_fire_department),
                      title: Text(
                        '${entry.dateTime.day}.${entry.dateTime.month}.${entry.dateTime.year} '
                            '${entry.dateTime.hour.toString().padLeft(2, '0')}:'
                            '${entry.dateTime.minute.toString().padLeft(2, '0')}',
                      ),
                      subtitle: Text(
                        'Burned: ${entry.burnedCalories.toStringAsFixed(0)} kcal | '
                            'Intake: ${entry.intakeCalories.toStringAsFixed(0)} kcal',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}