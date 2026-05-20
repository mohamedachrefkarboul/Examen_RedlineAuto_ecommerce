import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/notification_service.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/orders_provider.dart';
import 'login_screen.dart';
import 'my_orders_screen.dart';
import 'sell_car_screen.dart';

// ── Persistent Profile Data Providers ─────────────────────────────────────
class ProfileStringNotifier extends StateNotifier<String> {
  final String _storageKey;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ProfileStringNotifier(this._storageKey, String defaultValue)
      : super(defaultValue) {
    _load();
  }

  Future<void> _load() async {
    final value = await _storage.read(key: _storageKey);
    if (value != null && value.isNotEmpty && mounted) state = value;
  }

  Future<void> set(String value) async {
    if (value.isEmpty) return;
    await _storage.write(key: _storageKey, value: value);
    if (mounted) state = value;
  }
}

// Provider to hold the profile image bytes
final profileImageProvider = StateProvider<Uint8List?>((ref) => null);
final profileNameProvider =
    StateNotifierProvider<ProfileStringNotifier, String>((ref) {
  return ProfileStringNotifier('profile_name', 'Guest User');
});
final profileEmailProvider =
    StateNotifierProvider<ProfileStringNotifier, String>((ref) {
  return ProfileStringNotifier('profile_email', '');
});
final profileRoleProvider =
    StateNotifierProvider<ProfileStringNotifier, String>((ref) {
  return ProfileStringNotifier('user_role', 'CLIENT');
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount = ref.watch(favoritesProvider).length;
    final cartAsync = ref.watch(cartProvider);
    final orders = ref.watch(ordersProvider);
    final profileImage = ref.watch(profileImageProvider);
    final profileName = ref.watch(profileNameProvider);
    final profileEmail = ref.watch(profileEmailProvider);
    final role = ref.watch(profileRoleProvider);

    final cartItemsCount = cartAsync.when(
      data: (items) => items.fold(0, (sum, i) => sum + i.quantity),
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16161C),
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Avatar + edit button ──────────────────────────────────────
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  GestureDetector(
                    onTap: () => _pickProfileImage(context, ref),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE50914).withValues(alpha: 0.1),
                        border: Border.all(
                          color: const Color(0xFFE50914).withValues(alpha: 0.4),
                          width: 2,
                        ),
                        image: profileImage != null
                            ? DecorationImage(
                                image: MemoryImage(profileImage),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: profileImage == null
                          ? const Icon(Icons.person,
                              color: Color(0xFFE50914), size: 72)
                          : null,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _pickProfileImage(context, ref),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE50914),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Tap to change hint
            Text(
              'Tap photo to change',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.25), fontSize: 12),
            ),
            const SizedBox(height: 16),

            // ── Name & Email (tappable to edit) ───────────────────────────
            GestureDetector(
              onTap: () => _editProfile(context, ref, profileName, profileEmail),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        profileName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit, color: Colors.white38, size: 14),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profileEmail,
                    style: const TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Stats ─────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                    child: _statCard(
                        'FAVORITES', '$favoritesCount', Icons.star_border_rounded)),
                const SizedBox(width: 12),
                Expanded(
                    child: _statCard('CART ITEMS', '$cartItemsCount',
                        Icons.shopping_cart_outlined)),
                const SizedBox(width: 12),
                Expanded(
                    child: _statCard('MY ORDERS', '${orders.length}',
                        Icons.receipt_long_outlined)),
              ],
            ),
            const SizedBox(height: 28),

            // ── Settings tiles ────────────────────────────────────────────
            _settingTile(
              Icons.receipt_long_outlined,
              'My Orders',
              'Track your purchased vehicles & delivery status',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MyOrdersScreen())),
            ),
            const Divider(color: Colors.white10, height: 1),
            
            if (role == 'ADMIN') ...[
              _settingTile(
                Icons.admin_panel_settings_outlined,
                'Add Vehicle to Catalog',
                'Admin: List a new vehicle in the market',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SellCarScreen())),
              ),
              const Divider(color: Colors.white10, height: 1),
            ],

            _settingTile(
              Icons.shield_outlined,
              'Privacy & Safety',
              'Manage accounts & security settings',
              onTap: () => _showPrivacySheet(context),
            ),
            const Divider(color: Colors.white10, height: 1),
            _settingTile(
              Icons.notifications_none_outlined,
              'Notifications',
              'Manage alerts & push marketing',
              onTap: () => _showNotificationsSheet(context),
            ),
            const Divider(color: Colors.white10, height: 1),
            _settingTile(
              Icons.support_agent_rounded,
              'Help Center',
              'Get answers & contact dealership support',
              onTap: () => _showHelpSheet(context),
            ),

            const SizedBox(height: 40),

            // ── Sign Out ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.redAccent.withValues(alpha: 0.1),
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  await _storage.delete(key: 'jwt_token');
                  await _storage.delete(key: 'user_id');
                  await _storage.delete(key: 'profile_name');
                  await _storage.delete(key: 'profile_email');
                  await _storage.delete(key: 'user_role');
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                label: const Text(
                  'LOG OUT',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  Future<void> _pickProfileImage(BuildContext context, WidgetRef ref) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: Color(0xFFE50914)),
              title: const Text('Pick from Gallery',
                  style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                final picker = ImagePicker();
                final file =
                    await picker.pickImage(source: ImageSource.gallery);
                if (file != null) {
                  final bytes = await file.readAsBytes();
                  ref.read(profileImageProvider.notifier).state = bytes;
                }
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.camera_alt_rounded, color: Color(0xFFE50914)),
              title: const Text('Take a Photo',
                  style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                final picker = ImagePicker();
                final file =
                    await picker.pickImage(source: ImageSource.camera);
                if (file != null) {
                  final bytes = await file.readAsBytes();
                  ref.read(profileImageProvider.notifier).state = bytes;
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _editProfile(BuildContext context, WidgetRef ref, String currentName,
      String currentEmail) {
    final nameCtrl = TextEditingController(text: currentName);
    final emailCtrl = TextEditingController(text: currentEmail);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16161C),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Profile',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _sheetField('Full Name', nameCtrl, Icons.person_outline),
            const SizedBox(height: 16),
            _sheetField('Email Address', emailCtrl, Icons.email_outlined,
                type: TextInputType.emailAddress),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE50914),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  final newName = nameCtrl.text.trim();
                  final newEmail = emailCtrl.text.trim();
                  ref.read(profileNameProvider.notifier)
                      .set(newName.isEmpty ? currentName : newName);
                  ref.read(profileEmailProvider.notifier)
                      .set(newEmail.isEmpty ? currentEmail : newEmail);
                  Navigator.pop(context);
                },
                child: const Text('Save Changes',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PrivacySafetySheet(),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _NotificationsSheet(),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _HelpCenterSheet(),
    );
  }

  Widget _sheetField(String label, TextEditingController ctrl, IconData icon,
      {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: type,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white38, size: 20),
            filled: true,
            fillColor: const Color(0xFF22222A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFE50914), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String count, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFE50914), size: 24),
          const SizedBox(height: 12),
          Text(count,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 22,
              )),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _settingTile(IconData icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF22222A),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          )),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(subtitle,
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
      onTap: onTap,
    );
  }
}

