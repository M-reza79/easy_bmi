import 'package:easy_bmi/core/colrs.dart';
import 'package:flutter/material.dart';

class HomeFile extends StatefulWidget {
  const HomeFile({super.key});

  @override
  State<HomeFile> createState() => _HomeFileState();
}

class _HomeFileState extends State<HomeFile> {
  // متغیرهای پیش‌فرض (به جای TextEditingController)
  int height = 170;
  int weight = 65;
  int age = 26;
  bool isMale = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- بخش انتخاب جنسیت ---
          Text(
            'Please choose your gender',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => isMale = true),
                  child: GenderCard(
                    icon: Icons.male,
                    label: 'Male',
                    isActive: isMale,
                    color: Colors.blue[100]!,
                  ),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => isMale = false),
                  child: GenderCard(
                    icon: Icons.female,
                    label: 'Female',
                    isActive: !isMale,
                    color: Colors.red[100]!,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20),

          // --- بخش قد و وزن و سن (لایه بندی جدید) ---
          Expanded(
            child: Row(
              children: [
                // ستون سمت چپ (قد - اسلایدر عمودی یا معمولی)
                // برای سادگی از طراحی کارتی استفاده میکنیم
                Expanded(
                  flex: 3, // فضای بیشتر برای قد
                  child: Container(
                    decoration: BoxDecoration(
                      color: activeCardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Height (cm)', style: TextStyle(color: iconColor)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              height.toString(),
                              style: TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: buttonColor,
                            thumbColor: buttonColor,
                            overlayColor: buttonColor.withAlpha(30),
                            thumbShape: RoundSliderThumbShape(
                              enabledThumbRadius: 15.0,
                            ),
                            overlayShape: RoundSliderOverlayShape(
                              overlayRadius: 30.0,
                            ),
                          ),
                          child: Slider(
                            value: height.toDouble(),
                            min: 120.0,
                            max: 220.0,
                            onChanged: (double newValue) {
                              setState(() {
                                height = newValue.round();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: 15),

                // ستون سمت راست (سن و وزن)
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // کارت سن
                      Expanded(
                        child: CounterCard(
                          label: 'Age',
                          value: age,
                          onIncrement: () => setState(() => age++),
                          onDecrement: () => setState(() => age--),
                        ),
                      ),
                      SizedBox(height: 15),
                      // کارت وزن
                      Expanded(
                        child: CounterCard(
                          label: 'Weight (kg)',
                          value: weight,
                          onIncrement: () => setState(() => weight++),
                          onDecrement: () => setState(() => weight--),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // --- دکمه محاسبه ---
          GestureDetector(
            onTap: () {
              // منطق محاسبه BMI
              double heightM = height / 100;
              double bmi = weight / (heightM * heightM);

              // نمایش نتیجه (فعلاً به صورت ساده در SnackBar یا دیالوگ)
              // در مرحله بعد می‌توانیم صفحه نتیجه را بسازیم
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Your BMI"),
                  content: Text(
                    bmi.toStringAsFixed(1),
                    style: TextStyle(fontSize: 40, color: buttonColor),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("OK"),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              child: Center(
                child: Text(
                  'Calculate',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              color: buttonColor,
              margin: EdgeInsets.only(top: 10),
              width: double.infinity,
              height: 70,
            ), // دکمه مستطیلی پایین صفحه با گوشه‌های گرد باید داخل Container والد باشد
          ),
        ],
      ),
    );
  }
}

// --- ویجت‌های کمکی برای تمیز شدن کد ---

class GenderCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color color;

  const GenderCard({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: isActive ? color : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
        border: isActive ? Border.all(color: color, width: 3) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: isActive ? Colors.white : Colors.grey),
          SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              color: isActive ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const CounterCard({
    required this.label,
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: Color(0xFF5E5E5E))),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: Color(0xFF4A4A4A),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RoundIconButton(icon: Icons.remove, onPressed: onDecrement),
              SizedBox(width: 10),
              RoundIconButton(icon: Icons.add, onPressed: onIncrement),
            ],
          ),
        ],
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const RoundIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return RawMaterialButton(
      child: Icon(icon, color: Color(0xFF4A4A4A)),
      onPressed: onPressed,
      elevation: 0,
      constraints: BoxConstraints.tightFor(width: 40.0, height: 40.0),
      shape: CircleBorder(),
      fillColor: Colors.white,
    );
  }
}
