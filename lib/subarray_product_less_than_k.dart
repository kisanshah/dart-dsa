// https://leetcode.com/problems/subarray-product-less-than-k/description/

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.numSubarrayProductLessThanK([10, 5, 2, 6], 100));
  // print(solution.numSubarrayProductLessThanK([1, 2, 3], 0));
}

class Solution {
  int numSubarrayProductLessThanK(List<int> nums, int k) {
    int l = 0, r = 0;
    int product = 1;
    int count = 0;
    if (k < 2) {
      return 0;
    }
    while (r < nums.length) {
      final right = nums[r];
      product = product * right;
      while (product >= k) {
        product = product ~/ nums[l];
        l++;
      }
      count += r - l + 1;
      r++;
    }
    return count;
  }
}
