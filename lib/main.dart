import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDlV6a5J75dtLDwVRE1RzS-3hhjLyTes7s",
      authDomain: "fashion-event-system.firebaseapp.com",
      projectId: "fashion-event-system",
      storageBucket: "fashion-event-system.firebasestorage.app",
      messagingSenderId: "97366161237",
      appId: "1:97366161237:web:7b5a15616ff77ddb9e21dc",
    ),
  );

  runApp(const MyApp());
}

/* ================= APP ROOT (FIXED AUTH GATE) ================= */
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const DashboardPage();
          }

          return const LoginPage();
        },
      ),
    );
  }
}

/* ================= LOGIN ================= */
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  Future<void> login() async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.text.trim(),
      password: password.text.trim(),
    );
  }

  Future<void> register() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Register failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
              ),
              const SizedBox(height: 20),

              ElevatedButton(onPressed: login, child: const Text("Login")),
              TextButton(onPressed: register, child: const Text("Register")),
            ],
          ),
        ),
      ),
    );
  }
}

/* ================= DASHBOARD ================= */
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  final events = const [
    {
      "name": "Summer Event",
      "date": "01/08/2028",
      "image": "assets/images/april.jpg",
      "desc": "Summer fashion event"
    },
    {
      "name": "Spring Event",
      "date": "01/04/2028",
      "image": "assets/images/may.jpg",
      "desc": "Spring fashion event"
    },
    {
      "name": "Winter Event",
      "date": "01/12/2028",
      "image": "assets/images/june.jpg",
      "desc": "Winter fashion event"
    },
    {
      "name": "Autumn Event",
      "date": "01/10/2028",
      "image": "assets/images/july.jpg",
      "desc": "Autumn fashion event"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fashion Events"),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          )
        ],
      ),

      // 🔥 BACKGROUND FIX
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/fashion-bg.jpg"),
            fit: BoxFit.cover,
          ),
        ),

        child: Container(
          color: Colors.black.withOpacity(0.6),

          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];

              return Card(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventPage(event: e),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.event, color: Colors.amber, size: 40),
                      Text(e["name"]!),
                      Text(e["date"]!),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/* ================= EVENT PAGE ================= */
class EventPage extends StatelessWidget {
  final Map<String, String> event;

  const EventPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(event["image"]!),
            fit: BoxFit.cover,
          ),
        ),

        child: Container(
          color: Colors.black.withOpacity(0.6),

          child: Column(
            children: [
              const SizedBox(height: 50),

              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),

              Text(
                event["name"]!,
                style: const TextStyle(fontSize: 28, color: Colors.white),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  event["desc"]!,
                  style: const TextStyle(color: Colors.white),
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GroupPage(event: event),
                    ),
                  );
                },
                child: const Text("Participants"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ================= GROUP PAGE ================= */
class GroupPage extends StatelessWidget {
  final Map<String, String> event;

  const GroupPage({super.key, required this.event});

  final groups = const {
    "Models": [
      {
        "name": "Sami",
        "email": "sami@gmail.com",
        "phone": "111",
        "location": "Oxford"
      },
      {
        "name": "Sumi",
        "email": "sumi@gmail.com",
        "phone": "222",
        "location": "London"
      }
    ],
    "Makeup Artists": [
      {
        "name": "Sani",
        "email": "sani@gmail.com",
        "phone": "333",
        "location": "Bicester"
      }
    ],
    "Child Models": [
      {
        "name": "Semi",
        "email": "semi@gmail.com",
        "phone": "444",
        "location": "Manchester"
      }
    ],
    "Photographers": [
      {
        "name": "Summi",
        "email": "summi@gmail.com",
        "phone": "555",
        "location": "Leeds"
      }
    ],
  };

  bool get isAdmin =>
      FirebaseAuth.instance.currentUser?.email == "kavya@gmail.com";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Participants")),

      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(event["image"]!),
            fit: BoxFit.cover,
          ),
        ),

        child: Container(
          color: Colors.black.withOpacity(0.6),

          child: ListView(
            children: groups.entries.map((g) {
              return ExpansionTile(
                title: Text(g.key, style: const TextStyle(color: Colors.white)),

                children: g.value.map((p) {
                  return Card(
                    child: ListTile(
                      title: Text(p["name"]!),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Email: ${p["email"]}"),
                          Text("Phone: ${p["phone"]}"),
                          Text("Location: ${p["location"]}"),
                        ],
                      ),
                      trailing: isAdmin
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ElevatedButton(
                                  onPressed: () {},
                                  child: const Text("P"),
                                ),
                                const SizedBox(width: 5),
                                ElevatedButton(
                                  onPressed: () {},
                                  child: const Text("A"),
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                }).toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}