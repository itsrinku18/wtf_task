class TrainerOption {
  const TrainerOption({required this.id, required this.name});

  final String id;
  final String name;
}

const seededTrainers = <TrainerOption>[
  TrainerOption(id: 't1', name: 'Aarav Sharma'),
  TrainerOption(id: 't2', name: 'Priya Nair'),
  TrainerOption(id: 't3', name: 'Rohan Mehta'),
  TrainerOption(id: 't4', name: 'Sneha Kapoor'),
];
