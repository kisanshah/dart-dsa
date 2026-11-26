// https://leetcode.com/problems/maximum-points-you-can-obtain-from-cards/

import 'dart:math';

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.maxScore([10, 20, 30, 40, 50], 3));
  // print(solution.maxScore([1, 2, 3, 4, 5, 6, 1], 3));
  // print(solution.maxScore([2, 2, 2], 2));
  // print(solution.maxScore([9, 7, 7, 9, 7, 7, 9], 7));
  // print(solution.maxScore([1, 100, 3, 4, 5, 6, 7], 3));
}

class Solution {
  int maxScore(List<int> nums, int k) {
    int sum = 0;
    for (var i = 0; i < k; i++) {
      sum += nums[i];
    }
    int best = sum;
    int count = 0;
    while (count < k) {
      final r = nums.length - 1 - count;
      final l = k - count - 1;
      final right = nums[r];
      final left = nums[l];
      print("Removing $left Adding $right");
      sum = sum - left + right;
      best = max(sum, best);
      count++;
    }
    return best;
  }
}
