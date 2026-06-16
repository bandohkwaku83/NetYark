
class BillingAddress {
  final int id;
  final String fullName;
  final String street;
  final String city;
  final String region;
  final String phone;
  final bool isDefault;
  final String addressLine1;
  final String? addressLine2;
  final String? state;
  final String country;
  final String? zipCode;


  BillingAddress({
    required this.id,
    required this.street,
    required this.city,
    required this.region,
    required this.phone,
    required this.isDefault,
    this.addressLine2,
    required this.fullName,
    required this.addressLine1,
    this.state,
    required this.country,
    this.zipCode,
  });

factory BillingAddress.fromJson(Map<String, dynamic> json) {
  try {
    return BillingAddress(
      //id: json['id'] as int? ?? 0,
     // name: json['full_name'] as String? ?? '',
      street: json['address_line1'] as String? ?? '',
      //city: json['city'] as String? ?? '',
      region: json['state'] as String? ?? json['country'] as String? ?? '',
     // phone: json['phone'] as String? ?? '',
      //isDefault: json['is_default'] as bool? ?? false,



       id: json['id'],
      fullName: json['full_name'],
      addressLine1: json['address_line1'],
      addressLine2: json['address_line2'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      zipCode: json['zip_code'],
      phone: json['phone'],
      isDefault: json['is_default'] ?? false,
    );
  } catch (e) {
 
    throw FormatException('Failed to parse address data');
  }
}

  String get fullAddress => '$street, $city, $region';

  Map<String, dynamic> toJson() => {
        'name': fullName,
        'street': street,
        'city': city,
        'region': region,
        'phone': phone,
        'is_default': isDefault,
      };
}