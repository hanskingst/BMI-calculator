import 'package:flutter/material.dart';
import 'dart:math';

// ============================================================================
// BMI CALCULATOR MODEL & LOGIC
// ============================================================================

class BMIModel {
  final double height; // cm
  final int weight; // kg
  final int age;
  final String gender;
  late double bmi;
  late String category;
  late Color categoryColor;
  late String healthRecommendation;
  late double healthRiskScore;

  BMIModel({
    required this.height,
    required this.weight,
    required this.age,
    required this.gender,
  }) {
    _calculateBMI();
  }

  void _calculateBMI() {
    if (height > 0) {
      bmi = weight / pow(height / 100, 2);
      bmi = double.parse(bmi.toStringAsFixed(1));

      // Determine category and risk
      if (bmi < 18.5) {
        category = "Underweight";
        categoryColor = const Color(0xFF64B5F6); // Light Blue
        healthRiskScore = 0.4;
        healthRecommendation =
            "Increase calorie intake with balanced nutrition";
      } else if (bmi < 25) {
        category = "Healthy Weight";
        categoryColor = const Color(0xFF81C784); // Light Green
        healthRiskScore = 0.1;
        healthRecommendation = "Maintain current weight with regular exercise";
      } else if (bmi < 30) {
        category = "Overweight";
        categoryColor = const Color(0xFFFFB74D); // Light Orange
        healthRiskScore = 0.6;
        healthRecommendation =
            "Reduce calorie intake and increase physical activity";
      } else if (bmi < 35) {
        category = "Obese";
        categoryColor = const Color(0xFFEF5350); // Light Red
        healthRiskScore = 0.8;
        healthRecommendation =
            "Consult a healthcare provider for diet & exercise plan";
      } else {
        category = "Severely Obese";
        categoryColor = const Color(0xFFC62828); // Dark Red
        healthRiskScore = 1.0;
        healthRecommendation = "Medical intervention strongly recommended";
      }
    }
  }

  double getIdealWeightMin() {
    return double.parse((18.5 * pow(height / 100, 2)).toStringAsFixed(1));
  }

  double getIdealWeightMax() {
    return double.parse((24.9 * pow(height / 100, 2)).toStringAsFixed(1));
  }

  double getWeightToLose() {
    double ideal = getIdealWeightMax();
    if (weight > ideal) {
      return double.parse((weight - ideal).toStringAsFixed(1));
    }
    return 0;
  }
}

