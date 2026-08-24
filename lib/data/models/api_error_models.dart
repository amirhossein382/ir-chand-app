class ApiErrorModel {
  final List<ApiErrorDetailModel> detail;

  const ApiErrorModel({required this.detail});

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) {
    return ApiErrorModel(
      detail: (json['detail'] as List<dynamic>)
          .map(
            (item) =>
                ApiErrorDetailModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'detail': detail.map((item) => item.toJson()).toList()};
  }
}

class ApiErrorDetailModel {
  final List<dynamic> loc;
  final String msg;
  final String type;
  final dynamic input;
  final Map<String, dynamic>? ctx;

  const ApiErrorDetailModel({
    required this.loc,
    required this.msg,
    required this.type,
    required this.input,
    required this.ctx,
  });

  factory ApiErrorDetailModel.fromJson(Map<String, dynamic> json) {
    return ApiErrorDetailModel(
      loc: json['loc'] as List<dynamic>? ?? [],
      msg: json['msg'] as String? ?? '',
      type: json['type'] as String? ?? '',
      input: json['input'],
      ctx: json['ctx'] != null
          ? Map<String, dynamic>.from(json['ctx'] as Map)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'loc': loc, 'msg': msg, 'type': type, 'input': input, 'ctx': ctx};
  }
}
