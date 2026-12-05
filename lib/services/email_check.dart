import 'dart:math';

// Mashhoor domains aur har ke liye ghalti ki hadd (kitne akshar ka farq).
// Gmail ke liye 3 akshar tak ki ghalti (gmal.com, ml.com) pakri jati hai.
const _typoLimit = <String, int>{
  'gmail.com': 3,
  'yahoo.com': 2,
  'outlook.com': 2,
  'hotmail.com': 2,
  'icloud.com': 2,
};

// Ye asli domains hain jo mashhoor domains se milte-julte hain,
// inhein ghalat na samjha jaye.
const _knownGood = [
  'gmail.com',
  'googlemail.com',
  'yahoo.com',
  'ymail.com',
  'yahoo.co.uk',
  'yahoo.co.in',
  'outlook.com',
  'hotmail.com',
  'hotmail.co.uk',
  'live.com',
  'msn.com',
  'icloud.com',
  'me.com',
  'aol.com',
  'mail.com',
  'gmx.com',
  'proton.me',
  'protonmail.com',
  'zoho.com',
  'yandex.com',
];

// Aakhir ki aam ghalatiyan (.com ki jagah).
const _badEndings = [
  '.con',
  '.cmo',
  '.ocm',
  '.coom',
  '.comm',
  '.vom',
  '.xom',
  '.cim',
  '.clom',
];

int _editDistance(String a, String b) {
  final dp = List.generate(
      a.length + 1, (i) => List<int>.filled(b.length + 1, 0));
  for (var i = 0; i <= a.length; i++) {
    dp[i][0] = i;
  }
  for (var j = 0; j <= b.length; j++) {
    dp[0][j] = j;
  }
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      dp[i][j] = min(min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
          dp[i - 1][j - 1] + cost);
    }
  }
  return dp[a.length][b.length];
}

final _pattern =
RegExp(r'^[a-z0-9._%+\-]+@[a-z0-9\-]+(\.[a-z0-9\-]+)*\.[a-z]{2,}$');

// Domain kisi mashhoor domain ki ghalat spelling lage to wo domain wapas
// karta hai (jaise gmal.com -> gmail.com), warna null.
String? _nearMiss(String domain) {
  if (_knownGood.contains(domain)) return null;
  for (final entry in _typoLimit.entries) {
    if (_editDistance(domain, entry.key) <= entry.value) return entry.key;
  }
  return null;
}

/// Email theek ho to null, warna error ka message.
String? checkEmail(String? value) {
  final email = (value ?? '').trim().toLowerCase();
  if (email.isEmpty) return 'Enter your email';

  if (!_pattern.hasMatch(email) || email.contains('..')) {
    return 'Enter a valid email address';
  }

  final at = email.lastIndexOf('@');
  final name = email.substring(0, at);
  final domain = email.substring(at + 1);

  final near = _nearMiss(domain);
  if (near != null) {
    return 'This email looks wrong. Did you mean $name@$near?';
  }

  for (final end in _badEndings) {
    if (domain.endsWith(end)) {
      return 'This email ends in "$end". Check the spelling (for example .com).';
    }
  }
  return null;
}