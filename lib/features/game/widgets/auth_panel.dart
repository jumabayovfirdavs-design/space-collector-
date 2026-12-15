import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/constants/game_constants.dart';
import '../logic/game_controller.dart';
import 'neon_widgets.dart';

/// Kirish (Login) va Ro'yxatdan o'tish (Register) paneli.
class AuthPanel extends StatefulWidget {
  const AuthPanel({super.key, required this.controller});

  final GameController controller;

  @override
  State<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<AuthPanel> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _userFocus = FocusNode();
  final _passFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _userFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    _confirm.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final c = widget.controller;
    final error = _register
        ? await c.register(_user.text, _pass.text, _confirm.text)
        : await c.login(_user.text, _pass.text);
    // Muvaffaqiyatli bo'lsa controller menyuga o'tadi va bu vidjet yo'qoladi.
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  void _setMode(bool register) {
    if (_register == register) return;
    setState(() {
      _register = register;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: NeonPanel(
        width: 420,
        padding: const EdgeInsets.fromLTRB(28, 18, 28, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldTitle('SPACE\nCOLLECTOR', fontSize: 38),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _AuthTab(
                    label: 'LOGIN',
                    selected: !_register,
                    onTap: () => _setMode(false),
                  ),
                ),
                Expanded(
                  child: _AuthTab(
                    label: 'REGISTER',
                    selected: _register,
                    onTap: () => _setMode(true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _field(
              controller: _user,
              focus: _userFocus,
              label: 'Username',
              icon: Icons.person,
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_]')),
                LengthLimitingTextInputFormatter(12),
              ],
              onSubmitted: () => _passFocus.requestFocus(),
            ),
            const SizedBox(height: 10),
            _field(
              controller: _pass,
              focus: _passFocus,
              label: 'Password',
              icon: Icons.lock,
              obscure: true,
              formatters: [LengthLimitingTextInputFormatter(32)],
              onSubmitted: () =>
                  _register ? _confirmFocus.requestFocus() : _submit(),
            ),
            if (_register) ...[
              const SizedBox(height: 10),
              _field(
                controller: _confirm,
                focus: _confirmFocus,
                label: 'Confirm password',
                icon: Icons.lock_outline,
                obscure: true,
                formatters: [LengthLimitingTextInputFormatter(32)],
                onSubmitted: _submit,
              ),
            ],
            SizedBox(
              height: 28,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _error ?? '',
                  style: const TextStyle(
                    color: Color(0xFFFF6B5B),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            NeonButton(
              label: _register ? 'CREATE ACCOUNT' : 'LOGIN',
              icon: _register ? Icons.person_add : Icons.login,
              width: 300,
              height: 50,
              onTap: _submit,
            ),
            const SizedBox(height: 10),
            Text(
              'ACCOUNT IS STORED LOCALLY ON THIS COMPUTER',
              style: TextStyle(
                color: AppColors.dim.withAlpha(190),
                fontSize: 10.5,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required FocusNode focus,
    required String label,
    required IconData icon,
    required VoidCallback onSubmitted,
    bool obscure = false,
    List<TextInputFormatter> formatters = const [],
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: controller,
      focusNode: focus,
      obscureText: obscure,
      inputFormatters: formatters,
      cursorColor: AppColors.cyan,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.dim),
        floatingLabelStyle: const TextStyle(color: AppColors.cyan),
        prefixIcon: Icon(icon, color: AppColors.cyan, size: 20),
        filled: true,
        fillColor: AppColors.cyan.withAlpha(20),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        enabledBorder: border(AppColors.cyan.withAlpha(120), 1.2),
        focusedBorder: border(AppColors.cyan, 2),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  const _AuthTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.cyan : AppColors.dim.withAlpha(80),
                width: selected ? 3 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.dim,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
