import 'package:flutter/material.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const _HomeContent(),
    const _OffersPlaceholder(),
    const _WalletPlaceholder(),
    const _ProfilePlaceholder(),
  ];

  void _onItemTapped(int idx) {
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0F0F0F),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: RewardlyTheme.gradientMid,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Explore"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Wallet"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({super.key});

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/rewards"),
            style: ElevatedButton.styleFrom(
              backgroundColor: RewardlyTheme.accent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text("MY REWARDS", style: RewardlyTheme.bodyMedium.copyWith(color: Colors.black, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/refer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text("REFER & EARN", style: RewardlyTheme.bodyMedium.copyWith(color: Colors.black, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: const [
          _CategoryChip(label: "Fashion"),
          SizedBox(width: 10),
          _CategoryChip(label: "Food"),
          SizedBox(width: 10),
          _CategoryChip(label: "Electronics"),
          SizedBox(width: 10),
          _CategoryChip(label: "Beauty"),
          SizedBox(width: 10),
          _CategoryChip(label: "Grocery"),
          SizedBox(width: 10),
          _CategoryChip(label: "Fitness"),
        ],
      ),
    );
  }

  Widget _nearbyCard(String name, String cat, String dist, Color color) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0,6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 96,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)), child: Text(cat, style: TextStyle(color: color, fontWeight: FontWeight.w600))),
          const Spacer(),
          Text(dist, style: const TextStyle(color: Colors.black54)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: RewardlyTheme.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("Navigate")),
          const SizedBox(width: 8),
          OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("View")),
        ])
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top + 12.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Column(
        children: [
          // Header + Gradient area with wheel
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topPadding, 16, 18),
            decoration: BoxDecoration(gradient: RewardlyTheme.headerGradient),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(children: [
                    const SizedBox(width: 6),
                    Expanded(child: Text("Good evening, sir", style: RewardlyTheme.titleLarge)),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.notifications, color: Colors.white)),
                  ]),
                  const SizedBox(height: 8),
                  // wheel + timer
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, "/spin"),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: Stack(alignment: Alignment.center, children: [
                            // wheel background circle
                            Container(
                              width: 260,
                              height: 260,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const SweepGradient(colors: [Color(0xFFFFC107), Color(0xFF4CAF50), Color(0xFF2196F3), Color(0xFFE91E63)]),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.24), blurRadius: 16, offset: Offset(0,8))],
                              ),
                            ),
                            Container(width: 150, height: 150, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white), child: Center(child: Text("SPIN", style: RewardlyTheme.titleMedium.copyWith(color: Colors.black)))),
                            Positioned(top: 6, child: CircleAvatar(radius: 16, backgroundColor: Colors.white, child: Icon(Icons.keyboard_arrow_down, color: RewardlyTheme.primary))),
                          ]),
                        ),
                        const SizedBox(height: 10),
                        Text("Next free spin in 05:32:10", style: RewardlyTheme.bodySmall),
                        const SizedBox(height: 12),
                        _buildActionButtons(context),
                        const SizedBox(height: 12),
                        _buildCategoryChips(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // White bottom sheet / content area
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 6.0), child: Text("Nearby Stores", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 190,
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      const SizedBox(width: 6),
                      _nearbyCard("Taj Cafe", "Food", "0.8 km", const Color(0xFFEF7A85)),
                      _nearbyCard("Urban Wear", "Fashion", "1.2 km", const Color(0xFF6A78F7)),
                      _nearbyCard("ElectroHub", "Electronics", "1.9 km", const Color(0xFF4AC7C7)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 6.0), child: Text("Trending Offers", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView(
                      children: [
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.local_offer),
                            title: const Text("Flat 10% on Electronics"),
                            subtitle: const Text("Valid for selected stores"),
                            trailing: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text("View")),
                          ),
                        ),
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.local_cafe),
                            title: const Text("Buy 1 Get 1 - Coffee"),
                            subtitle: const Text("Nearby cafés"),
                            trailing: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text("View")),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  )
                ]),
              ),
            ),
          )
        ],
      ),
    );
  }
}

/// small helper widgets & placeholders

class _CategoryChip extends StatelessWidget {
  final String label;
  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: RewardlyTheme.chipDecoration,
      child: Text(label, style: RewardlyTheme.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
    );
  }
}

class _OffersPlaceholder extends StatelessWidget {
  const _OffersPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Offers (placeholder)")));
  }
}

class _WalletPlaceholder extends StatelessWidget {
  const _WalletPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Wallet (placeholder)")));
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Profile (placeholder)")));
  }
}
