import 'package:flame/game.dart';

import 'components/player_sprite_sheet_component_animation_full.dart';
import 'package:flutter/material.dart';

class MyGame extends FlameGame {
  @override
  void onLoad() async {
    super.onLoad();
    add(PlayerSpriteSheetComponentAnimationFull());
  }
}

void main() {
  runApp(GameWidget(game: MyGame()));
}