class PhotoSlot {
  String id;
  double x; // percentage 0-100
  double y; // percentage 0-100
  double width; // percentage 0-100
  double height; // percentage 0-100
  double rotation; // degrees
  String photoSource; // 'camera' or 'gallery'
  
  PhotoSlot({
    required this.id,
    this.x = 0,
    this.y = 0,
    this.width = 20,
    this.height = 25,
    this.rotation = 0,
    this.photoSource = 'gallery',
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation,
      'photoSource': photoSource,
    };
  }
  
  factory PhotoSlot.fromJson(Map<String, dynamic> json) {
    return PhotoSlot(
      id: json['id'],
      x: json['x'],
      y: json['y'],
      width: json['width'],
      height: json['height'],
      rotation: json['rotation'],
      photoSource: json['photoSource'],
    );
  }
}

class PhotoboothTemplate {
  String id;
  String name;
  String? templateImagePath;
  List<PhotoSlot> slots;
  int copies;
  String paperSize;
  DateTime createdAt;
  
  PhotoboothTemplate({
    required this.id,
    required this.name,
    this.templateImagePath,
    List<PhotoSlot>? slots,
    this.copies = 1,
    this.paperSize = '4x6',
    DateTime? createdAt,
  }) : slots = slots ?? [],
       createdAt = createdAt ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'templateImagePath': templateImagePath,
      'slots': slots.map((s) => s.toJson()).toList(),
      'copies': copies,
      'paperSize': paperSize,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  factory PhotoboothTemplate.fromJson(Map<String, dynamic> json) {
    return PhotoboothTemplate(
      id: json['id'],
      name: json['name'],
      templateImagePath: json['templateImagePath'],
      slots: (json['slots'] as List?)
          ?.map((s) => PhotoSlot.fromJson(s))
          .toList() ?? [],
      copies: json['copies'] ?? 1,
      paperSize: json['paperSize'] ?? '4x6',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }
}