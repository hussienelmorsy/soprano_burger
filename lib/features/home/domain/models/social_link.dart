class SocialLink {
  const SocialLink({required this.platform, required this.url});

  final String platform;
  final String url;

  factory SocialLink.fromJson(Map<String, dynamic> json) {
    return SocialLink(
      platform: json['platform'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'platform': platform, 'url': url};
}
