import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../MishaPart/main_navigation.dart';
import '../MishaPart/tutor_model.dart' as model;
import 'package:intl/intl.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _icController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _addressNoController = TextEditingController();
  final TextEditingController _street1Controller = TextEditingController();
  final TextEditingController _street2Controller = TextEditingController();
  final TextEditingController _postcodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedLevel;
  String _selectedGender = '-';
  bool _isLoading = false;

  final List<String> _levels = ['Form 3', 'Form 4', 'Form 5'];
  final List<String> _genders = ['-', 'Male', 'Female'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dobController.dispose();
    _icController.dispose();
    _hpController.dispose();
    _addressNoController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _postcodeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 6)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final phone = _hpController.text.trim();
      final level = _selectedLevel ?? 'Form 5';

      await _authService.registerWithEmail(
        email: email,
        password: _passwordController.text.trim(),
        name: name,
        phone: phone,
        additionalProfileData: {
          'dob': _dobController.text.trim(),
          'ic': _icController.text.trim(),
          'level': level,
          'gender': _selectedGender,
          'address': {
            'no': _addressNoController.text.trim(),
            'street1': _street1Controller.text.trim(),
            'street2': _street2Controller.text.trim(),
            'postcode': _postcodeController.text.trim(),
            'city': _cityController.text.trim(),
            'state': _stateController.text.trim(),
          },
        },
      );

      if (mounted) {
        final currentUser = model.User(
          name: name,
          email: email,
          profileImage: "https://ui-avatars.com/api/?name=$name&background=random",
          phoneNumber: phone,
          joinedDate: DateFormat('MMMM yyyy').format(DateTime.now()),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => MainNavigation(user: currentUser),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            centerTitle: true,
            title: const Text('CREATE ACCOUNT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [colorScheme.primary, colorScheme.primary.withBlue(200)],
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.school_rounded, color: Colors.white, size: 48),
                        const SizedBox(height: 8),
                        Text('Welcome to Learnify', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Personal Information", theme),
                    _buildTextField(_nameController, "Full Name", Icons.person_outline, theme),
                    _buildTextField(_emailController, "Email Address", Icons.email_outlined, theme),
                    _buildTextField(_passwordController, "Password", Icons.lock_outline, theme, isPassword: true),
                    
                    Row(
                      children: [
                        Expanded(child: _buildDatePickerField(theme)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(_icController, "IC Number", Icons.badge_outlined, theme, isNumeric: true)),
                      ],
                    ),

                    Row(
                      children: [
                        Expanded(child: _buildDropdownField(_levels, _selectedLevel, (val) => setState(() => _selectedLevel = val), "Education Level", theme)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDropdownField(_genders, _selectedGender, (val) => setState(() => _selectedGender = val!), "Gender", theme)),
                      ],
                    ),
                    
                    _buildTextField(_hpController, "Phone Number", Icons.phone_iphone_rounded, theme, isNumeric: true),

                    const SizedBox(height: 24),
                    _buildSectionTitle("Home Address", theme),
                    _buildTextField(_addressNoController, "House/Unit No.", Icons.home_outlined, theme),
                    _buildTextField(_street1Controller, "Street Name 1", Icons.map_outlined, theme),
                    _buildTextField(_street2Controller, "Street Name 2 (Optional)", Icons.map_outlined, theme, isRequired: false),

                    Row(
                      children: [
                        Expanded(child: _buildTextField(_postcodeController, "Postcode", Icons.location_on_outlined, theme, isNumeric: true)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(_cityController, "City", Icons.location_city_rounded, theme)),
                      ],
                    ),

                    _buildTextField(_stateController, "State", Icons.public_rounded, theme),

                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: colorScheme.primary.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'REGISTER NOW',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1),
                            ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, top: 8),
      child: Text(
        title.toUpperCase(), 
        style: TextStyle(
          fontWeight: FontWeight.w900, 
          color: theme.colorScheme.primary,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, ThemeData theme, {bool isNumeric = false, bool isRequired = true, bool isPassword = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        style: TextStyle(color: theme.colorScheme.onSurface),
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: theme.hintColor, fontSize: 14),
          prefixIcon: Icon(icon, color: theme.colorScheme.primary, size: 20),
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.05))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: theme.colorScheme.primary, width: 2)),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) return 'Required';
          if (isPassword && value != null && value.length < 6) return 'At least 6 characters';
          return null;
        },
      ),
    );
  }

  Widget _buildDatePickerField(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: _dobController,
        readOnly: true,
        onTap: () => _selectDate(context),
        style: TextStyle(color: theme.colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: "Date of Birth",
          hintStyle: TextStyle(color: theme.hintColor, fontSize: 14),
          prefixIcon: Icon(Icons.calendar_today_rounded, color: theme.colorScheme.primary, size: 18),
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.05))),
        ),
        validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
      ),
    );
  }

  Widget _buildDropdownField(List<String> items, String? value, Function(String?) onChanged, String hint, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        dropdownColor: theme.colorScheme.surface,
        style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: theme.hintColor, fontSize: 14),
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.05))),
        ),
        validator: (value) => (value == null || value == '-') ? 'Required' : null,
      ),
    );
  }
}
