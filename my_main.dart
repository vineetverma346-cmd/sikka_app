import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SikkaCloneApp());
}

class SikkaCloneApp extends StatelessWidget {
  const SikkaCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rewards App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  int coins = 100; // 100 SP = ₹1.00 Welcome Bonus
  int captchaDoneToday = 0;
  final int maxDailyCaptcha = 150; // Daily 150 ad tasks
  final int rewardPerAd = 8; // Per ad 8 coins
  bool dailyCheckInDone = false;

  void addCoins(int amount) {
    setState(() {
      coins += amount;
    });
  }

  void incrementCaptcha() {
    setState(() {
      captchaDoneToday++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        coins: coins,
        captchaDoneToday: captchaDoneToday,
        maxDailyCaptcha: maxDailyCaptcha,
        rewardPerAd: rewardPerAd,
        dailyCheckInDone: dailyCheckInDone,
        onDailyCheckIn: () {
          if (!dailyCheckInDone) {
            setState(() {
              dailyCheckInDone = true;
              coins += 10;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Daily Check-in: +10 SP mile!')),
            );
          }
        },
        onOpenCaptcha: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CaptchaScreen(
                doneCount: captchaDoneToday,
                maxCount: maxDailyCaptcha,
                rewardPerAd: rewardPerAd,
                onRewardEarned: () {
                  addCoins(rewardPerAd);
                  incrementCaptcha();
                },
              ),
            ),
          );
        },
      ),
      WalletScreen(coins: coins),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
        ],
      ),
    );
  }
}

// ---------------- HOME SCREEN ----------------
class HomeScreen extends StatelessWidget {
  final int coins;
  final int captchaDoneToday;
  final int maxDailyCaptcha;
  final int rewardPerAd;
  final bool dailyCheckInDone;
  final VoidCallback onDailyCheckIn;
  final VoidCallback onOpenCaptcha;

  const HomeScreen({
    super.key,
    required this.coins,
    required this.captchaDoneToday,
    required this.maxDailyCaptcha,
    required this.rewardPerAd,
    required this.dailyCheckInDone,
    required this.onDailyCheckIn,
    required this.onOpenCaptcha,
  });

  @override
  Widget build(BuildContext context) {
    double rupees = coins / 100.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rewards', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.black87, size: 18),
                const SizedBox(width: 4),
                Text(
                  '$coins SP (₹${rupees.toStringAsFixed(2)})',
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTaskCard(
            title: 'Daily Check-in',
            subtitle: dailyCheckInDone ? 'Aaj ka bonus mil chuka hai' : 'Roz +10 SP free paayein',
            icon: Icons.calendar_today,
            color: Colors.blue,
            onTap: onDailyCheckIn,
          ),
          const SizedBox(height: 12),
          _buildTaskCard(
            title: 'Complete Captcha',
            subtitle: 'Progress: $captchaDoneToday / $maxDailyCaptcha  |  +$rewardPerAd SP per ad',
            icon: Icons.spellcheck,
            color: Colors.green,
            onTap: onOpenCaptcha,
          ),
          const SizedBox(height: 12),
          _buildTaskCard(
            title: 'Playtime Games & Offers',
            subtitle: 'Offerwall SDK (PubScale / Adjoe) yahan connect hoga',
            icon: Icons.sports_esports,
            color: Colors.orange,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Next step mein Offerwall connect karenge!')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildTaskCard(
            title: 'Refer & Earn',
            subtitle: 'Dosto ko invite karein aur 2% lifetime commission paayein',
            icon: Icons.share,
            color: Colors.purple,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Referral code: USER1234 copied!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(fontSize: 13)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ---------------- SAFE CAPTCHA SCREEN ----------------
class CaptchaScreen extends StatefulWidget {
  final int doneCount;
  final int maxCount;
  final int rewardPerAd;
  final VoidCallback onRewardEarned;

  const CaptchaScreen({
    super.key,
    required this.doneCount,
    required this.maxCount,
    required this.rewardPerAd,
    required this.onRewardEarned,
  });

  @override
  State<CaptchaScreen> createState() => _CaptchaScreenState();
}

class _CaptchaScreenState extends State<CaptchaScreen> {
  final Random _random = Random();
  late String targetLetter;
  late List<String> options;
  late int currentDone;
  int cooldownSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    currentDone = widget.doneCount;
    _generateNewCaptcha();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateNewCaptcha() {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    Set<String> picked = {};
    while (picked.length < 4) {
      picked.add(letters[_random.nextInt(letters.length)]);
    }
    options = picked.toList();
    targetLetter = options[_random.nextInt(4)];
    setState(() {});
  }

  void _startCooldown() {
    setState(() => cooldownSeconds = 10); // 10 sec safe gap
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => cooldownSeconds = 0);
      } else {
        setState(() => cooldownSeconds--);
      }
    });
  }

  void _checkAnswer(String selected) {
    if (currentDone >= widget.maxCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aaj ki limit (${widget.maxCount}/${widget.maxCount}) poori ho gayi hai!')),
      );
      return;
    }

    if (cooldownSeconds > 0) return;

    if (selected == targetLetter) {
      _showSafeRewardedAdDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Galat letter! Dobara try karein.')),
      );
    }
  }

  void _showSafeRewardedAdDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Sahi Jawab! 🎉'),
        content: Text('${widget.rewardPerAd} SP claim karne ke liye 1 short Rewarded Video Ad dekhein.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onRewardEarned();
              setState(() {
                currentDone++;
              });
              _generateNewCaptcha();
              _startCooldown();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('+${widget.rewardPerAd} SP aapke wallet mein add ho gaye!')),
              );
            },
            child: Text('Watch Ad & Claim +${widget.rewardPerAd} SP'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Captcha'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Daily Limit: $currentDone / ${widget.maxCount}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: Column(
                children: [
                  const Text('Find this letter:', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(
                    targetLetter,
                    style: const TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            if (cooldownSeconds > 0)
              Text(
                'Next captcha in $cooldownSeconds seconds...',
                style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold),
              )
            else
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 2.2,
                children: options.map((letter) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _checkAnswer(letter),
                    child: Text(letter, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------- WALLET SCREEN ----------------
class WalletScreen extends StatelessWidget {
  final int coins;
  const WalletScreen({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    double rupees = coins / 100.0;
    bool canWithdraw = coins >= 1000; // ₹10 minimum

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wallet'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.deepPurple, Colors.indigo]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    '₹${rupees.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                  ),
                  Text('$coins SP', style: const TextStyle(color: Colors.amber, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: canWithdraw
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Withdraw request Firebase par jayegi!')),
                        );
                      }
                    : null,
                child: Text(canWithdraw ? 'Withdraw Now' : 'Minimum Withdraw ₹10 (1000 SP)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
