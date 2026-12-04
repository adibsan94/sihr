part of '../index.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController controllerEmail = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();
  final formkey = GlobalKey<FormState>();

  bool hidePassword = true;
  bool rememberme = false;

  void handleRememberme(bool? value) {
    setState(() {
      rememberme = value ?? !rememberme;
    });
  }

  void handlePassword() {
    setState(() {
      hidePassword = !hidePassword;
    });
  }

  void login() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<AuthCubit>(context).login(controllerEmail.text.trim(), controllerPassword.text, rememberme, context);
    }
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<AuthCubit>(context).checkemailLogin();
  }

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontFamily: 'JakartaSansMedium',
        fontSize: 14,
        color: synergyTextMuted,
      ),
      filled: true,
      fillColor: synergyBg,
      prefixIcon: Icon(prefixIcon, size: 20, color: synergyTextMuted),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: synergyBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: synergyBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: hijau, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: synergyRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: synergyRed, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: synergyBg,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is AuthSaveEmail) {
            setState(() {
              controllerEmail.text = state.email ?? '';
            });
          }
        },
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: synergyPurpleLight2.withOpacity(0.65),
                ),
              ),
            ),
            Positioned(
              top: -40,
              left: -80,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: synergyPurpleLight.withOpacity(0.9),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: synergyBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF111126).withOpacity(0.05),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                "assets/images/logoapk.png",
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.badge_rounded,
                                  color: hijau,
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: synergyPurpleLight,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: synergyPurpleLight2),
                              ),
                              child: const Text(
                                "Si - HR",
                                style: TextStyle(
                                  color: hijau,
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 15,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "Halo,\nSelamat Datang",
                          style: TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 30,
                            height: 1.2,
                            color: synergyTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const AutoSizeText(
                          "Silahkan masukan email dan password Anda untuk melanjutkan",
                          style: TextStyle(
                            fontFamily: 'JakartaSansMedium',
                            fontSize: 14,
                            color: synergyTextMuted,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: synergyBorder),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF111126).withOpacity(0.05),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Form(
                            key: formkey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Email",
                                  style: TextStyle(
                                    fontFamily: 'JakartaSansSemiBold',
                                    fontSize: 13,
                                    color: synergyTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: controllerEmail,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  style: const TextStyle(
                                    fontFamily: 'JakartaSansMedium',
                                    fontSize: 14,
                                    color: synergyTextPrimary,
                                  ),
                                  decoration: _inputDecoration(
                                    hintText: "Masukan email anda",
                                    prefixIcon: Icons.email_outlined,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return "Email tidak boleh kosong";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  "Password",
                                  style: TextStyle(
                                    fontFamily: 'JakartaSansSemiBold',
                                    fontSize: 13,
                                    color: synergyTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: controllerPassword,
                                  obscureText: hidePassword,
                                  maxLines: 1,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => login(),
                                  style: const TextStyle(
                                    fontFamily: 'JakartaSansMedium',
                                    fontSize: 14,
                                    color: synergyTextPrimary,
                                  ),
                                  decoration: _inputDecoration(
                                    hintText: "Masukan password anda",
                                    prefixIcon: Icons.lock_outline_rounded,
                                    suffixIcon: IconButton(
                                      onPressed: handlePassword,
                                      icon: Icon(
                                        hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                        size: 20,
                                        color: synergyTextMuted,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Password tidak boleh kosong";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => handleRememberme(!rememberme),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Checkbox(
                                            value: rememberme,
                                            activeColor: hijau,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                            side: const BorderSide(color: synergyTextMuted, width: 1.4),
                                            onChanged: handleRememberme,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Ingat Saya',
                                          style: TextStyle(
                                            fontFamily: 'JakartaSansMedium',
                                            fontSize: 14,
                                            color: synergyTextPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: hijau,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      "Masuk",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'JakartaSansBold',
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
