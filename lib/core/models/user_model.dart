/// User model for authentication and profile
class UserModel {
  final String id;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final String region; // 'BR' or 'MX'
  final String languageCode;
  final int messageCount;
  final bool isPremium;
  final DateTime? premiumExpiresAt;
  final DateTime createdAt;
  final DateTime? lastActiveAt;

  UserModel({
    required this.id,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.region = 'BR',
    this.languageCode = 'pt',
    this.messageCount = 0,
    this.isPremium = false,
    this.premiumExpiresAt,
    required this.createdAt,
    this.lastActiveAt,
  });

  bool get hasReachedFreeLimit => !isPremium && messageCount >= 2;

  bool get isTrialActive {
    if (premiumExpiresAt == null) return false;
    return DateTime.now().isBefore(premiumExpiresAt!);
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    String? region,
    String? languageCode,
    int? messageCount,
    bool? isPremium,
    DateTime? premiumExpiresAt,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      region: region ?? this.region,
      languageCode: languageCode ?? this.languageCode,
      messageCount: messageCount ?? this.messageCount,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'region': region,
      'language_code': languageCode,
      'message_count': messageCount,
      'is_premium': isPremium,
      'premium_expires_at': premiumExpiresAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'last_active_at': lastActiveAt?.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      region: json['region'] as String? ?? 'BR',
      languageCode: json['language_code'] as String? ?? 'pt',
      messageCount: json['message_count'] as int? ?? 0,
      isPremium: json['is_premium'] as bool? ?? false,
      premiumExpiresAt: json['premium_expires_at'] != null
          ? DateTime.parse(json['premium_expires_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      lastActiveAt: json['last_active_at'] != null
          ? DateTime.parse(json['last_active_at'] as String)
          : null,
    );
  }

  factory UserModel.anonymous(String id) {
    return UserModel(
      id: id,
      createdAt: DateTime.now(),
    );
  }
}
