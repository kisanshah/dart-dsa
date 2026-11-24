import 'dart:math';

void main(List<String> arguments) {
  print(Solution().longestSubarray([1,1,1]));
}

class Solution {
  int longestSubarray(List<int> nums) {
    int best = 0;
    int zero = 0;
    int l = 0, r = 0;
    while (r < nums.length) {
      if (nums[r] == 0) {
        zero++;
      }
      while (zero > 1) {
        if (nums[l] == 0) {
          zero--;
        }
        l++;
      }
      r++;
      best = max(best, r - l - 1);
    }
    return best;
  }
}
