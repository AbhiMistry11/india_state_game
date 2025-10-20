class StateDesc {
  final String state;
  final String info;

  StateDesc({required this.state, required this.info});

  factory StateDesc.fromJson(Map<String, dynamic> json) {
    return StateDesc(
      state: json['state'] as String,
      info: json['info'] as String,
    );
  }
}
