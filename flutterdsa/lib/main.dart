import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';

void main() {
  runApp(const HospitalApp());
}

/// Root app
class HospitalApp extends StatelessWidget {
  const HospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Hospital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

/// ---------------------------
/// 💫 SPLASH SCREEN (5 seconds)
/// ---------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade200,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_hospital, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Smart Hospital',
              style: TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'AI-driven Patient Flow & Room Management',
              style: TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 4,
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------
/// 🏠 DASHBOARD
/// ---------------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> options = [
      {'icon': Icons.people, 'title': 'Patient Queue', 'screen': const QueueDashboard()},
      {'icon': Icons.meeting_room, 'title': 'Rooms', 'screen': const RoomsScreen()},
      {'icon': Icons.attach_money, 'title': 'Payments', 'screen': const PaymentsScreen()},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Hospital Dashboard'),
        backgroundColor: Colors.teal.shade100,
        centerTitle: true,
      ),
      backgroundColor: Colors.teal.shade50,
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(20),
        children: options.map((opt) {
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => opt['screen']),
            ),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: Colors.white,
              shadowColor: Colors.teal.withOpacity(0.3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(opt['icon'], size: 60, color: Colors.teal),
                  const SizedBox(height: 10),
                  Text(opt['title'],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// ---------------------------
/// 🧍 PATIENT MODEL
/// ---------------------------
class Patient {
  final String name;
  final String condition;
  final DateTime addedTime;
  double amountPaid;

  Patient(this.name, this.condition, {this.amountPaid = 0})
      : addedTime = DateTime.now();

  int get priorityLevel {
    switch (condition) {
      case 'Critical':
        return 3;
      case 'Emergency':
        return 2;
      case 'Normal':
        return 1;
      default:
        return 0;
    }
  }
}

/// ---------------------------
/// 🩺 QUEUE SCREEN
/// ---------------------------
class QueueDashboard extends StatefulWidget {
  const QueueDashboard({super.key});

  @override
  State<QueueDashboard> createState() => _QueueDashboardState();
}

class _QueueDashboardState extends State<QueueDashboard> {
  List<Patient> queue = [];
  Patient? current;
  final TextEditingController _nameController = TextEditingController();
  String selectedCondition = 'Normal';

  void addPatient() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      final newPatient = Patient(name, selectedCondition);
      queue.add(newPatient);
      // Sort by priority (Critical → Emergency → Normal)
      queue.sort((a, b) => b.priorityLevel.compareTo(a.priorityLevel));
      _nameController.clear();
    });
  }

  void serveNext() {
    setState(() {
      if (queue.isNotEmpty) {
        current = queue.removeAt(0);
      } else {
        current = null;
      }
    });
  }

  Color getConditionColor(String condition) {
    switch (condition) {
      case 'Critical':
        return Colors.redAccent;
      case 'Emergency':
        return Colors.orangeAccent;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal.shade100,
        title: const Text('🩺 Patient Queue'),
        centerTitle: true,
      ),
      body: isMobile
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildLeftPanel(),
                  const SizedBox(height: 20),
                  _buildRightPanel(),
                ],
              ),
            )
          : Row(
              children: [
                Expanded(flex: 1, child: _buildLeftPanel()),
                Expanded(flex: 2, child: _buildRightPanel()),
              ],
            ),
    );
  }

  Widget _buildLeftPanel() {
    return Card(
      elevation: 8,
      shadowColor: Colors.teal.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Register New Patient',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Patient Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedCondition,
              items: ['Critical', 'Emergency', 'Normal']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => selectedCondition = val!),
              decoration: InputDecoration(
                labelText: 'Condition',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: addPatient,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Patient'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50)),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: serveNext,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Serve Next'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50)),
            ),
            const SizedBox(height: 25),
            _buildCurrentPatientCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPatientCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('🩺 Being Served',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(
            current != null
                ? '${current!.name} (${current!.condition})'
                : 'No patient being served',
            style: TextStyle(
              fontSize: 18,
              color: current == null
                  ? Colors.grey
                  : getConditionColor(current!.condition),
            ),
          ),
          if (current != null)
            Text(
              'Admitted at ${DateFormat('hh:mm a').format(current!.addedTime)}',
              style: const TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xffe0f7fa), Color(0xffffffff)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            const Text('🧾 Waiting Queue',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            queue.isEmpty
                ? const Text('No patients waiting',
                    style: TextStyle(color: Colors.grey, fontSize: 18))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: queue.length,
                    itemBuilder: (context, index) {
                      final p = queue[index];
                      return ListTile(
                        leading: Icon(Icons.person,
                            color: getConditionColor(p.condition)),
                        title: Text(p.name),
                        subtitle: Text(p.condition),
                        trailing: Text(DateFormat('hh:mm a').format(p.addedTime)),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------
/// 🏨 ROOMS SCREEN (with Map + search)
/// ---------------------------
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final Map<String, String> rooms = {
    'ICU-1': 'Occupied',
    'ICU-2': 'Available',
    'Ward-101': 'Available',
    'Ward-102': 'Occupied',
    'Ward-103': 'Available',
  };

  void toggleStatus(String key) {
    setState(() {
      rooms[key] = (rooms[key] == 'Available') ? 'Occupied' : 'Available';
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableRooms = rooms.entries.where((e) => e.value == 'Available').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏨 Rooms Availability'),
        backgroundColor: Colors.teal.shade100,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Available Rooms: $availableRooms / ${rooms.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: rooms.entries.map((entry) {
                final available = entry.value == 'Available';
                return Card(
                  child: ListTile(
                    onTap: () => toggleStatus(entry.key),
                    leading: Icon(
                      available ? Icons.check_circle : Icons.cancel,
                      color: available ? Colors.green : Colors.redAccent,
                    ),
                    title: Text(entry.key),
                    subtitle: Text(entry.value),
                    trailing: const Icon(Icons.edit),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------------------
/// 💰 PAYMENTS SCREEN (with total + search)
/// ---------------------------
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final List<Map<String, dynamic>> payments = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  void addPayment() {
    final name = _nameController.text.trim();
    final amt = double.tryParse(_amountController.text.trim()) ?? 0;
    if (name.isEmpty || amt <= 0) return;

    setState(() {
      payments.add({'name': name, 'amount': amt, 'time': DateTime.now()});
      _nameController.clear();
      _amountController.clear();
    });
  }

  double get totalCollected =>
      payments.fold(0, (sum, p) => sum + (p['amount'] as double));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 Payments'),
        backgroundColor: Colors.teal.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration:
                  const InputDecoration(labelText: 'Patient Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Amount Paid', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: addPayment,
              icon: const Icon(Icons.add),
              label: const Text('Add Payment'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            ),
            const SizedBox(height: 20),
            Text(
              'Total Collected: ₹${totalCollected.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: payments.isEmpty
                  ? const Center(child: Text('No payments recorded yet'))
                  : ListView.builder(
                      itemCount: payments.length,
                      itemBuilder: (context, index) {
                        final p = payments[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.person, color: Colors.teal),
                            title: Text(p['name']),
                            subtitle: Text(
                                'Paid at ${DateFormat('hh:mm a').format(p['time'])}'),
                            trailing: Text(
                              '₹${p['amount']}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
