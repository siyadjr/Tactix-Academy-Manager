import 'package:flutter/material.dart';
import 'package:tactix_academy_manager/Core/Theme/app_colours.dart';
import 'package:tactix_academy_manager/Core/Theme/button_style.dart';

class TactixAiScreen extends StatelessWidget {
  const TactixAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backGroundColor,
      appBar: AppBar(
        backgroundColor: backGroundColor,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'Assets/tactix-bot-animation.gif',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Tactix AI',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: mainTextColour.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: mainTextColour.withValues(alpha: 0.8)),
              ),
              child: const Text(
                'COMING SOON',
                style: TextStyle(
                  color: Color(0xFFD6B4FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              backGroundColor,
              Color(0xFF0E153A),
              backGroundColor,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            children: [
              _buildHeroCard(),
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'What Tactix AI Will Do',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.architecture_rounded,
                accentColor: Color(0xFF8E44EC),
                title: 'Tactics & Formations',
                description:
                    'Build custom formations, pressing traps, and tactical setups tailored to your team\'s style of play.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.groups_rounded,
                accentColor: Colors.blueAccent,
                title: 'Smart Lineups & Squad Selection',
                description:
                    'Generate balanced starting XIs, position swaps, and substitution plans based on player roles and fitness.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.sports_soccer_rounded,
                accentColor: Colors.greenAccent,
                title: 'Drills & Training Sessions',
                description:
                    'Create targeted training drills, warm-ups, and weekly session plans in seconds.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.insights_rounded,
                accentColor: Colors.amberAccent,
                title: 'Match Strategy & Coaching Insights',
                description:
                    'Get game-day tactical adjustments, set-piece ideas, and player development recommendations.',
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFD6B4FF),
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'We\'re putting the finishing touches on Tactix AI. Stay tuned for the upcoming release!',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  style: elevatedButtonStyle,
                  icon:
                      const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  label: const Text(
                    'Back to Home',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            mainTextColour.withValues(alpha: 0.32),
            const Color(0xFF0E153A),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: mainTextColour.withValues(alpha: 0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: mainTextColour.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [mainTextColour, Color(0xFF8E44EC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: mainTextColour.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'Assets/tactix-bot-animation.gif',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.rocket_launch_rounded,
                  size: 15,
                  color: Color(0xFFD6B4FF),
                ),
                SizedBox(width: 6),
                Text(
                  'Launching Soon',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Your AI Football Assistant',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tactix AI is an intelligent assistant from Tactix designed to help coaches and managers build winning tactics, lineups, training sessions, and match strategies.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A102E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ORIGINAL TACTIX AI CHAT UI (Uncomment below and remove Coming Soon UI above
// when ready to enable Tactix AI in production)
// ============================================================================
// import 'package:dash_chat_2/dash_chat_2.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import 'package:tactix_academy_manager/Controller/Controllers/tactix_ai_provider.dart';
// import 'package:tactix_academy_manager/Core/Theme/app_colours.dart';
//
// class TactixAiScreen extends StatelessWidget {
//   const TactixAiScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<TactixAiProvider>(
//       builder: (context, provider, child) {
//         return Scaffold(
//           body: Container(
//             decoration: const BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage('Assets/tactix-bot.jpg'),
//                 opacity: 0.7,
//                 fit: BoxFit.cover,
//               ),
//               gradient: LinearGradient(
//                 colors: [backGroundColor, mainTextColour],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//             child: Column(
//               children: [
//                 buildAppBar(context, provider),
//                 if (provider.messages.isEmpty) buildWelcomeCard(context),
//                 Expanded(child: buildChat(provider)),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   PreferredSizeWidget buildAppBar(
//       BuildContext context, TactixAiProvider provider) {
//     return AppBar(
//       backgroundColor: mainTextColour,
//       elevation: 2,
//       title: Row(
//         children: [
//           CircleAvatar(
//               backgroundColor: mainTextColour,
//               radius: 20,
//               child: Image.asset('Assets/tactix-bot-animation.gif')),
//           const SizedBox(width: 12),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text('Tactix AI',
//                   style: TextStyle(
//                       color: secondTextColour, fontWeight: FontWeight.bold)),
//               Text(
//                 provider.isLoading ? 'Typing...' : 'Online',
//                 style: TextStyle(
//                     color: secondTextColour.withOpacity(0.7), fontSize: 12),
//               ),
//             ],
//           ),
//         ],
//       ),
//       actions: [
//         IconButton(
//           icon: const Icon(Icons.refresh, color: secondTextColour),
//           onPressed: provider.clearMessages,
//         ),
//       ],
//     );
//   }
//
//   Widget buildWelcomeCard(BuildContext context) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.all(16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.waving_hand_rounded,
//                     size: 32, color: Theme.of(context).colorScheme.primary),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(
//                     'Welcome to Tactix AI!',
//                     style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                           fontWeight: FontWeight.bold,
//                           color:
//                               Theme.of(context).colorScheme.onPrimaryContainer,
//                         ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'I\'m here to help you with any questions you might have. Feel free to ask anything!',
//               style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                     color: Theme.of(context)
//                         .colorScheme
//                         .onPrimaryContainer
//                         .withOpacity(0.8),
//                     height: 1.5,
//                   ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildChat(TactixAiProvider provider) {
//     return DashChat(
//       currentUser: provider.currentUser,
//       onSend: provider.sendMessage,
//       messages: provider.messages,
//       messageOptions:
//           MessageOptions(showTime: true, timeFormat: DateFormat('hh: mm a')),
//       inputOptions: InputOptions(
//         inputDecoration: InputDecoration(
//           hintText: 'Type your message here...',
//           border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(25),
//               borderSide: const BorderSide(color: Colors.grey)),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding:
//               const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//         ),
//         sendButtonBuilder: (onSend) => IconButton(
//           icon: const Icon(Icons.send_rounded, color: secondTextColour),
//           onPressed: onSend,
//         ),
//       ),
//     );
//   }
// }
