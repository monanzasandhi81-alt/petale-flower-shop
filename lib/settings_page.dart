import 'package:flutter/material.dart';
import 'main.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() =>
      _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool orderNotifications = true;
  bool offersNotifications = true;

  // =====================================================
  // CHECK DARK MODE FROM GLOBAL THEME
  // =====================================================

  bool get isDarkMode {
    return themeNotifier.value == ThemeMode.dark;
  }

  // =====================================================
  // SHOW INFO DIALOG
  // =====================================================

  void showInfoDialog(
      String title,
      String message,
      ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDarkMode
              ? const Color(0xFF2C2024)
              : Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),

          title: Text(
            title,
            style: const TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Text(
            message,
            style: TextStyle(
              color: isDarkMode
                  ? Colors.white70
                  : Colors.grey,
              height: 1.5,
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                "OK",
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,

      builder: (
          context,
          currentTheme,
          child,
          ) {
        final bool dark =
            currentTheme == ThemeMode.dark;

        return Scaffold(
          backgroundColor: dark
              ? const Color(0xFF171114)
              : const Color(0xFFFFF8FA),

          // =================================================
          // APP BAR
          // =================================================

          appBar: AppBar(
            backgroundColor: dark
                ? const Color(0xFF241B1F)
                : Colors.white,

            elevation: 0,

            surfaceTintColor:
            Colors.transparent,

            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },

              icon: const Icon(
                Icons.arrow_back,
                color: Colors.pink,
              ),
            ),

            title: const Text(
              "Settings",
              style: TextStyle(
                color: Colors.pink,
                fontWeight:
                FontWeight.bold,
                fontSize: 22,
              ),
            ),

            centerTitle: true,
          ),

          // =================================================
          // BODY
          // =================================================

          body: SingleChildScrollView(
            padding:
            const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // =========================================
                // SETTINGS INTRO
                // =========================================

                Container(
                  width:
                  double.infinity,

                  padding:
                  const EdgeInsets.all(
                      20),

                  decoration:
                  BoxDecoration(
                    color: dark
                        ? const Color(
                        0xFF2C2024)
                        : Colors.white,

                    borderRadius:
                    BorderRadius.circular(
                        20),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink
                            .withOpacity(
                            0.07),
                        blurRadius: 10,
                        offset:
                        const Offset(
                            0, 4),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [

                      Container(
                        height: 58,
                        width: 58,

                        decoration:
                        BoxDecoration(
                          color: Colors
                              .pink
                              .shade50,

                          shape:
                          BoxShape.circle,
                        ),

                        child:
                        const Icon(
                          Icons
                              .settings_outlined,
                          color:
                          Colors.pink,
                          size: 30,
                        ),
                      ),

                      const SizedBox(
                          width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              "Manage Your Preferences",

                              style:
                              TextStyle(
                                fontSize: 19,
                                fontWeight:
                                FontWeight
                                    .bold,

                                color: dark
                                    ? Colors
                                    .white
                                    : Colors
                                    .black87,
                              ),
                            ),

                            const SizedBox(
                                height: 5),

                            Text(
                              "Customize your Pétale experience.",

                              style:
                              TextStyle(
                                color: dark
                                    ? Colors
                                    .white70
                                    : Colors
                                    .grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                    height: 25),

                // =========================================
                // ACCOUNT
                // =========================================

                sectionTitle(
                  "Account",
                  dark,
                ),

                const SizedBox(
                    height: 10),

                SettingsOption(
                  icon:
                  Icons.person_outline,

                  title:
                  "Edit Profile",

                  subtitle:
                  "Update your name and email",

                  onTap: () {
                    showInfoDialog(
                      "Edit Profile",
                      "Profile editing options "
                          "will be available here.",
                    );
                  },

                  darkMode: dark,
                ),

                SettingsOption(
                  icon:
                  Icons.location_on_outlined,

                  title:
                  "Delivery Address",

                  subtitle:
                  "Manage your saved address",

                  onTap: () {
                    showInfoDialog(
                      "Delivery Address",
                      "You can manage your delivery "
                          "address here.",
                    );
                  },

                  darkMode: dark,
                ),

                const SizedBox(
                    height: 25),

                // =========================================
                // NOTIFICATIONS
                // =========================================

                sectionTitle(
                  "Notifications",
                  dark,
                ),

                const SizedBox(
                    height: 10),

                SettingsSwitch(
                  icon:
                  Icons
                      .notifications_outlined,

                  title:
                  "Order Notifications",

                  subtitle:
                  "Get updates about your orders",

                  value:
                  orderNotifications,

                  onChanged: (value) {
                    setState(() {
                      orderNotifications =
                          value;
                    });
                  },

                  darkMode: dark,
                ),

                SettingsSwitch(
                  icon:
                  Icons
                      .local_offer_outlined,

                  title:
                  "Offers & Promotions",

                  subtitle:
                  "Receive special offers",

                  value:
                  offersNotifications,

                  onChanged: (value) {
                    setState(() {
                      offersNotifications =
                          value;
                    });
                  },

                  darkMode: dark,
                ),

                const SizedBox(
                    height: 25),

                // =========================================
                // APPEARANCE
                // =========================================

                sectionTitle(
                  "Appearance",
                  dark,
                ),

                const SizedBox(
                    height: 10),

                SettingsSwitch(
                  icon:
                  Icons.dark_mode_outlined,

                  title:
                  "Dark Mode",

                  subtitle:
                  "Apply dark mode to the app",

                  value: dark,

                  onChanged: (value) {
                    themeNotifier.value =
                    value
                        ? ThemeMode.dark
                        : ThemeMode.light;
                  },

                  darkMode: dark,
                ),

                const SizedBox(
                    height: 25),

                // =========================================
                // INFORMATION
                // =========================================

                sectionTitle(
                  "Information",
                  dark,
                ),

                const SizedBox(
                    height: 10),

                SettingsOption(
                  icon:
                  Icons.info_outline,

                  title:
                  "About Pétale",

                  subtitle:
                  "Learn more about our flower shop",

                  onTap: () {
                    showInfoDialog(
                      "About Pétale",
                      "Pétale is a beautiful flower "
                          "shopping experience created for "
                          "every special moment. 🌸",
                    );
                  },

                  darkMode: dark,
                ),

                SettingsOption(
                  icon:
                  Icons.privacy_tip_outlined,

                  title:
                  "Privacy Policy",

                  subtitle:
                  "Read our privacy information",

                  onTap: () {
                    showInfoDialog(
                      "Privacy Policy",
                      "Your privacy is important to us. "
                          "Your information should always "
                          "be handled responsibly.",
                    );
                  },

                  darkMode: dark,
                ),

                SettingsOption(
                  icon:
                  Icons.description_outlined,

                  title:
                  "Terms & Conditions",

                  subtitle:
                  "View our terms and conditions",

                  onTap: () {
                    showInfoDialog(
                      "Terms & Conditions",
                      "Terms and conditions for using "
                          "the Pétale flower shopping app.",
                    );
                  },

                  darkMode: dark,
                ),

                const SizedBox(
                    height: 30),

                // =========================================
                // FOOTER
                // =========================================

                Center(
                  child: Column(
                    children: [

                      const Text(
                        "Pétale 🌸",

                        style: TextStyle(
                          color: Colors.pink,
                          fontSize: 20,
                          fontWeight:
                          FontWeight.bold,
                          fontFamily:
                          "serif",
                        ),
                      ),

                      const SizedBox(
                          height: 5),

                      Text(
                        "Flowers for every beautiful moment",

                        style: TextStyle(
                          color: dark
                              ? Colors
                              .white54
                              : Colors
                              .grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                    height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget sectionTitle(
      String title,
      bool dark,
      ) {
    return Text(
      title,

      style: TextStyle(
        color: dark
            ? Colors.white
            : Colors.black87,

        fontSize: 21,
        fontWeight:
        FontWeight.bold,
      ),
    );
  }
}

// =====================================================
// SETTINGS OPTION
// =====================================================

class SettingsOption
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool darkMode;

  const SettingsOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.darkMode,
  });

  @override
  Widget build(
      BuildContext context) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),

      decoration:
      BoxDecoration(
        color: darkMode
            ? const Color(0xFF2C2024)
            : Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        boxShadow: [
          BoxShadow(
            color: Colors.pink
                .withOpacity(0.06),

            blurRadius: 8,

            offset:
            const Offset(0, 3),
          ),
        ],
      ),

      child: ListTile(
        onTap: onTap,

        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 4,
        ),

        leading: Container(
          height: 44,
          width: 44,

          decoration:
          BoxDecoration(
            color:
            Colors.pink.shade50,

            borderRadius:
            BorderRadius.circular(
                12),
          ),

          child: Icon(
            icon,
            color:
            Colors.pink,
            size: 22,
          ),
        ),

        title: Text(
          title,

          style: TextStyle(
            color: darkMode
                ? Colors.white
                : Colors.black87,

            fontSize: 16,

            fontWeight:
            FontWeight.w600,
          ),
        ),

        subtitle: Text(
          subtitle,

          style: TextStyle(
            color: darkMode
                ? Colors.white60
                : Colors.grey,

            fontSize: 12,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: Colors.grey,
        ),
      ),
    );
  }
}

// =====================================================
// SETTINGS SWITCH
// =====================================================

class SettingsSwitch
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool darkMode;

  const SettingsSwitch({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.darkMode,
  });

  @override
  Widget build(
      BuildContext context) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),

      decoration:
      BoxDecoration(
        color: darkMode
            ? const Color(0xFF2C2024)
            : Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        boxShadow: [
          BoxShadow(
            color: Colors.pink
                .withOpacity(0.06),

            blurRadius: 8,

            offset:
            const Offset(0, 3),
          ),
        ],
      ),

      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 4,
        ),

        leading: Container(
          height: 44,
          width: 44,

          decoration:
          BoxDecoration(
            color:
            Colors.pink.shade50,

            borderRadius:
            BorderRadius.circular(
                12),
          ),

          child: Icon(
            icon,
            color:
            Colors.pink,
            size: 22,
          ),
        ),

        title: Text(
          title,

          style: TextStyle(
            color: darkMode
                ? Colors.white
                : Colors.black87,

            fontSize: 16,

            fontWeight:
            FontWeight.w600,
          ),
        ),

        subtitle: Text(
          subtitle,

          style: TextStyle(
            color: darkMode
                ? Colors.white60
                : Colors.grey,

            fontSize: 12,
          ),
        ),

        trailing: Switch(
          value: value,

          activeThumbColor:
          Colors.pink,

          onChanged:
          onChanged,
        ),
      ),
    );
  }
}