
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartFabricationApp());
}

class SmartFabricationApp extends StatelessWidget {
  const SmartFabricationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Fabrication',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() =>
      _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final Map<String, Map<String, double>> materials = {
    'Steel': {
      'Mild Steel': 7850,
      'IS 2062': 7850,
    },
    'Iron': {
      'Cast Iron': 7200,
      'Ductile Iron': 7100,
    },
    'Copper': {
      'C101': 8940,
      'C110': 8960,
    },
    'Brass': {
      'C260': 8530,
      'C360': 8500,
    },
    'Stainless Steel': {
      'SS 304': 8000,
      'SS 316': 8000,
      'SS 430': 7700,
    },
    'Aluminium': {
      '6061': 2700,
      '6063': 2700,
      '5052': 2680,
    },
    'Zinc': {
      'Zamak 3': 6600,
    },
    'Bronze': {
      'C932': 8800,
    },
  };

  String material = 'Steel';
  String grade = 'Mild Steel';
  String shape = 'Plate';
  String densityUnit = 'kg/m³';

  final customDensity = TextEditingController();
  final a = TextEditingController();
  final b = TextEditingController();
  final c = TextEditingController();

  String result = 'Enter dimensions';
  final List<String> history = [];

  bool get isCustom => grade == 'Custom';

  double get density {
    if (isCustom) {
      final value = double.tryParse(customDensity.text);
      return value ?? 0;
    }
    return materials[material]![grade]!;
  }

  List<String> get labels {
    if (shape == 'Plate') {
      return [
        'Length (mm)',
        'Width (mm)',
        'Thickness (mm)'
      ];
    }

    if (shape == 'Pipe') {
      return [
        'Outer Diameter (mm)',
        'Inner Diameter (mm)',
        'Length (mm)'
      ];
    }

    return [
      'Diameter (mm)',
      'Length (mm)',
      ''
    ];
  }

  void calculate() {
    final x = double.tryParse(a.text);
    final y = double.tryParse(b.text);
    final z = shape == 'Round Bar'
        ? 1.0
        : double.tryParse(c.text);

    if (x == null ||
        y == null ||
        z == null ||
        x <= 0 ||
        y <= 0 ||
        z <= 0) {
      setState(() {
        result = 'Enter valid dimensions';
      });
      return;
    }

    if (shape == 'Pipe' && y >= x) {
      setState(() {
        result = 'Inner diameter must be smaller';
      });
      return;
    }

    final d = density;

    if (d <= 0) {
      setState(() {
        result = 'Enter valid density';
      });
      return;
    }

    // Convert density into kg/mm³
    final densityKgPerMm3 =
        densityUnit == 'kg/m³'
            ? d / 1000000000
            : d;

    final double volume;

    if (shape == 'Plate') {
      volume = x * y * z;
    } else if (shape == 'Pipe') {
      volume = 3.14159265359 / 4 *
          (x * x - y * y) * z;
    } else {
      volume = 3.14159265359 / 4 *
          x * x * y;
    }

    final weight = volume * densityKgPerMm3;

    setState(() {
      result = '${weight.toStringAsFixed(3)} KG';

      history.insert(
        0,
        '$material / $grade / $shape : $result',
      );

      if (history.length > 20) {
        history.removeLast();
      }
    });
  }

  void reset() {
    setState(() {
      a.clear();
      b.clear();
      c.clear();
      customDensity.clear();
      result = 'Enter dimensions';
    });
  }

  @override
  void dispose() {
    a.dispose();
    b.dispose();
    c.dispose();
    customDensity.dispose();
    super.dispose();
  }

  Widget inputField(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType:
            const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grades = [
      ...materials[material]!.keys,
      'Custom',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMART FABRICATION'),
        backgroundColor: const Color(0xFF12345A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.precision_manufacturing,
              size: 65,
              color: Color(0xFF12345A),
            ),

            const Text(
              'Smart Fabrication Calculator',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            const Text('1. SELECT METAL'),

            DropdownButtonFormField<String>(
              value: material,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: materials.keys.map((m) {
                return DropdownMenuItem(
                  value: m,
                  child: Text(m),
                );
              }).toList(),
              onChanged: (v) {
                if (v == null) return;

                setState(() {
                  material = v;
                  grade = materials[v]!.keys.first;
                  result = 'Enter dimensions';
                });
              },
            ),

            const SizedBox(height: 16),

            const Text('2. SELECT GRADE'),

            DropdownButtonFormField<String>(
              value: grade,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: grades.map((g) {
                return DropdownMenuItem(
                  value: g,
                  child: Text(g),
                );
              }).toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  grade = v;
                });
              },
            ),

            if (isCustom) ...[
              const SizedBox(height: 16),

              const Text('3. CUSTOM DENSITY'),

              inputField(
                customDensity,
                'Density value',
              ),

              DropdownButtonFormField<String>(
                value: densityUnit,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: ['kg/m³', 'kg/mm³'].map((u) {
                  return DropdownMenuItem(
                    value: u,
                    child: Text(u),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    densityUnit = v;
                  });
                },
              ),
            ],

            const SizedBox(height: 20),

            const Text('4. SELECT SHAPE'),

            DropdownButtonFormField<String>(
              value: shape,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: [
                'Plate',
                'Pipe',
                'Round Bar',
              ].map((s) {
                return DropdownMenuItem(
                  value: s,
                  child: Text(s),
                );
              }).toList(),
              onChanged: (v) {
                if (v == null) return;

                setState(() {
                  shape = v;
                  a.clear();
                  b.clear();
                  c.clear();
                });
              },
            ),

            const SizedBox(height: 20),

            const Text('5. ENTER DIMENSIONS (mm)'),

            const SizedBox(height: 10),

            inputField(a, labels[0]),
            inputField(b, labels[1]),

            if (shape != 'Round Bar')
              inputField(c, labels[2]),

            ElevatedButton.icon(
              onPressed: calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('CALCULATE WEIGHT'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF12345A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(17),
              ),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: reset,
              icon: const Icon(Icons.refresh),
              label: const Text('CLEAR / RESET'),
            ),

            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Text(
                      'CALCULATED WEIGHT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF12345A),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'CALCULATION HISTORY',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            ...history.map(
              (item) => Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(item),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Material density values are approximate.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
