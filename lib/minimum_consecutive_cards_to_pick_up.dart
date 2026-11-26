// https://leetcode.com/problems/minimum-consecutive-cards-to-pick-up/description/

import 'dart:math';

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.minimumCardPickup([3, 4, 2, 3, 4, 7])); // 4
  print(solution.minimumCardPickup([1, 0, 5, 3])); // -1
  print(solution.minimumCardPickup([1, 2, 2, 3, 4])); // 2
  print(solution.minimumCardPickup([7, 1, 2, 3, 7, 4, 7])); // 3
  print(solution.minimumCardPickup([1, 2, 3, 1, 2, 3])); // 4
  print(solution.minimumCardPickup([5, 1, 2, 3, 4, 5, 5])); // 2
  print(solution.minimumCardPickup([4, 1, 4, 2, 4])); // 3
  print(solution.minimumCardPickup([1, 2, 3, 4, 5, 6, 1])); // 7
  print(solution.minimumCardPickup([1, 1, 1, 1, 1])); // 2
  print(solution.minimumCardPickup([1, 2, 3, 4, 3, 2, 1])); // 3
  print(solution.minimumCardPickup([10, 20, 30, 40, 50, 10])); // 6
  print(solution.minimumCardPickup([0, 1000000, 0, 1000000])); // 3
}

class Solution {
  int minimumCardPickup(List<int> cards) {
    final set = <int>{};
    int l = 0, r = 0;
    int ans = cards.length + 1;
    while (r < cards.length) {
      final right = cards[r];
      if (set.contains(right)) {
        while (cards[l] != right) {
          set.remove(cards[l]);

          l++;
        }
        ans = min((r - l) + 1, ans);
        l++;
      }
      set.add(right);
      r++;
    }
    if (ans == cards.length + 1) {
      return -1;
    }
    return ans;
  }
}
