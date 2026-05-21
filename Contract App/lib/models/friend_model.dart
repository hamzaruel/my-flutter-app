import 'dart:typed_data';
import 'package:hive/hive.dart';

part 'friend_model.g.dart';

@HiveType(typeId: 0)
class FriendModel extends HiveObject {
  @HiveField(0)
  Uint8List? friendImage;

  @HiveField(1)
  String? friendName;

  @HiveField(2)
  String? friendNumber;

  @HiveField(3)
  String? desc;

  @HiveField(4)
  List<Uint8List>? memories;

  FriendModel(
    this.friendImage,
    this.friendName,
    this.friendNumber,
    this.desc, {
    this.memories,
  });
}
