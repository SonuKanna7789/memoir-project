// ── Auth Models ──

class AuthResponse {
  final String token;
  final String fullName;
  final String email;
  final String userId;

  AuthResponse({required this.token, required this.fullName, required this.email, required this.userId});

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token: json['token'],
    fullName: json['fullName'],
    email: json['email'],
    userId: json['userId'],
  );
}

// ── Memory Models ──

enum MemoryType { PersonalMemory, BestMoment, VoiceNote, ImportantEvent, Gratitude }
enum Mood { Happy, Sad, Excited, Peaceful, Grateful, Nostalgic }

class MemoryItem {
  final String id;
  final MemoryType type;
  final String title;
  final String content;
  final Mood mood;
  final DateTime date;
  final DateTime createdAt;

  MemoryItem({
    required this.id, required this.type, required this.title,
    required this.content, required this.mood, required this.date,
    required this.createdAt,
  });

  factory MemoryItem.fromJson(Map<String, dynamic> json) => MemoryItem(
    id: json['id'],
    type: MemoryType.values.firstWhere((e) => e.name == json['type'], orElse: () => MemoryType.PersonalMemory),
    title: json['title'],
    content: json['content'],
    mood: Mood.values.firstWhere((e) => e.name == json['mood'], orElse: () => Mood.Happy),
    date: DateTime.parse(json['date']),
    createdAt: DateTime.parse(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'title': title,
    'content': content,
    'mood': mood.name,
    'date': date.toIso8601String(),
  };
}

// ── Finance Models ──

enum FinanceType { ShoppingBill, BankDeposit, BankWithdrawal, MoneyLent, MoneyBorrowed, Expense, Income }

class FinanceRecord {
  final String id;
  final FinanceType type;
  final double amount;
  final String currency;
  final String? personName;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  FinanceRecord({
    required this.id, required this.type, required this.amount,
    required this.currency, this.personName, this.note,
    required this.date, required this.createdAt,
  });

  factory FinanceRecord.fromJson(Map<String, dynamic> json) => FinanceRecord(
    id: json['id'],
    type: FinanceType.values.firstWhere((e) => e.name == json['type'], orElse: () => FinanceType.Expense),
    amount: (json['amount'] as num).toDouble(),
    currency: json['currency'] ?? 'INR',
    personName: json['personName'],
    note: json['note'],
    date: DateTime.parse(json['date']),
    createdAt: DateTime.parse(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'amount': amount,
    'currency': currency,
    'personName': personName,
    'note': note,
    'date': date.toIso8601String(),
  };
}

class FinanceSummary {
  final double totalIncome;
  final double totalExpense;
  final double totalLent;
  final double totalBorrowed;
  final int recordCount;

  FinanceSummary({
    required this.totalIncome, required this.totalExpense,
    required this.totalLent, required this.totalBorrowed,
    required this.recordCount,
  });

  factory FinanceSummary.fromJson(Map<String, dynamic> json) => FinanceSummary(
    totalIncome: (json['totalIncome'] as num).toDouble(),
    totalExpense: (json['totalExpense'] as num).toDouble(),
    totalLent: (json['totalLent'] as num).toDouble(),
    totalBorrowed: (json['totalBorrowed'] as num).toDouble(),
    recordCount: json['recordCount'],
  );
}

// ── Health Models ──

class Medicine {
  final String id;
  final String name;
  final String dosage;
  final String time;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;

  Medicine({
    required this.id, required this.name, required this.dosage,
    required this.time, this.notes, required this.isActive,
    required this.createdAt,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'],
    name: json['name'],
    dosage: json['dosage'],
    time: json['time'],
    notes: json['notes'],
    isActive: json['isActive'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'dosage': dosage,
    'time': time,
    'notes': notes,
    'isActive': isActive,
  };
}

class EmergencyContact {
  final String id;
  final String name;
  final String relation;
  final String phone;
  final String? notes;
  final DateTime createdAt;

  EmergencyContact({
    required this.id, required this.name, required this.relation,
    required this.phone, this.notes, required this.createdAt,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
    id: json['id'],
    name: json['name'],
    relation: json['relation'],
    phone: json['phone'],
    notes: json['notes'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'relation': relation,
    'phone': phone,
    'notes': notes,
  };
}

// ── Vault Models ──

class VaultEntry {
  final String id;
  final String platform;
  final String username;
  final String password;
  final String? notes;
  final DateTime createdAt;

  VaultEntry({
    required this.id, required this.platform, required this.username,
    required this.password, this.notes, required this.createdAt,
  });

  factory VaultEntry.fromJson(Map<String, dynamic> json) => VaultEntry(
    id: json['id'],
    platform: json['platform'],
    username: json['username'],
    password: json['password'],
    notes: json['notes'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'platform': platform,
    'username': username,
    'password': password,
    'notes': notes,
  };
}

// ── Timeline & Dashboard ──

class TimelineItem {
  final String id;
  final String category;
  final String type;
  final String title;
  final String? description;
  final DateTime date;

  TimelineItem({
    required this.id, required this.category, required this.type,
    required this.title, this.description, required this.date,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) => TimelineItem(
    id: json['id'],
    category: json['category'],
    type: json['type'],
    title: json['title'],
    description: json['description'],
    date: DateTime.parse(json['date']),
  );
}

class DashboardSummary {
  final int totalMemories;
  final int totalFinanceRecords;
  final int activeMedicines;
  final int emergencyContacts;
  final int vaultEntries;
  final MemoryItem? latestMemory;
  final List<Medicine> medicineAlerts;

  DashboardSummary({
    required this.totalMemories, required this.totalFinanceRecords,
    required this.activeMedicines, required this.emergencyContacts,
    required this.vaultEntries, this.latestMemory,
    required this.medicineAlerts,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) => DashboardSummary(
    totalMemories: json['totalMemories'],
    totalFinanceRecords: json['totalFinanceRecords'],
    activeMedicines: json['activeMedicines'],
    emergencyContacts: json['emergencyContacts'],
    vaultEntries: json['vaultEntries'],
    latestMemory: json['latestMemory'] != null ? MemoryItem.fromJson(json['latestMemory']) : null,
    medicineAlerts: (json['medicineAlerts'] as List).map((m) => Medicine.fromJson(m)).toList(),
  );
}
