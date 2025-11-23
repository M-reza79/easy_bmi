import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

// --- Constants & Types ---
const Color kBgColor = Color(0xFFF7F9F2);
const Color kBlueColor = Color(0xFF3B82F6);
const Color kGreenColor = Color(0xFF6AC144);
const Color kOrangeColor = Color(0xFFF4A261);
const Color kRedColor = Color(0xFFEF4444);

enum Gender { male, female }

enum StepState { gender, inputs, result }

class UserData {
  Gender? gender;
  double height; // cm
  int weight; // kg
  int age;

  UserData({this.gender, this.height = 170, this.weight = 65, this.age = 26});
}

class BmiResult {
  final double bmi;
  final String category;
  final Color color;

  BmiResult({required this.bmi, required this.category, required this.color});
}

// --- Gemini Service ---
class GeminiService {
  // ⚠️ نکته مهم: کلید API خودت رو اینجا بذار
  static const String apiKey = "YOUR_GEMINI_API_KEY_HERE";

  static Future<Map<String, dynamic>> getHealthAdvice(
    UserData userData,
    BmiResult result,
  ) async {
    if (apiKey == "YOUR_GEMINI_API_KEY_HERE") {
      return {
        "summary": "API Key missing.",
        "tips": ["Please add your API Key in the code."],
      };
    }

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      final prompt =
          '''
        Act as a professional nutritionist.
        User: ${userData.gender?.name}, Age: ${userData.age}, Height: ${userData.height}cm, Weight: ${userData.weight}kg.
        BMI: ${result.bmi} (${result.category}).
        
        Response JSON ONLY:
        {
          "summary": "1 sentence friendly summary.",
          "tips": ["Tip 1", "Tip 2", "Tip 3"]
        }
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      // Clean up markdown if Gemini returns ```json ... ```
      String jsonText = response.text ?? "{}";
      jsonText = jsonText.replaceAll('```json', '').replaceAll('```', '');

      return jsonDecode(jsonText);
    } catch (e) {
      return {
        "summary": "Could not connect to AI.",
        "tips": ["Stay hydrated", "Eat balanced food"],
      };
    }
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBgColor,
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  StepState currentStep = StepState.gender;
  UserData userData = UserData();
  BmiResult result = BmiResult(bmi: 0, category: '', color: kGreenColor);

  void calculateBMI() {
    double heightM = userData.height / 100;
    double bmi = userData.weight / (heightM * heightM);
    bmi = double.parse(bmi.toStringAsFixed(1));

    String category = '';
    Color color = kGreenColor;

    if (bmi < 18.5) {
      category = 'Underweight';
      color = kBlueColor;
    } else if (bmi < 25) {
      category = 'Normal';
      color = kGreenColor;
    } else if (bmi < 30) {
      category = 'Overweight';
      color = kOrangeColor;
    } else {
      category = 'Obesity';
      color = kRedColor;
    }

    setState(() {
      result = BmiResult(bmi: bmi, category: category, color: color);
      currentStep = StepState.result;
    });
  }

  void reset() {
    setState(() {
      userData = UserData();
      currentStep = StepState.gender;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    children: const [
                      TextSpan(
                        text: "BMI ",
                        style: TextStyle(color: kOrangeColor),
                      ),
                      TextSpan(
                        text: "Calculator",
                        style: TextStyle(color: kGreenColor),
                      ),
                    ],
                  ),
                ),
              ),

              // Dynamic Content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildStepContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case StepState.gender:
        return GenderStep(
          userData: userData,
          onSelect: (gender) => setState(() => userData.gender = gender),
          onNext: () => setState(() => currentStep = StepState.inputs),
        );
      case StepState.inputs:
        return InputStep(
          userData: userData,
          onUpdate: (data) => setState(() => userData = data),
          onNext: calculateBMI,
        );
      case StepState.result:
        return ResultStep(
          userData: userData,
          result: result,
          onReset: reset,
          onBack: () => setState(() => currentStep = StepState.inputs),
        );
    }
  }
}

// --- Step 1: Gender ---
class GenderStep extends StatelessWidget {
  final UserData userData;
  final Function(Gender) onSelect;
  final VoidCallback onNext;

  const GenderStep({
    super.key,
    required this.userData,
    required this.onSelect,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          "Please choose your gender",
          style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[800]),
        ),
        const Spacer(),
        _buildGenderCard(
          Gender.male,
          "Male",
          "👨",
          kGreenColor,
          const Color(0xFFE9F4EA),
        ),
        const SizedBox(height: 20),
        _buildGenderCard(
          Gender.female,
          "Female",
          "👩",
          kOrangeColor,
          const Color(0xFFFEF5E7),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: userData.gender != null ? onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: userData.gender != null
                  ? kGreenColor
                  : Colors.grey[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: userData.gender != null ? 8 : 0,
            ),
            child: const Text(
              "Continue",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderCard(
    Gender gender,
    String label,
    String emoji,
    Color activeColor,
    Color activeBg,
  ) {
    bool isSelected = userData.gender == gender;
    return GestureDetector(
      onTap: () => onSelect(gender),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? activeColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: activeColor.withOpacity(0.2), blurRadius: 10)]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? activeColor : Colors.grey,
                  ),
                ),
              ],
            ),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.5)
                    : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 35)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Step 2: Inputs ---
class InputStep extends StatelessWidget {
  final UserData userData;
  final Function(UserData) onUpdate;
  final VoidCallback onNext;

  const InputStep({
    super.key,
    required this.userData,
    required this.onUpdate,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          "Please modify the values",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            children: [
              // Height Slider
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Height (cm)",
                        style: TextStyle(color: Colors.grey),
                      ),
                      Expanded(
                        child: RotatedBox(
                          quarterTurns: -1,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 50,
                              activeTrackColor: Colors.transparent,
                              inactiveTrackColor: Colors.transparent,
                              thumbColor: kOrangeColor,
                              overlayColor: kOrangeColor.withOpacity(0.2),
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 15,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Fake Ruler Lines
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: List.generate(
                                    10,
                                    (index) => Container(
                                      width: 2,
                                      height: 20,
                                      color: Colors.grey[300],
                                    ),
                                  ),
                                ),
                                Slider(
                                  value: userData.height,
                                  min: 100,
                                  max: 220,
                                  onChanged: (val) {
                                    userData.height = val;
                                    onUpdate(userData);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Text(
                        "${userData.height.toInt()}",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: kOrangeColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Age & Weight
              Expanded(
                child: Column(
                  children: [
                    _buildCounterCard("Age", userData.age, (val) {
                      userData.age = val;
                      onUpdate(userData);
                    }),
                    const SizedBox(height: 16),
                    _buildCounterCard("Weight (kg)", userData.weight, (val) {
                      userData.weight = val;
                      onUpdate(userData);
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: kGreenColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              "Calculate",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterCard(String title, int value, Function(int) onChange) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(
              "$value",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: kOrangeColor,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _roundBtn(LucideIcons.minus, () => onChange(value - 1)),
                const SizedBox(width: 12),
                _roundBtn(LucideIcons.plus, () => onChange(value + 1)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Icon(icon, size: 20, color: Colors.grey),
      ),
    );
  }
}

// --- Step 3: Result ---
class ResultStep extends StatefulWidget {
  final UserData userData;
  final BmiResult result;
  final VoidCallback onReset;
  final VoidCallback onBack;

  const ResultStep({
    super.key,
    required this.userData,
    required this.result,
    required this.onReset,
    required this.onBack,
  });

  @override
  State<ResultStep> createState() => _ResultStepState();
}

class _ResultStepState extends State<ResultStep> {
  Future<Map<String, dynamic>>? adviceFuture;

  @override
  void initState() {
    super.initState();
    adviceFuture = GeminiService.getHealthAdvice(
      widget.userData,
      widget.result,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(LucideIcons.chevronLeft, color: Colors.grey),
              label: const Text("Back", style: TextStyle(color: Colors.grey)),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Your BMI is",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kBlueColor,
            ),
          ),

          // Simple Custom Gauge
          SizedBox(
            height: 200,
            width: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: widget.result.bmi / 40, // Assume max 40
                  strokeWidth: 20,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.result.color,
                  ),
                ),
                Text(
                  "${widget.result.bmi}",
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: widget.result.color,
                  ),
                ),
              ],
            ),
          ),
          Text(
            widget.result.category,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: widget.result.color,
            ),
          ),

          const SizedBox(height: 20),

          // AI Insights
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(LucideIcons.sparkles, color: Colors.purple, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "AI Health Insights",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FutureBuilder<Map<String, dynamic>>(
                  future: adviceFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LinearProgressIndicator(color: kGreenColor);
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Text("Could not load insights.");
                    }
                    final data = snapshot.data!;
                    final tips = List<String>.from(data['tips'] ?? []);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['summary'] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        ...tips.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: CircleAvatar(
                                    radius: 3,
                                    backgroundColor: kGreenColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Info Grid
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoItem("Weight", "${widget.userData.weight} kg"),
                _infoItem("Height", "${widget.userData.height.toInt()} cm"),
                _infoItem("Age", "${widget.userData.age}"),
                _infoItem(
                  "Gender",
                  "${widget.userData.gender?.name.toUpperCase()}",
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton.icon(
              onPressed: widget.onReset,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(LucideIcons.refreshCcw, color: Colors.white),
              label: const Text(
                "Recalculate",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}
