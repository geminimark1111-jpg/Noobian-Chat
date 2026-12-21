import 'package:flutter_test/flutter_test.dart';
import 'package:noobian_chat/games.dart';

void main() {
  test('placeId', () {
    expect(placeId('https://www.roblox.com/games/920587237/Adopt-Me'), 920587237);
    expect(placeId('https://evil.com/games/1'), null);
    expect(placeId('roblox'), null);
  });
}