// ── Privacy & Safety Bottom Sheet ──────────────────────────────────────────
class _PrivacySafetySheet extends StatefulWidget {
  @override
  State<_PrivacySafetySheet> createState() => _PrivacySafetySheetState();
}

class _PrivacySafetySheetState extends State<_PrivacySafetySheet> {
  bool _twoFactor = false;
  bool _faceId = true;
  bool _dataSharing = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.shield_outlined,
                  color: Color(0xFFE50914), size: 22),
              const SizedBox(width: 10),
              const Text('Privacy & Safety',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          _toggle('Two-Factor Authentication', 'Extra security for your account',
              _twoFactor, (v) => setState(() => _twoFactor = v)),
          const Divider(color: Colors.white10),
          _toggle('Face ID / Fingerprint', 'Biometric login',
              _faceId, (v) => setState(() => _faceId = v)),
          const Divider(color: Colors.white10),
          _toggle('Analytics & Data Sharing',
              'Help us improve the app', _dataSharing,
              (v) => setState(() => _dataSharing = v)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Privacy settings saved'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Save Settings',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(
      String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFE50914),
          ),
        ],
      ),
    );
  }
}

// ── Notifications Bottom Sheet ──────────────────────────────────────────────
class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet();

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  bool _orderUpdates = true;
  bool _newListings = true;
  bool _promotions = false;
  bool _priceDrops = true;

  @override
  void initState() {
    super.initState();
    final service = NotificationService();
    _orderUpdates = service.orderUpdates;
    _newListings = service.newListings;
    _promotions = service.promotions;
    _priceDrops = service.priceDrops;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.notifications_none_outlined,
                  color: Color(0xFFE50914), size: 22),
              const SizedBox(width: 10),
              const Text('Notifications',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          _toggle('Order Updates', 'Status changes for your orders',
              _orderUpdates, (v) => setState(() => _orderUpdates = v)),
          const Divider(color: Colors.white10),
          _toggle('New Listings', 'Be first to see new vehicles',
              _newListings, (v) => setState(() => _newListings = v)),
          const Divider(color: Colors.white10),
          _toggle('Promotions & Deals', 'Exclusive offers & discounts',
              _promotions, (v) => setState(() => _promotions = v)),
          const Divider(color: Colors.white10),
          _toggle('Price Drop Alerts', 'When a saved car drops in price',
              _priceDrops, (v) => setState(() => _priceDrops = v)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final service = NotificationService();
                service.orderUpdates = _orderUpdates;
                service.newListings = _newListings;
                service.promotions = _promotions;
                service.priceDrops = _priceDrops;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notification preferences saved'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Save Preferences',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(
      String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFE50914),
          ),
        ],
      ),
    );
  }
}

