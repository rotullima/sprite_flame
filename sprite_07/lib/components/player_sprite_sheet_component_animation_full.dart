import 'package:flame/sprite.dart';
import 'package:flame/flame.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import '../utils/create_animation_by_limit.dart';
import '../enums/direction.dart';
import '../controllers/player_controller.dart';

class PlayerSpriteSheetComponentAnimationFull extends SpriteAnimationComponent
    with HasGameReference, TapCallbacks {
  late double screenWidth;
  late double screenHeight;

  late double centerX;
  late double centerY;

  final double spriteSheetWidth = 680;
  final double spriteSheetHeight = 472;

  late SpriteAnimation deadAnimation;
  late SpriteAnimation idleAnimation;
  late SpriteAnimation jumpAnimation;
  late SpriteAnimation runAnimation;
  late SpriteAnimation walkAnimation;

  late PlayerController playerController;
  Direction currentDirection = Direction.none;
  bool isFacingLeft = false;

  int _tapCount = 0; // buat cycling animasi ketika diklik

  @override
  void onLoad() async {
    final spriteImage = await Flame.images.load('dinofull.png');
    final spriteSheet = SpriteSheet(
      image: spriteImage,
      srcSize: Vector2(spriteSheetWidth, spriteSheetHeight),
    );

    deadAnimation = spriteSheet.createAnimationByLimit(
        xInit: 0, yInit: 0, step: 8, sizeX: 5, stepTime: .08);
    idleAnimation = spriteSheet.createAnimationByLimit(
        xInit: 1, yInit: 2, step: 10, sizeX: 5, stepTime: .08);
    jumpAnimation = spriteSheet.createAnimationByLimit(
        xInit: 3, yInit: 0, step: 12, sizeX: 5, stepTime: .08);
    runAnimation = spriteSheet.createAnimationByLimit(
        xInit: 5, yInit: 0, step: 8, sizeX: 5, stepTime: .08);
    walkAnimation = spriteSheet.createAnimationByLimit(
        xInit: 6, yInit: 2, step: 10, sizeX: 5, stepTime: .08);

    animation = idleAnimation;

    screenWidth = game.size.x;
    screenHeight = game.size.y;

    final double displayWidth = spriteSheetWidth * 0.5;
    final double displayHeight = spriteSheetHeight * 0.5;

    size = Vector2(displayWidth, displayHeight);

    // Posisi awal
    centerX = (screenWidth / 2) - (displayWidth / 2);
    centerY = (screenHeight / 2) - (displayHeight / 2);

    position = Vector2(centerX, centerY);

    // Inisialisasi player controller
    _initializeController();
  }

  /// Menginisialisasi controller untuk mengatur gerakan player
  void _initializeController() {
    playerController = PlayerController();

    game.add(playerController);

    playerController.onDirectionChanged = (Direction direction) {
      currentDirection = direction;
      _updateAnimation();
      _updateFacingDirection();
    };
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (currentDirection != Direction.none &&
        currentDirection != Direction.dead &&
        currentDirection != Direction.jump &&
        currentDirection != Direction.walk) {
      final velocity = playerController.getVelocity();
      position += velocity * dt;

      _constrainToScreen();
    }
  }

  /// Memperbarui animasi berdasarkan arah gerakan
  void _updateAnimation() {
    switch (currentDirection) {
      case Direction.left:
      case Direction.right:
        animation = walkAnimation;
        break;
      case Direction.jump:
        animation = jumpAnimation;
        break;
      case Direction.dead:
        animation = deadAnimation;
        break;
      case Direction.walk:
        animation = walkAnimation;
        break;
      case Direction.none:
        animation = idleAnimation;
        break;
    }
  }

  void _updateFacingDirection() {
    switch (currentDirection) {
      case Direction.left:
        isFacingLeft = true;
        break;
      case Direction.right:
        isFacingLeft = false;
        break;
      default:
        break;
    }

    if (isFacingLeft) {
      scale.x = -1;
    } else {
      scale.x = 1;
    }
  }

  // batas layar
  void _constrainToScreen() {
    if (position.x < 0) {
      position.x = 0;
    } else if (position.x > screenWidth - size.x) {
      position.x = screenWidth - size.x;
    }

    if (position.y < 0) {
      position.y = 0;
    } else if (position.y > screenHeight - size.y) {
      position.y = screenHeight - size.y;
    }
  }

  /// Ganti animasi pas dino diklik
  @override
  void onTapDown(TapDownEvent event) {
    _tapCount++;
    switch (_tapCount % 4) {
      case 1:
        animation = deadAnimation;
        currentDirection = Direction.dead;
        break;
      case 2:
        animation = jumpAnimation;
        currentDirection = Direction.jump;
        break;
      case 3:
        animation = walkAnimation;
        currentDirection = Direction.walk;
        break;
      case 0:
        animation = idleAnimation;
        currentDirection = Direction.none;
        break;
    }
  }
}
