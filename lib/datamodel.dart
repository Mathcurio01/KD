// To parse this JSON data, do
//
//     final datamodel = datamodelFromJson(jsonString);

import 'dart:convert';

Datamodel datamodelFromJson(String str) => Datamodel.fromJson(json.decode(str));

String datamodelToJson(Datamodel data) => json.encode(data.toJson());

class Datamodel {
    final String tokenNo;
    final String jwtToken;
    final String isPrintServer;
    final String remainingDays;

    Datamodel({
        required this.tokenNo,
        required this.jwtToken,
        required this.isPrintServer,
        required this.remainingDays,
    });

    factory Datamodel.fromJson(Map<String, dynamic> json) => Datamodel(
        tokenNo: json["tokenNo"],
        jwtToken: json["jwtToken"],
        isPrintServer: json["isPrintServer"],
        remainingDays: json["remainingDays"],
    );

    Map<String, dynamic> toJson() => {
        "tokenNo": tokenNo,
        "jwtToken": jwtToken,
        "isPrintServer": isPrintServer,
        "remainingDays": remainingDays,
    };
}