// ── Help Center Bottom Sheet ────────────────────────────────────────────────
class _HelpCenterSheet extends StatelessWidget {
  const _HelpCenterSheet();

  @override
  Widget build(BuildContext context) {
    final faqs = [
      ('How do I track my order?', 'Go to Profile → My Orders to see live status updates for all your purchases.'),
      ('Can I cancel my order?', 'Contact us within 24 hours of placing your order. Cash orders can be cancelled anytime before delivery.'),
      ('How do I sell my car?', 'Tap "Sell Your Vehicle" in your profile. Add photos, price, and details — your listing goes live instantly.'),
      ('Is my payment secure?', 'Yes. All card payments are encrypted end-to-end. We never store your card details.'),
      ('How long does delivery take?', 'Standard delivery is 1–5 business days depending on your location.'),
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.support_agent_rounded,
                    color: Color(0xFFE50914), size: 22),
                const SizedBox(width: 10),
                const Text('Help Center',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Frequently Asked Questions',
                style: TextStyle(color: Colors.white38, fontSize: 13)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                controller: controller,
                itemCount: faqs.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white10),
                itemBuilder: (_, i) => _FAQTile(
                    question: faqs[i].$1, answer: faqs[i].$2),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE50914)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Support email: support@redlineauto.com'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.email_outlined,
                    color: Color(0xFFE50914), size: 18),
                label: const Text('Contact Support',
                    style: TextStyle(
                        color: Color(0xFFE50914),
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FAQTile extends StatefulWidget {
  final String question;
  final String answer;
  const _FAQTile({required this.question, required this.answer});

  @override
  State<_FAQTile> createState() => _FAQTileState();
}

class _FAQTileState extends State<_FAQTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(widget.question,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFFE50914),
                  size: 20,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 8),
              Text(widget.answer,
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 13, height: 1.5)),
            ],
          ],
        ),
      ),
    );
  }
}
