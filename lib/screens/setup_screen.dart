
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// ------------------------------------------------------------
// CalCrush - Initial Setup Screen
// ------------------------------------------------------------

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  // ------------------------------------------------------------
  // User profile variables
  // ------------------------------------------------------------

  String selectedUnit = 'kg';
  String? selectedSex;
  DateTime? targetDate;
  double selectedActivityFactor = 1.20;
  // ------------------------------------------------------------
  // User profile input controllers
  // ------------------------------------------------------------

  final TextEditingController ageController =
  TextEditingController();

  final TextEditingController heightController =
  TextEditingController();

  final TextEditingController weightController =
  TextEditingController();

  final TextEditingController targetWeightController =
  TextEditingController();

  // ------------------------------------------------------------
  // Release controller resources
  // ------------------------------------------------------------

  @override
  void dispose() {
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    targetWeightController.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // Target date selection
  // ------------------------------------------------------------

  Future<void> selectTargetDate() async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    final DateTime tomorrow = today.add(
      const Duration(days: 1),
    );

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: targetDate ?? tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(today.year + 5, 12, 31),
    );

    if (!mounted) return;

    if (pickedDate != null) {
      setState(() {
        targetDate = pickedDate;
      });
    }
  }

  // ------------------------------------------------------------
  // Calculate remaining days until target date
  // ------------------------------------------------------------

  int get daysRemaining {
    if (targetDate == null) {
      return 0;
    }

    final DateTime now = DateTime.now();

    final DateTime today = DateTime.utc(
      now.year,
      now.month,
      now.day,
    );

    final DateTime goalDate = DateTime.utc(
      targetDate!.year,
      targetDate!.month,
      targetDate!.day,
    );

    final int days = goalDate.difference(today).inDays;

    return days > 0 ? days : 0;
  }

  // ------------------------------------------------------------
  // Retrieve numerical weight values
  // ------------------------------------------------------------

  double get startingWeight {
    return double.tryParse(
      weightController.text.replaceAll(',', '.'),
    ) ?? 0.0;
  }

  double get weightToLose {
    return double.tryParse(
      targetWeightController.text.replaceAll(',', '.'),
    ) ?? 0.0;
  }

  // ------------------------------------------------------------
  // Calculate target body weight
  // ------------------------------------------------------------

  double get targetBodyWeight {
    return startingWeight - weightToLose;
  }

  // ------------------------------------------------------------
  // Convert weight-loss goal to kilograms
  // ------------------------------------------------------------

  double get weightToLoseInKg {
    if (selectedUnit == 'lbs') {
      return weightToLose * 0.45359237;
    }

    return weightToLose;
  }

  // ------------------------------------------------------------
  // Calculate estimated total calorie deficit
  // ------------------------------------------------------------

  double get totalCalorieDeficit {
    return weightToLoseInKg * 7700;
  }

  // ------------------------------------------------------------
  // Calculate required average daily calorie deficit
  // ------------------------------------------------------------

  double get requiredDailyDeficit {
    if (daysRemaining <= 0 ||
        !totalCalorieDeficit.isFinite ||
        totalCalorieDeficit <= 0) {
      return 0.0;
    }

    return totalCalorieDeficit / daysRemaining;
  }

  // ------------------------------------------------------------
  // Retrieve numerical age and height
  // ------------------------------------------------------------

  int get userAge {
    return int.tryParse(ageController.text) ?? 0;
  }

  double get userHeight {
    return double.tryParse(
      heightController.text.replaceAll(',', '.'),
    ) ?? 0.0;
  }

  // ------------------------------------------------------------
  // Convert starting body weight to kilograms
  // ------------------------------------------------------------

  double get startingWeightInKg {
    if (selectedUnit == 'lbs') {
      return startingWeight * 0.45359237;
    }

    return startingWeight;
  }


  // ------------------------------------------------------------
  // Calculate Basal Metabolic Rate (Mifflin-St Jeor)
  // ------------------------------------------------------------


  double get basalMetabolicRate {

    // Validate required profile parameters
    if (userAge < 18 ||
        userAge > 100 ||
        !userHeight.isFinite ||
        userHeight <= 0 ||
        !startingWeightInKg.isFinite ||
        startingWeightInKg <= 0 ||
        selectedSex == null) {
      return 0.0;
    }

    // Calculate common metabolic components
    final double base =
        (10 * startingWeightInKg) +
            (6.25 * userHeight) -
            (5 * userAge);

    // Apply sex-specific metabolic constant
    final String sex = selectedSex!.toLowerCase();

    if (sex == 'male' || sex == 'm') {
      return base + 5;
    }

    if (sex == 'female' || sex == 'f') {
      return base - 161;
    }

    return 0.0;
  }

  // ------------------------------------------------------------
  // Calculate baseline daily energy expenditure
  // ------------------------------------------------------------

  double get baselineDailyExpenditure {
    if (basalMetabolicRate <= 0) {
      return 0.0;
    }

    return basalMetabolicRate * selectedActivityFactor;
  }

  // ------------------------------------------------------------
  // Calculate estimated daily calorie budget
  // ------------------------------------------------------------

  double get dailyCalorieBudget {
    if (baselineDailyExpenditure <= 0 ||
        requiredDailyDeficit <= 0 ||
        !requiredDailyDeficit.isFinite) {
      return 0.0;
    }

    return baselineDailyExpenditure - requiredDailyDeficit;
  }

  // ------------------------------------------------------------
  // Evaluate weight-loss goal feasibility
  // ------------------------------------------------------------

  String get goalFeasibilityMessage {

    if (baselineDailyExpenditure <= 0 ||
        requiredDailyDeficit <= 0) {
      return '';
    }

    if (dailyCalorieBudget <= 0) {
      return 'Invalid calorie budget. Extend your target date.';
    }

    if (requiredDailyDeficit > 1000) {
      return 'Very aggressive goal. Consider extending your target date.';
    }

    if (requiredDailyDeficit > 750) {
      return 'Aggressive calorie deficit. Review your goal.';
    }

    if (requiredDailyDeficit > 500) {
      return 'Increased calorie deficit. Review your energy needs.';
    }

    return 'No excessive deficit detected by the preliminary check.';
  }


  // ------------------------------------------------------------
  // Determine goal feasibility status colour
  // ------------------------------------------------------------

  Color get goalFeasibilityColor {

    if (dailyCalorieBudget <= 0 ||
        requiredDailyDeficit > 1000) {
      return Colors.red;
    }

    if (requiredDailyDeficit > 750) {
      return Colors.deepOrange;
    }

    if (requiredDailyDeficit > 500) {
      return Colors.orange;
    }

    return Colors.blueGrey;
  }

  // ------------------------------------------------------------
  // Validate mandatory user profile parameters
  // ------------------------------------------------------------


  bool get isProfileValid {

    // Read and normalize weight-loss input
    final double? weightToLose = double.tryParse(
      targetWeightController.text.replaceAll(',', '.'),
    );

    // Validate mandatory profile parameters
    return
      (selectedUnit == 'kg' || selectedUnit == 'lbs') &&
          selectedSex != null &&
          userAge >= 18 &&
          userAge <= 100 &&
          userHeight.isFinite &&
          userHeight >= 140 &&
          userHeight <= 250 &&
          startingWeightInKg.isFinite &&
          startingWeightInKg > 0 &&

          // Validate weight-loss objective
          weightToLose != null &&
          weightToLose.isFinite &&
          weightToLose > 0 &&
          weightToLose < startingWeight &&

          // Validate target date
          targetDate != null &&
          targetDate!.isAfter(DateTime.now()) &&

          // Validate calorie calculations
          requiredDailyDeficit.isFinite &&
          requiredDailyDeficit > 0 &&
          dailyCalorieBudget.isFinite &&
          dailyCalorieBudget > 0;
  }











  // ------------------------------------------------------------
  // Build the initial setup interface
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CalCrush - Initial Setup'),
        centerTitle: true,
      ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to CalCrush!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Let us configure your profile and weight-loss goal.',
                style: TextStyle(fontSize: 16),
              ),

              // ------------------------------------------------
              // Unit selection
              // ------------------------------------------------

              const SizedBox(height: 24),

              const Text(
                'Preferred units',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'kg',
                    label: Text('Kilograms'),
                  ),
                  ButtonSegment<String>(
                    value: 'lbs',
                    label: Text('Pounds'),
                  ),
                ],
                selected: {selectedUnit},

                onSelectionChanged: (selection) {
                  final String newUnit = selection.first;

                  // Ignore unchanged unit selection
                  if (newUnit == selectedUnit) {
                    return;
                  }

                  setState(() {

                    // Determine conversion factor
                    final double conversionFactor =
                    newUnit == 'lbs' ? 1 / 0.45359237 : 0.45359237;

                    // Convert starting weight
                    final double? currentWeight =
                    double.tryParse(weightController.text);

                    if (currentWeight != null && currentWeight.isFinite) {
                      weightController.text =
                          (currentWeight * conversionFactor).toStringAsFixed(4);
                    }

                    // Convert weight-loss goal
                    final double? targetWeight =
                    double.tryParse(targetWeightController.text);

                    if (targetWeight != null && targetWeight.isFinite) {
                      targetWeightController.text =
                          (targetWeight * conversionFactor).toStringAsFixed(4);
                    }

                    // Update selected measurement unit
                    selectedUnit = newUnit;
                  });
                },

              ),

              // ------------------------------------------------
              // Sex selection for metabolic calculation
              // ------------------------------------------------

              const SizedBox(height: 24),

              const Text(
                'Sex',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Required for metabolic calculations.',
                style: TextStyle(fontSize: 13),
              ),

              const SizedBox(height: 12),

              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'M',
                    label: Text('Male'),
                    icon: Icon(Icons.male),
                  ),
                  ButtonSegment<String>(
                    value: 'F',
                    label: Text('Female'),
                    icon: Icon(Icons.female),
                  ),
                ],
                emptySelectionAllowed: true,
                selected: {
                  if (selectedSex != null) selectedSex!,
                },
                onSelectionChanged: (selection) {
                  setState(() {
                    selectedSex = selection.isEmpty
                        ? null
                        : selection.first;
                  });
                },
              ),

              // ------------------------------------------------
              // Age input
              // ------------------------------------------------

              const SizedBox(height: 24),

              TextFormField(
                controller: ageController,
                onChanged: (value) {
                  setState(() {});
                },
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: const InputDecoration(
                  labelText: 'Age',
                  hintText: 'Enter your age',
                  suffixText: 'years',
                  prefixIcon: Icon(Icons.cake_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              // ------------------------------------------------
              // Height input
              // ------------------------------------------------

              const SizedBox(height: 16),

              TextFormField(
                controller: heightController,
                onChanged: (value) {
                  setState(() {});
                },
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: const InputDecoration(
                  labelText: 'Height',
                  hintText: 'Enter your height',
                  suffixText: 'cm',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
              ),

              // ------------------------------------------------
              // Starting body weight
              // ------------------------------------------------

              const SizedBox(height: 16),

              TextFormField(
                controller: weightController,
                onChanged: (value) {
                  setState(() {});
                },
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Starting weight',
                  hintText: 'Enter your current weight',
                  suffixText: selectedUnit,
                  prefixIcon: const Icon(Icons.monitor_weight_outlined),
                  border: const OutlineInputBorder(),
                ),
              ),

              // ------------------------------------------------
              // Everyday activity level
              // ------------------------------------------------

              const SizedBox(height: 24),

              const Text(
                'Everyday activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Your normal daily activity, excluding workouts.',
                style: TextStyle(fontSize: 13),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<double>(
                initialValue: selectedActivityFactor,
                isExpanded: true,

                decoration: const InputDecoration(
                  labelText: 'Activity level',
                  prefixIcon: Icon(Icons.directions_walk),
                  border: OutlineInputBorder(),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 1.20,
                    child: Text('Sedentary'),
                  ),
                  DropdownMenuItem(
                    value: 1.35,
                    child: Text('Light'),
                  ),
                  DropdownMenuItem(
                    value: 1.50,
                    child: Text('Moderate'),
                  ),
                  DropdownMenuItem(
                    value: 1.70,
                    child: Text('High'),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedActivityFactor = value;
                    });
                  }
                },
              ),


              // ------------------------------------------------
              // Weight-loss goal
              // ------------------------------------------------

              const SizedBox(height: 16),

              TextFormField(
                controller: targetWeightController,
                onChanged: (value) {
                  setState(() {});
                },
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Weight to lose',
                  hintText: 'Enter your weight-loss goal',
                  suffixText: selectedUnit,
                  prefixIcon: const Icon(Icons.flag_outlined),
                  border: const OutlineInputBorder(),
                ),
              ),


              // ------------------------------------------------
              // Target date input
              // ------------------------------------------------

              const SizedBox(height: 24),

              const Text(
                'Target date',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'When do you want to achieve your goal?',
                style: TextStyle(fontSize: 13),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: selectTargetDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  targetDate == null
                      ? 'Select target date'
                      : MaterialLocalizations.of(context)
                      .formatMediumDate(targetDate!),
                ),
              ),

              // ------------------------------------------------
              // Display remaining days
              // ------------------------------------------------

              if (targetDate != null) ...[
                const SizedBox(height: 16),

                Text(
                  'Days remaining: $daysRemaining',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],

              // ------------------------------------------------
              // Display calculated weight and calorie goal
              // ------------------------------------------------

              if (startingWeight.isFinite &&
                  weightToLose.isFinite &&
                  startingWeight > 0 &&
                  weightToLose > 0 &&
                  weightToLose < startingWeight) ...[

                const SizedBox(height: 16),

                Text(
                  'Target weight: '
                      '${targetBodyWeight.toStringAsFixed(1)} '
                      '$selectedUnit',
                  style: const TextStyle(fontSize: 18),
                ),

                const SizedBox(height: 8),

                Text(
                  'Estimated total deficit: '
                      '${totalCalorieDeficit.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],

              // ------------------------------------------------
              // Display required daily calorie deficit
              // ------------------------------------------------

              if (daysRemaining > 0 &&
                  startingWeight.isFinite &&
                  weightToLose.isFinite &&
                  startingWeight > 0 &&
                  weightToLose > 0 &&
                  weightToLose < startingWeight &&
                  requiredDailyDeficit > 0) ...[

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 12),

                const Text(
                  'Required average daily deficit',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  '${requiredDailyDeficit.toStringAsFixed(0)} kcal/day',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],

              // ------------------------------------------------
              // Display Basal Metabolic Rate
              // ------------------------------------------------

              if (basalMetabolicRate > 0) ...[

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 12),

                const Text(
                  'Estimated basal metabolic rate (BMR)',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  '${basalMetabolicRate.toStringAsFixed(0)} kcal/day',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Estimated energy expenditure at rest.',
                  style: TextStyle(fontSize: 13),
                ),
              ],


              // ------------------------------------------------
              // Display baseline daily energy expenditure
              // ------------------------------------------------

              if (baselineDailyExpenditure > 0) ...[

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 12),

                const Text(
                  'Estimated baseline daily expenditure',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  '${baselineDailyExpenditure.toStringAsFixed(0)} kcal/day',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Excludes separately logged workouts.',
                  style: TextStyle(fontSize: 13),
                ),
              ],

              // ------------------------------------------------
              // Display estimated daily calorie budget
              // ------------------------------------------------

              if (baselineDailyExpenditure > 0 &&
                  requiredDailyDeficit > 0) ...[

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 12),

                const Text(
                  'Estimated daily calorie budget',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 8),

                if (dailyCalorieBudget > 0)
                  Text(
                    '${dailyCalorieBudget.toStringAsFixed(0)} kcal/day',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  const Text(
                    'Target date requires adjustment.',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                const SizedBox(height: 8),

                const Text(
                  'Preliminary estimate. Goal safety validation pending.',
                  style: TextStyle(fontSize: 13),
                ),
              ],


              // ------------------------------------------------
              // Continue button and profile validation
              // ------------------------------------------------

              const SizedBox(height: 24),

              const Divider(),

              const SizedBox(height: 16),

              Text(
                isProfileValid
                    ? 'Profile complete'
                    : 'Please complete your profile.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isProfileValid
                      ? Colors.green
                      : Colors.red,
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isProfileValid
                      ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile validation passed!'),
                      ),
                    );
                  }
                      : null,
                  child: const Text('Continue to CalCrush'),
                ),
              ),

              const SizedBox(height: 24),








            ],
              ), // Column
            ),   // Padding
          ),     // SingleChildScrollView
        ),       // SafeArea
    );         // Scaffold
  }
}
