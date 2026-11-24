// https://leetcode.com/problems/minimum-size-subarray-sum/description/

import 'dart:math';

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.minSubArrayLen(11, [1, 2, 3, 4, 5]));
  print(solution.minSubArrayLen(7, [2, 3, 1, 2, 4, 3]));
  print(solution.minSubArrayLen(4, [1, 4, 4]));
  print(solution.minSubArrayLen(11, [1, 1, 1, 1, 1, 1, 1, 1]));
}

class Solution {
  int minSubArrayLen(int target, List<int> nums) {
    int sum = 0;
    int best = double.maxFinite.toInt();
    int l = 0, r = 0;
    while (r < nums.length) {
      sum += nums[r];
      if (sum >= target) {
        best = min(best, (r - l) + 1);
      }

      print("Window: $l $r");
      while (sum >= target) {
        best = min(best, (r - l) + 1);
        sum -= nums[l];
        l++;
      }
      r++;
    }
    if (best == double.maxFinite.toInt()) {
      return 0;
    }
    return best;
  }
}
