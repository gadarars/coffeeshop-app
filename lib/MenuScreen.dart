import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'calibration_store.dart';
import 'coffee_image.dart';
import 'drink_detail_screen.dart';
import 'favorite_button.dart';
import 'favorites_screen.dart';
import 'menu_view_model.dart';
import 'screens/buddies_screen.dart';
import 'screens/cafes_screen.dart';
import 'screens/profile_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final MenuViewModel _viewModel = MenuViewModel();

  // Lab 6 Task 3: Shake to Surprise Me
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _shakeThreshold = 8.0;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _viewModel.load();
    _loadOffsets();
    // We react to the readings (open a dialog), so we listen() ourselves.
    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometer,
      onError: (e) => debugPrint('No accelerometer: $e'),
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel(); // before super.dispose()
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadOffsets() async {
    _offsets = await CalibrationStore.load();
  }

  void _onAccelerometer(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(
      x * x + y * y + z * z,
    ); // about 9.81 when still, in ANY pose
    if ((force - 9.81).abs() <= _shakeThreshold) return; // not a shake

    final now = DateTime.now();
    // Guard 1: one shake makes many readings
    if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
    _lastShake = now;
    // Guard 2: no dialog already open
    if (!mounted || _dialogOpen) return;
    // Guard 3: this screen is on top (not My Profile, Favorites, ...)
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _showSurprise();
  }

  Future<void> _showSurprise() async {
    final drinks = _viewModel.drinks;
    if (drinks.isEmpty) return;
    final d = drinks[Random().nextInt(drinks.length)];
    _dialogOpen = true;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Surprise!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CoffeeImage(url: d.imageUrl, width: 96),
            const SizedBox(height: 12),
            Text(d.name),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Shake again'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!_viewModel.favoriteNames.contains(d.name)) {
                _viewModel.toggleFavorite(d.name); // Lab 4
              }
              Navigator.pop(context);
            },
            child: const Text('Save to Favorites'),
          ),
        ],
      ),
    );
    _dialogOpen = false; // after the dialog closes
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.primaryContainer,
      appBar: AppBar(
        title: const Text('Our Menu'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.groups),
            tooltip: 'Coffee Buddies',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BuddiesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'My Profile',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
              _loadOffsets(); // they may have recalibrated
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_cafe),
            tooltip: 'Cafes Near You',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CafesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesScreen(
                    savedDrinks: _viewModel.drinks
                        .where((d) => _viewModel.favoriteNames.contains(d.name))
                        .toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) {
            if (_viewModel.drinks.isEmpty && _viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_viewModel.drinks.isEmpty && _viewModel.error != null) {
              return Center(child: Text('Error: ${_viewModel.error}'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _viewModel.drinks.length,
              itemBuilder: (context, index) {
                final d = _viewModel.drinks[index];
                final isFavorite = _viewModel.favoriteNames.contains(d.name);
                return Card(
                  child: ListTile(
                    leading: Hero(
                      tag: drinkHeroTag(d),
                      child: CoffeeImage(url: d.imageUrl),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DrinkDetailScreen(drink: d),
                      ),
                    ),
                    title: Text(d.name),
                    subtitle: Text(
                      d.ingredients,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: FavoriteButton(
                      isFavorite: isFavorite,
                      onPressed: () => _viewModel.toggleFavorite(d.name),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
