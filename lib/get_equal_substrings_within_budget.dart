// https://leetcode.com/problems/get-equal-substrings-within-budget/description/

import 'dart:math';

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.equalSubstring("abcd", "abcd", 0));
  print(solution.equalSubstring("abcd", "cdef", 3));
  print(solution.equalSubstring("abcd", "acde", 0));
}

class Solution {
  int equalSubstring(String s, String t, int maxCost) {
    int l = 0, r = 0;
    int best = 0;
    int sum = 0;
    while (r < s.length) {
      int cost = (s[r].codeUnitAt(0) - t[r].codeUnitAt(0)).abs();
      sum += cost;
      while (sum > maxCost) {
        sum -= (s[l].codeUnitAt(0) - t[l].codeUnitAt(0)).abs();
        l++;
      }
      r++;
      best = max(r - l, best);
    }
    return best;
  }
}
