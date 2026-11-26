// https://leetcode.com/problems/defuse-the-bomb/description/

void main(List<String> arguments) {
  final solution = Solution();
  print(solution.decrypt([5, 7, 1, 4], 3));
// [12, 10, 16, 13]

  print(solution.decrypt([2, 4, 9, 3], -2));
// [12, 5, 6, 13]

  print(solution.decrypt([1, 2, 3], -1));
// [3, 1, 2]

  print(solution.decrypt([1, 2, 3], 2));
// [5, 4, 3]
}

class Solution {
  List<int> decrypt(List<int> code, int k) {
    final result = List.filled(code.length, 0);
    if (k == 0) {
      return result;
    }
    int l = k.isNegative ? code.length + k : 0;
    int r = l + k.abs() - 1;
    int sum = 0;
    for (var i = l; i <= r; i++) {
      sum += code[i];
    }
    result[0] = sum;
    for (var i = k.isNegative ? 1 : 0; i < code.length; i++) {
      final left = code[l % code.length];
      final right = code[(r + 1) % code.length];
      sum = sum - left + right;
      l++;
      r++;
      result[i] = sum;
    }
    return result;
  }
}
