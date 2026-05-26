class MemberSummary {
  const MemberSummary({
    required this.id,
    required this.name,
    required this.initials,
    required this.isAssigned,
  });

  final String id;
  final String name;
  final String initials;
  final bool isAssigned;
}

const seededMembers = <MemberSummary>[
  MemberSummary(
    id: 'member-dk',
    name: 'DK',
    initials: 'DK',
    isAssigned: true,
  ),
  MemberSummary(
    id: 'member-riya',
    name: 'Riya Patel',
    initials: 'RP',
    isAssigned: true,
  ),
  MemberSummary(
    id: 'member-arjun',
    name: 'Arjun Verma',
    initials: 'AV',
    isAssigned: false,
  ),
  MemberSummary(
    id: 'member-neha',
    name: 'Neha Gupta',
    initials: 'NG',
    isAssigned: false,
  ),
];

String memberNameById(String memberId) {
  return seededMembers
      .firstWhere(
        (m) => m.id == memberId,
        orElse: () => MemberSummary(
          id: memberId,
          name: memberId,
          initials: '?',
          isAssigned: false,
        ),
      )
      .name;
}
