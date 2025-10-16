class HomeModel {
  List<dynamic>? user;
  List<dynamic>? banners;
  List<CategoryDict>? categoryDict;
  List<Results>? results;
  bool? status;
  bool? next;

  HomeModel({
    this.user,
    this.banners,
    this.categoryDict,
    this.results,
    this.status,
    this.next,
  });

  HomeModel.fromJson(Map<String, dynamic> json) {
    user = json['user'] ?? [];
    banners = json['banners'] ?? [];
    if (json['category_dict'] != null) {
      categoryDict = (json['category_dict'] as List)
          .map((v) => CategoryDict.fromJson(v))
          .toList();
    }
    if (json['results'] != null) {
      results =
          (json['results'] as List).map((v) => Results.fromJson(v)).toList();
    }
    status = json['status'];
    next = json['next'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['user'] = user;
    data['banners'] = banners;
    if (categoryDict != null) {
      data['category_dict'] = categoryDict!.map((v) => v.toJson()).toList();
    }
    if (results != null) {
      data['results'] = results!.map((v) => v.toJson()).toList();
    }
    data['status'] = status;
    data['next'] = next;
    return data;
  }
}

class CategoryDict {
  String? id;
  String? title;

  CategoryDict({this.id, this.title});

  CategoryDict.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
    };
  }
}

class Results {
  int? id;
  String? description;
  String? image;
  String? video;
  List<int>? likes;
  List<dynamic>? dislikes;
  List<dynamic>? bookmarks;
  List<int>? hide;
  String? createdAt;
  bool? follow;
  User? user;

  Results({
    this.id,
    this.description,
    this.image,
    this.video,
    this.likes,
    this.dislikes,
    this.bookmarks,
    this.hide,
    this.createdAt,
    this.follow,
    this.user,
  });

  Results.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    image = json['image'];
    video = json['video'];
    likes = json['likes'] != null ? List<int>.from(json['likes']) : [];
    dislikes = json['dislikes'] ?? [];
    bookmarks = json['bookmarks'] ?? [];
    hide = json['hide'] != null ? List<int>.from(json['hide']) : [];
    createdAt = json['created_at'];
    follow = json['follow'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'image': image,
      'video': video,
      'likes': likes,
      'dislikes': dislikes,
      'bookmarks': bookmarks,
      'hide': hide,
      'created_at': createdAt,
      'follow': follow,
      'user': user?.toJson(),
    };
  }
}

class User {
  int? id;
  String? name;
  String? image;

  User({this.id, this.name, this.image});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
    };
  }
}