// ============================================================================
// CALCULATOR PAGE
// ============================================================================

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage>
    with SingleTickerProviderStateMixin {
  String gender = 'Male';
  double height = 170; // cm
  int weight = 70; // kg
  int age = 25;
  late AnimationController _animationController;
  late BMIModel _bmiModel;

  @override
  void initState() {
    super.initState();
    _bmiModel =
        BMIModel(height: height, weight: weight, age: age, gender: gender);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updateBMI() {
    setState(() {
      _bmiModel =
          BMIModel(height: height, weight: weight, age: age, gender: gender);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Health Calculator",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Column(
            children: [
              // Gender Selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: _buildGenderSelector(),
              ),
              const SizedBox(height: 24),

              // Main Input Cards (Height, Weight, Age)
              Row(
                children: [
                  Expanded(child: _buildHeightCard()),
                  const SizedBox(width: 8),
                  Expanded(child: _buildWeightCard()),
                  const SizedBox(width: 8),
                  Expanded(child: _buildAgeCard()),
                ],
              ),
              const SizedBox(height: 24),

              // BMI Result Card with Animation
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: _buildBMIResultCard(),
              ),
              const SizedBox(height: 24),

              // Health Metrics
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: _buildHealthMetricsRow(),
              ),
              const SizedBox(height: 24),

              // Recommendation Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: _buildRecommendationCard(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================================================
  // WIDGET BUILDERS
  // ========================================================================

  Widget _buildGenderSelector() {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0, 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildGenderButton('Male', Icons.male),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildGenderButton('Female', Icons.female),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderButton(String label, IconData icon) {
    bool isSelected = gender == label;
    return GestureDetector(
      onTap: () {
        setState(() => gender = label);
        _updateBMI();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFA78BFA) : const Color(0xFF334155),
            width: 2,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFF7C3AED).withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? Colors.white : const Color(0xFF94A3B8),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeightCard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.2, 0.5)),
      ),
      child: _buildInputCard(
        title: "Height",
        unit: "cm",
        value: height.toInt().toString(),
        child: Column(
          children: [
            Text(
              height.toInt().toString(),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF7C3AED),
                inactiveTrackColor: const Color(0xFF334155),
                thumbColor: const Color(0xFF7C3AED),
                overlayColor: const Color(0xFF7C3AED).withOpacity(0.2),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 12,
                ),
              ),
              child: Slider(
                value: height,
                min: 100,
                max: 230,
                onChanged: (val) {
                  setState(() => height = val);
                  _updateBMI();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightCard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.3, 0.6)),
      ),
      child: _buildInputCard(
        title: "Weight",
        unit: "kg",
        value: weight.toString(),
        child: Column(
          children: [
            // Use FittedBox so the big number scales down on narrow widths
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weight.toString(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Use Wrap so buttons won't cause a horizontal overflow
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                _buildSmallButton(Icons.remove, () {
                  if (weight > 30) {
                    setState(() => weight--);
                    _updateBMI();
                  }
                }),
                _buildSmallButton(Icons.add, () {
                  if (weight < 200) {
                    setState(() => weight++);
                    _updateBMI();
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeCard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.4, 0.7)),
      ),
      child: _buildInputCard(
        title: "Age",
        unit: "yrs",
        value: age.toString(),
        child: Column(
          children: [
            // FittedBox prevents the large font from overflowing
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                age.toString(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                _buildSmallButton(Icons.remove, () {
                  if (age > 1) {
                    setState(() => age--);
                    _updateBMI();
                  }
                }),
                _buildSmallButton(Icons.add, () {
                  if (age < 120) {
                    setState(() => age++);
                    _updateBMI();
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIResultCard() {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.5, 0.8)),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _bmiModel.categoryColor.withOpacity(0.9),
              _bmiModel.categoryColor.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _bmiModel.categoryColor.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            const Text(
              "Your BMI Index",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _bmiModel.bmi.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _bmiModel.category,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthMetricsRow() {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.6, 0.9)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetricCard(
              title: "Ideal Weight",
              value:
                  "${_bmiModel.getIdealWeightMin().toStringAsFixed(0)} - ${_bmiModel.getIdealWeightMax().toStringAsFixed(0)}",
              unit: "kg",
              icon: Icons.trending_up,
              color: const Color(0xFF10B981),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildMetricCard(
              title: _bmiModel.getWeightToLose() > 0 ? "To Lose" : "Balanced",
              value: _bmiModel.getWeightToLose().toStringAsFixed(1),
              unit: "kg",
              icon: _bmiModel.getWeightToLose() > 0
                  ? Icons.arrow_downward
                  : Icons.check_circle,
              color: _bmiModel.getWeightToLose() > 0
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _animationController, curve: const Interval(0.7, 1)),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF334155),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _bmiModel.categoryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.health_and_safety,
                    color: _bmiModel.categoryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Health Recommendation",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _bmiModel.healthRecommendation,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFFCBD5E1),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _bmiModel.healthRiskScore,
                minHeight: 6,
                backgroundColor: const Color(0xFF334155),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.lerp(
                    const Color(0xFF10B981),
                    const Color(0xFFC62828),
                    _bmiModel.healthRiskScore,
                  )!,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Health Risk Level",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  "${(_bmiModel.healthRiskScore * 100).toStringAsFixed(0)}%",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ========================================================================
  // HELPER WIDGETS
  // ========================================================================

  Widget _buildInputCard({
    required String title,
    required String unit,
    required String value,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF334155),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildSmallButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF7C3AED),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF334155),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
