import 'package:flutter/material.dart';

import 'login.dart';
import 'siginup.dart';

class AuthLanding extends StatefulWidget {
  const AuthLanding({super.key});

  @override
  State<AuthLanding> createState() => _AuthLandingState();
}

class _AuthLandingState extends State<AuthLanding>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;
  late final Animation<double> _featuresFade;
  late final Animation<Offset> _featuresSlide;
  late final Animation<double> _ctaFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _heroFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    ));

    _featuresFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.85, curve: Curves.easeOut),
    );
    _featuresSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic),
    ));

    _ctaFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 720;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        children: [
          const _DecorativeOrbs(),
          SafeArea(
            child: Column(
              children: [
                _TopNav(
                  onSignIn: () => showLoginDialog(context),
                  onSignUp: () => showSignupDialog(context),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 48 : 24,
                            vertical: isWide ? 56 : 32,
                          ),
                          child: Column(
                            children: [
                              FadeTransition(
                                opacity: _heroFade,
                                child: SlideTransition(
                                  position: _heroSlide,
                                  child: _HeroSection(isWide: isWide),
                                ),
                              ),
                              SizedBox(height: isWide ? 96 : 64),
                              FadeTransition(
                                opacity: _featuresFade,
                                child: SlideTransition(
                                  position: _featuresSlide,
                                  child: _FeaturesSection(isWide: isWide),
                                ),
                              ),
                              SizedBox(height: isWide ? 96 : 64),
                              FadeTransition(
                                opacity: _ctaFade,
                                child: _CtaSection(isWide: isWide),
                              ),
                              const SizedBox(height: 28),
                              FadeTransition(
                                opacity: _ctaFade,
                                child: Text(
                                  '© connectify',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.onSurface
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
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

class _DecorativeOrbs extends StatelessWidget {
  const _DecorativeOrbs();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _orb(scheme.primary.withValues(alpha: 0.18), 320),
          ),
          Positioned(
            top: 220,
            left: -140,
            child: _orb(scheme.secondary.withValues(alpha: 0.22), 280),
          ),
          Positioned(
            bottom: -150,
            right: -80,
            child: _orb(scheme.tertiary.withValues(alpha: 0.20), 360),
          ),
        ],
      ),
    );
  }

  Widget _orb(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      );
}

class _TopNav extends StatelessWidget {
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  const _TopNav({required this.onSignIn, required this.onSignUp});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width >= 720;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 20,
        vertical: 18,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _LogoBadge(size: 36, fontSize: 18),
              const SizedBox(width: 10),
              Text(
                'connectify',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          Row(
            children: [
              TextButton(
                onPressed: onSignIn,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onSurface.withValues(alpha: 0.8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                child: const Text(
                  'Sign in',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 4),
              ElevatedButton(
                onPressed: onSignUp,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  elevation: 0,
                ),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final bool isWide;
  const _HeroSection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        _LogoBadge(size: isWide ? 120 : 96, fontSize: isWide ? 64 : 52),
        SizedBox(height: isWide ? 32 : 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.18),
            ),
          ),
          child: Text(
            '✨  Your social toolkit',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.primary,
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Your friends,\nall in one place.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isWide ? 52 : 36,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
            height: 1.1,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'Save your circle, keep contact details handy, and stay close to the people who matter — beautifully organized.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isWide ? 16 : 14.5,
              height: 1.55,
              color: scheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => showSignupDialog(context),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Get started free'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 22, vertical: 14),
              ),
            ),
            OutlinedButton(
              onPressed: () => showLoginDialog(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.onSurface.withValues(alpha: 0.85),
                side: BorderSide(
                  color: scheme.outline.withValues(alpha: 0.6),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'I have an account',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LogoBadge extends StatelessWidget {
  final double size;
  final double fontSize;
  const _LogoBadge({required this.size, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            scheme.primary.withValues(alpha: 0.75),
            scheme.tertiary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'c',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1,
          letterSpacing: -1,
        ),
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  final bool isWide;
  const _FeaturesSection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const features = [
      _Feature(
        icon: Icons.group_outlined,
        title: 'Save your circle',
        description:
            'Store unlimited friends with photos and contact details, neatly organized.',
        accent: Color(0xFF7C6FE5),
      ),
      _Feature(
        icon: Icons.bolt_outlined,
        title: 'Fast & lightweight',
        description:
            'Snappy interface, instant search, and a clean experience on every device.',
        accent: Color(0xFFFFB59B),
      ),
      _Feature(
        icon: Icons.lock_outline_rounded,
        title: 'Private by default',
        description:
            'Your contacts stay yours. Secure auth and on-device storage out of the box.',
        accent: Color(0xFF9BD0C2),
      ),
    ];

    return Column(
      children: [
        Text(
          'Everything you need',
          style: TextStyle(
            fontSize: isWide ? 34 : 26,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Designed to keep your social life simple.',
          style: TextStyle(
            fontSize: 14.5,
            color: scheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: isWide ? 40 : 28),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < features.length; i++) ...[
                Expanded(child: _FeatureCard(feature: features[i])),
                if (i < features.length - 1) const SizedBox(width: 20),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < features.length; i++) ...[
                _FeatureCard(feature: features[i]),
                if (i < features.length - 1) const SizedBox(height: 16),
              ],
            ],
          ),
      ],
    );
  }
}

class _Feature {
  final IconData icon;
  final String title;
  final String description;
  final Color accent;

  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
  });
}

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  const _FeatureCard({required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(24),
        transform: Matrix4.translationValues(0, _hovering ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: scheme.outline.withValues(alpha: _hovering ? 0.4 : 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: widget.feature.accent
                  .withValues(alpha: _hovering ? 0.18 : 0.08),
              blurRadius: _hovering ? 28 : 18,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.feature.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.feature.icon,
                  color: widget.feature.accent, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              widget.feature.title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.feature.description,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.55,
                color: scheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CtaSection extends StatelessWidget {
  final bool isWide;
  const _CtaSection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 28,
        vertical: isWide ? 48 : 36,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.95),
            scheme.tertiary.withValues(alpha: 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Ready to connect?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isWide ? 30 : 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create an account in seconds and start building your circle.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () => showSignupDialog(context),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Get started free'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: scheme.primary,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
