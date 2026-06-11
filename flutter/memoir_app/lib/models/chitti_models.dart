class ChittiGroup {
  final String id;
  final String name;
  final int totalMembers;
  final double monthlyAmount;
  final DateTime startDate;
  final DateTime endDate;
  final String myRole;
  final int monthsRemaining;
  final double totalPaidSoFar;
  final int memberCount;
  final DateTime createdAt;

  const ChittiGroup({
    required this.id,
    required this.name,
    required this.totalMembers,
    required this.monthlyAmount,
    required this.startDate,
    required this.endDate,
    required this.myRole,
    required this.monthsRemaining,
    required this.totalPaidSoFar,
    required this.memberCount,
    required this.createdAt,
  });

  factory ChittiGroup.fromJson(Map<String, dynamic> j) => ChittiGroup(
        id: j['id'] as String,
        name: j['name'] as String,
        totalMembers: (j['totalMembers'] as num).toInt(),
        monthlyAmount: (j['monthlyAmount'] as num).toDouble(),
        startDate: DateTime.parse(j['startDate'] as String),
        endDate: DateTime.parse(j['endDate'] as String),
        myRole: j['myRole'] as String,
        monthsRemaining: (j['monthsRemaining'] as num).toInt(),
        totalPaidSoFar: (j['totalPaidSoFar'] as num).toDouble(),
        memberCount: (j['memberCount'] as num).toInt(),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class ChittiGroupDetail extends ChittiGroup {
  final List<ChittiMember> members;
  final List<ChittiPayment> payments;

  const ChittiGroupDetail({
    required super.id,
    required super.name,
    required super.totalMembers,
    required super.monthlyAmount,
    required super.startDate,
    required super.endDate,
    required super.myRole,
    required super.monthsRemaining,
    required super.totalPaidSoFar,
    required super.memberCount,
    required super.createdAt,
    required this.members,
    required this.payments,
  });

  factory ChittiGroupDetail.fromJson(Map<String, dynamic> j) =>
      ChittiGroupDetail(
        id: j['id'] as String,
        name: j['name'] as String,
        totalMembers: (j['totalMembers'] as num).toInt(),
        monthlyAmount: (j['monthlyAmount'] as num).toDouble(),
        startDate: DateTime.parse(j['startDate'] as String),
        endDate: DateTime.parse(j['endDate'] as String),
        myRole: j['myRole'] as String,
        monthsRemaining: (j['monthsRemaining'] as num).toInt(),
        totalPaidSoFar: (j['totalPaidSoFar'] as num).toDouble(),
        memberCount: j['memberCount'] != null ? (j['memberCount'] as num).toInt() : 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
        members: (j['members'] as List)
            .map((m) => ChittiMember.fromJson(m as Map<String, dynamic>))
            .toList(),
        payments: (j['payments'] as List)
            .map((p) => ChittiPayment.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}

class ChittiMember {
  final String id;
  final String name;
  final String phone;
  final int? auctionMonth;
  final DateTime createdAt;

  const ChittiMember({
    required this.id,
    required this.name,
    required this.phone,
    this.auctionMonth,
    required this.createdAt,
  });

  factory ChittiMember.fromJson(Map<String, dynamic> j) => ChittiMember(
        id: j['id'],
        name: j['name'],
        phone: j['phone'],
        auctionMonth: j['auctionMonth'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

class ChittiPayment {
  final String id;
  final String? memberId;
  final String memberName;
  final int month;
  final double amountPaid;
  final DateTime paidOn;
  final String? notes;
  final DateTime createdAt;

  const ChittiPayment({
    required this.id,
    this.memberId,
    required this.memberName,
    required this.month,
    required this.amountPaid,
    required this.paidOn,
    this.notes,
    required this.createdAt,
  });

  factory ChittiPayment.fromJson(Map<String, dynamic> j) => ChittiPayment(
        id: j['id'],
        memberId: j['memberId'],
        memberName: j['memberName'],
        month: (j['month'] as num).toInt(),
        amountPaid: (j['amountPaid'] as num).toDouble(),
        paidOn: DateTime.parse(j['paidOn']),
        notes: j['notes'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

class ChittiOverview {
  final int totalGroups;
  final double totalMonthlyCommitment;
  final double totalPaidAllGroups;

  const ChittiOverview({
    required this.totalGroups,
    required this.totalMonthlyCommitment,
    required this.totalPaidAllGroups,
  });

  factory ChittiOverview.fromJson(Map<String, dynamic> j) => ChittiOverview(
        totalGroups: (j['totalGroups'] as num).toInt(),
        totalMonthlyCommitment:
            (j['totalMonthlyCommitment'] as num).toDouble(),
        totalPaidAllGroups: (j['totalPaidAllGroups'] as num).toDouble(),
      );
}
