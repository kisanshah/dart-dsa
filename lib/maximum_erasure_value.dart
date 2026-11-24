// https://leetcode.com/problems/maximum-erasure-value/description/

import 'dart:math';

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.maximumUniqueSubarray([4, 2, 4, 5, 6]));
  print(solution.maximumUniqueSubarray([5, 2, 1, 2, 5, 2, 1, 2, 5]));
}

class Solution {
  int maximumUniqueSubarray(List<int> nums) {
    Map<int, int> freq = {};
    int l = 0, r = 0;
    int sum = 0;
    int best = 0;
    while (r < nums.length) {
      freq[nums[r]] = (freq[nums[r]] ?? 0) + 1;
      sum += nums[r];
      while ((freq[nums[r]] ?? 0) > 1) {
        sum -= nums[l];
        freq[nums[l]] = (freq[nums[l]] ?? 0) - 1;
        if (freq[nums[l]] == 0) {
          freq.remove(nums[l]);
        }
        l++;
      }
      best = max(sum, best);
      r++;
    }
    return best;
  }
}
