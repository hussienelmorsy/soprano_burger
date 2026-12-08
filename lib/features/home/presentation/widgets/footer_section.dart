import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/brand_assets.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/social_link.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({
    required this.socialLinks,
    required this.onMenuTap,
    required this.onCartTap,
    required this.onOwnerTap,
    required this.onCallTap,
    super.key,
  });

  final List<SocialLink> socialLinks;
  final VoidCallback onMenuTap;
  final VoidCallback onCartTap;
  final VoidCallback onOwnerTap;
  final VoidCallback onCallTap;

  @override
  Widget build(BuildContext context) {
    final padding = AppBreakpoints.pagePadding(context);

    return ColoredBox(
      color: AppColors.ink,
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 44, padding, 34),
        child: MaxWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FooterBrand(),
              const SizedBox(height: 34),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 720;

                  return Wrap(
                    spacing: compact ? 48 : 92,
                    runSpacing: 28,
                    children: [
                      _FooterLinks(
                        items: [
                          _FooterLinkItem('Menu', onMenuTap),
                          _FooterLinkItem('Home', null),
                          _FooterLinkItem('Cart details', onCartTap),
                          _FooterLinkItem('Loyalty', null),
                        ],
                      ),
                      const _FooterLinks(
                        items: [
                          _FooterLinkItem('About us', null),
                          _FooterLinkItem('Franchise Request', null),
                          _FooterLinkItem('Our Branches', null),
                          _FooterLinkItem('Privacy policy', null),
                          _FooterLinkItem('Terms and conditions', null),
                        ],
                      ),
                      _FooterLinks(
                        items: [
                          _FooterLinkItem('Login', onOwnerTap),
                          _FooterLinkItem('Signup', null),
                        ],
                      ),
                      _CallBlock(onCallTap: onCallTap),
                    ],
                  );
                },
              ),
              const SizedBox(height: 56),
              Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  const SizedBox(
                    width: 220,
                    child: Text(
                      '2026 Soprano Burger inc.',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final link in socialLinks) _SocialIcon(link: link),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SOPRANO',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    BrandAssets.logo,
                    width: 58,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'BURGER',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FooterLinks extends StatelessWidget {
  const _FooterLinks({required this.items});

  final List<_FooterLinkItem> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items) ...[
            _FooterLinkButton(item: item),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _FooterLinkItem {
  const _FooterLinkItem(this.label, this.onTap);

  final String label;
  final VoidCallback? onTap;
}

class _FooterLinkButton extends StatelessWidget {
  const _FooterLinkButton({required this.item});

  final _FooterLinkItem item;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed:
          item.onTap ??
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${item.label} will be available soon.')),
            );
          },
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, height: 1.2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(item.label, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _CallBlock extends StatelessWidget {
  const _CallBlock({required this.onCallTap});

  final VoidCallback onCallTap;

  /// Design width of the block. The phone number is a single unbreakable token,
  /// so the block never grows past this and the number scales down instead.
  static const double _maxWidth = 200;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The footer's Wrap can leave this column less room than the number
        // needs at its design size, which used to make the digits wrap in the
        // middle of the number. Take the width on offer (up to the design
        // width) and let the number shrink rather than break.
        final width = constraints.maxWidth < _maxWidth
            ? constraints.maxWidth
            : _maxWidth;

        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Talk to us',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onCallTap,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                    ),
                  ),
                  icon: const Icon(Icons.phone_in_talk_rounded),
                  label: const Text(
                    '01030742192',
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SocialIcon extends StatelessWidget {
  const _SocialIcon({required this.link});

  final SocialLink link;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: link.platform,
      onPressed: () => _open(link.url),
      color: Colors.white,
      icon: Icon(_iconFor(link.platform), size: 22),
    );
  }

  IconData _iconFor(String platform) {
    final normalized = platform.toLowerCase();

    if (normalized.contains('facebook')) {
      return Icons.facebook_rounded;
    }

    if (normalized.contains('instagram')) {
      return Icons.camera_alt_outlined;
    }

    if (normalized.contains('whatsapp')) {
      return Icons.chat_rounded;
    }

    return Icons.link_rounded;
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null) {
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
