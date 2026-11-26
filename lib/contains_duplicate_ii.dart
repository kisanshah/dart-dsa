// https://leetcode.com/problems/contains-duplicate-ii/

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.containsNearbyDuplicate([1, 2, 3, 1], 3));
  print(solution.containsNearbyDuplicate([1, 0, 1, 1], 1));
  print(solution.containsNearbyDuplicate([1, 2, 3, 1, 2, 3], 2));
  print(solution.containsNearbyDuplicate([99, 99], 2));
}

class Solution {
  bool containsNearbyDuplicate(List<int> nums, int k) {
    Set set = <int>{};
    int l = 0, r = 0;
    while (r < nums.length) {
      final right = nums[r];
      while ((r - l) > k) {
        final left = nums[l];
        set.remove(left);
        l++;
      }

      if (set.contains(right)) {
        return true;
      }
      set.add(right);
      r++;
    }

    return false;
  }
}
